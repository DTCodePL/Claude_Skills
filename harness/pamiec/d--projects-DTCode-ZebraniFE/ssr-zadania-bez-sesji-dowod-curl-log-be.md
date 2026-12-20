---
name: ssr-zadania-bez-sesji-dowod-curl-log-be
description: "Żądania kontowe z renderu SSR dowodzi curl + tally logu BE, nie liczba \"p-toast-detail\"; log BE pisze 500 przy 401 z AppException; zasób kontowy bramkuj sesją (httpResource → undefined = idle)"
metadata:
  node_type: memory
  type: project
  originSessionId: 85d133a3-913a-46c6-8cf1-e825f8060bad
  modified: 2026-09-29T11:42:31.343Z
---

Przy Bugach #2574/#2581 (2026-09-29) przesłanka „przyczyną jest tylko `AccountPrograms.list()`” okazała się niepełna — dopiero pomiar po łatce pokazał, że `/panel/biznes/kody-qr` nadal wstawia toast (lista partii `ReceiptCodeBatches.list()`), a Sprzedawcy strzelają `GET /api/sellers` bez sesji (cicho, `SKIP_ERROR_TOAST`, stan `Error` w HTML).

Metoda, która to złapała:
- `curl http://localhost:4300/<trasa>` na dev serverze (SSR bez ciasteczka) i liczenie **`class="p-toast-detail`** — gołe `p-toast-detail` występuje ~12× na KAŻDEJ stronie, bo to reguły CSS PrimeNG w `<style>`.
- Tally logu BE z przedziału renderów: `grep -oE 'HTTP (GET|POST|PUT) [^ ]+ responded [0-9]+' | sort | uniq -c` — pokazuje KAŻDE żądanie kontowe, także ciche (bez toastu).
- `POST /api/auth/refresh responded 500` w logu to artefakt logowania żądań (widzi wyjątek przed globalnym handlerem) — realnie 401 (`curl -X POST` bez ciasteczka). Te wywołania na serwerze pochodzą z `provideAppInitializer` (ciche odświeżenie przy starcie), nie z widoku.

Wzorzec naprawy: `httpResource(() => session.email() === null ? undefined : url)` → `idle`, zero żądań; `listState` musi traktować `idle` jak wczytywanie (`isLoading()` nie obejmuje `idle`), inaczej SSR pokaże pusty stan. Strumień `toObservable(session.email).pipe(filter, switchMap)` dla `toSignal`; `rxResource` z `params` dla zasobu trzymanego przez SSR.

Nadal bez bramki (stan 2026-09-29): `CustomerCardsApi.list()` na `/panel/programy` (klient) — `GET /api/customer/cards` 401 z SSR, bez toastu.

**Why:** zielone testy jednostkowe nie mówią nic o tym, co wychodzi z serwera — każdy widok z `httpResource` bez klucza strzela jako gość.
**How to apply:** przy każdym bugu „SSR/sesja” rób pomiar curl + log BE PRZED planem i PO łatce, na wszystkich trasach obszaru. Zob. [[zebrani-ssr-guard-przekierowuje-zalogowanego]].
