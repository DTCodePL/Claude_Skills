---
name: ng-test-pada-przez-pozostawiony-dev-server
description: "zero testów" w ng test to kolizja o zasoby, nie regresja — NAJPIERW powtórz przebieg w pojedynkę, dopiero potem szukaj procesów
metadata:
  type: project
---

W ZebraniFE `npm test` potrafi zgłosić **„29 plików testowych padło, zero testów"** przy
`setup 0ms`, mimo że `npm run lint` i `npm run build` przechodzą, a chwilę wcześniej ten sam
zestaw był zielony. Przyczyną bywa **pozostawiony w tle `ng serve`** (własny albo po wykonawcy,
który go nie ubił) — `@angular/build:unit-test` sam buduje aplikację i przegrywa walkę o zasoby.

Rozpoznanie: `Get-NetTCPConnection -State Listen` z filtrem na porty 4200–4300 pokazuje właściciela.
Ubicie tego jednego procesu przywraca zielony przebieg bez żadnej zmiany w kodzie.

**Why:** komunikat nie nazywa przyczyny — brak wyniku testów wygląda identycznie jak zepsuty
`setupFiles` albo świeżo wprowadzona regresja, więc łatwo zacząć szukać w kodzie, którego nikt
nie zepsuł.

**How to apply:** **pierwszym ruchem jest zwykłe powtórzenie `npm test`**, nie diagnoza. Dopiero gdy
powtórzenie w pojedynkę też pada, sprawdzaj nasłuchujące procesy node. W briefach dla wykonawców żądaj
wprost ubicia dev servera przed zakończeniem zadania. Zob. [[rownolegle-sesje-w-jednym-repozytorium]].

**Druga zaobserwowana przyczyna (2026-09-07):** dwa **równoległe przebiegi `npm`**
w tym samym drzewie — mój i subagenta — dały `35 failed (35) / no tests` przy
zdrowym kodzie. Powtórzenie `npm test` w pojedynkę wróciło `35 passed / 105 tests`.
Wniosek ten sam: „zero testów" to kolizja o build cache, nie regresja. Zanim
zdiagnozujesz cokolwiek, **powtórz przebieg w pojedynkę**; dopiero potem szukaj
procesów. Uwaga: lista `node.exe` na tej maszynie to w większości serwery MCP
i procesy IDE — nie wolno ich ubijać w ramach „sprzątania".

**Trzeci przypadek (2026-09-09) uogólnia przyczynę: to NIE MUSI być node.** Dwa razy w jednej sesji
`npm test` dał `no tests` przy `setup 0ms` / `import 0ms`, podczas gdy maszynę obciążał równoległy
**`dotnet build` w drugim repozytorium** — żadnego `ng serve`, żadnego drugiego `npm`. Za każdym razem
samo ponowienie wróciło pełny, zielony przebieg (`54 pliki / 214 testów`). Sprawdziłem wtedy listę
`node.exe` i **zmarnowałem ruch**: winowajcy tam nie było i być nie mogło. Objawem rozpoznawczym jest
`setup 0ms` przy `environment ~120s` — środowisko wstało, ale build przegrał walkę o zasoby z czymkolwiek,
co akurat obciąża maszynę. Nie zawężaj podejrzeń do node'a.

**Czwarty przypadek (2026-09-26) — inny komunikat, ta sama przyczyna:** `Error: Vitest failed to find
the runner … ❯ angular:test-bed-init` dla **wszystkich** plików (282/282), gdy równolegle startowały
procesy workerów (Gemini `agy` z serwerami MCP przez `npx`, Spark w WSL). Subagent uznał to za
zepsute środowisko i zablokował zadanie; mój przebieg tych samych speców w pojedynkę minutę później
wstał normalnie. Ten komunikat też traktuj jako kolizję — powtórz raz, zanim cokolwiek zgłosisz,
i pisz to wprost w briefach wykonawców.
