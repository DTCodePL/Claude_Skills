---
name: pwcli-ciasteczka-i-restart-przegladarki
description: "Playwright CLI: atrybuty ciasteczek daje cookie-get (nie cookie-list), termin — state-save; prawdziwy restart przeglądarki = open --profile=<katalog>"
metadata:
  node_type: memory
  type: reference
  originSessionId: 66687f51-464c-4558-87de-6eca8979b238
  modified: 2026-11-16T09:21:26.087Z
---

Zmierzone 2026-11-16 (PBI #1935, B4, Spark `high` na hoście Windows):

- `cookie-list --domain=…` wypisuje tylko `name=*** (domain, path)` — **bez** `httpOnly`, `secure`, `sameSite`, `expires`. Flagi daje `cookie-get <nazwa>`, a `expires` — `state-save <plik>`. W briefie każ użyć `cookie-get`.
- Kryterium „sesja przeżywa ponowne otwarcie przeglądarki” sprawdzasz profilem na dysku: `open <url> --profile=<katalog>`, potem `close` i znowu `open … --profile=<ten sam katalog>`. Domyślny profil sesji CLI jest w pamięci, więc `close` go niszczy.
- Log wrappera dla Muse na Windows ma tylko wiadomość końcową. Surowe wyjście narzędzi (np. JSON z `cookie-get`) jest w `%USERPROFILE%\.local\share\muse\sessions\RRRR\MM\DD\<worker id>\session.jsonl` — tam weryfikujesz raport (reguła 9).

Powiązane: [[playwright-cli-pomiar]], [[pwcli-fill-ujawnia-haslo]], [[muse-natywnie-na-windows]].
