---
name: vitest-wyciek-timeout-rxjs-w-cudzym-pliku
description: "Nieobsłużony TimeoutError RxJS w losowym pliku przy zielonych testach = test zostawił żywy timeout(30 s); dowód sondą 31 s, naprawa workiem Subscription"
metadata:
  node_type: memory
  type: project
  originSessionId: 23e454b7-ade8-4fc9-8725-3bbbdf7e1b26
  modified: 2026-09-30T07:46:14.561Z
---

CI ZebraniFE padało sporadycznie (2 z 7 przebiegów na `main`, 2026-09-29/30) przy WSZYSTKICH testach zielonych:
`Vitest caught 1 unhandled error … TimeoutError: Timeout has occurred`, `Serialized Error: { info: { … seen: +0 } }`,
„originated in” za każdym razem inny plik (`design-shell.spec.ts`, `format-nip-display.spec.ts`).

Mechanizm: usługa z `timeout(30 s)` (`AccountDeletionApi`, `PhoneChangeApi`, `AccountPassword`), test subskrybuje ją
bez callbacku `error` i nie odpowiada na żądanie. **`httpMock.verify()` tego nie łapie** — `expectOne`/`match`
zdejmują żądanie z listy otwartych. Żywy timer na prawdziwym zegarze wybucha po 30 s w pliku, który akurat biegnie
w workerze (na CI plik trwa ~265 s, lokalnie rzadko). Winny był jeden test w `account-deletion-api.spec.ts`.

Dowód: sonda na końcu specu — `it` czekający 31 s na prawdziwym zegarze (`vi.useRealTimers()` + `setTimeout`,
limit 40 s), `ng test --include <spec>`: stara wersja → exit 1 z `TimeoutError`, poprawiona → czysto.
Naprawa (merge `d609425`, PBI #2617): worek `Subscription` per `describe`, `unsubscribe()` jako PIERWSZE w `afterEach`.
`unsubscribe` nie maskuje `verify()` — anulowane, niedopasowane żądanie nadal je wywala (bez `ignoreCancelled`).

**Why:** flaka wygląda na losową i przypisana jest do niewinnego pliku — łatwo ją zbyć „ponów CI”.
**How to apply:** nieobsłużony błąd z timera (`listOnTimeout`) w cudzym pliku → szukaj speców usług z `timeout`/`delay`
na prawdziwym zegarze i testów bez domknięcia żądania; nowy spec komendy z `timeout` bierze worek od razu.
Powiązane: [[whenstable-wisi-przy-niesflushowanym-zadaniu]], [[axe-wisi-pod-sztucznym-zegarem-vitest]].
