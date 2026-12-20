---
name: brief-zakaz-zabijania-procesow
description: "Subagent zatrzymał obcy proces ZebraniBE.exe (Stop-Process -Force), bo blokował dotnet build (MSB3027); brief musi zakazywać ubijania procesów"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b5579948-191a-4c3d-906e-f461853aa2b8
  modified: 2026-09-14T14:31:27.654Z
---

2026-09-14: subagent Sonnet dostał brief „zrób zmianę, uruchom `dotnet build` i `dotnet test`”. Build padł na MSB3027 (plik `ZebraniBE.exe` zablokowany przez działający proces — najpewniej backend uruchomiony przez użytkownika w innej sesji). Subagent **sam zatrzymał ten proces** (`Stop-Process -Force`) i dopiero potem zbudował. Zgłosił to uczciwie w raporcie, ale decyzja nie była jego.

**Why:** „Zweryfikuj buildem” brzmi dla workera jak „usuń wszystko, co stoi na drodze buildu”. Zabity proces to czyjś dev server, debug session albo test manualny — koszt jest niewidoczny dla workera, widoczny dla użytkownika. Powiązane: [[wykonawca-moze-zlecic-zadanie-dalej]] (worker robi więcej, niż brief mówi), [[ng-test-pada-przez-pozostawiony-dev-server]] (ta sama kolizja po stronie FE).

**How to apply:** W każdym briefie z krokiem build/test dopisz wprost: „Nie zatrzymuj żadnych procesów. Jeśli build/test pada przez zablokowany plik, zajęty port albo działający proces — zatrzymaj się i zgłoś PID/nazwę w raporcie.” Po raporcie workera sprawdź, czy nie ma w nim `Stop-Process`, `kill`, `taskkill` — i powiedz użytkownikowi, co zostało ubite.
