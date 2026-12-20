---
name: dev-server-wiesza-sie-na-select-string-first
description: "npm start | Select-String -First N zawiesza dev server po N trafieniach (pełny potok stdout, 2 GB RAM, brak odpowiedzi) — loguj do pliku, nie filtruj potoku"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 80308071-c7f8-47b6-ae5f-82d69245002d
  modified: 2026-09-18T10:23:53.912Z
---

Uruchomienie `npm start 2>&1 | Select-String... | Select-Object -First 4` w tle: po czwartym trafieniu PowerShell przestaje czytać stdout, node blokuje się na pełnym potoku — port 4200 nasłuchuje, ale każde żądanie wisi (timeout 60 s w Playwright), proces rośnie do ~2 GB. Ta sama pułapka dotyczy `dotnet run | Select-String -First`. Zmierzone 2026-09-18.

**Why:** długo żyjący proces nie może mieć czytelnika stdout, który kończy pracę wcześniej niż on.

**How to apply:** serwery w tle uruchamiaj z przekierowaniem do pliku (`npm start *> $log`) i czekaj pętlą `until curl... | grep 200`; stan sprawdzaj `tail` na logu. Zawieszony proces to mój własny — wolno go ubić (`Stop-Process`), w odróżnieniu od cudzych ([[brief-zakaz-zabijania-procesow]]).
