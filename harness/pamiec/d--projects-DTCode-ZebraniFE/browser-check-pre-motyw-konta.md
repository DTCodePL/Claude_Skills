---
name: browser-check-pre-motyw-konta
description: Na PRE motyw i język zalogowanego konta podmienia się w odpowiedzi /api/auth/**, bo wersja produkcyjna nie ma window.ng, a localStorage nadpisuje serwer
metadata:
  type: reference
---

Zrzut ekranu zalogowanego konta w wybranym motywie na PRE: `page.route('**/api/auth/**')`, `route.fetch()`, w JSON-ie zmień `shell.themePreference` (`LIGHT`/`DARK`) i `shell.languageCode` (`pl`/`en`), potem `route.fulfill({ response, json })`. Na koncie nic się nie zapisuje.

Lokalnie działa też `window.ng.getComponent(...)`, na PRE nie. Samo `localStorage` nie wystarcza, bo motyw konta przychodzi z serwera. Sprawdzone 2026-12-29 na 40 wariantach przy #4110. Zobacz [[browser-check-pre-wpisanie-przed-hydratacja]].
