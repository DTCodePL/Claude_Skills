---
name: analiza-czasu-sesji-2026-11-16
description: Pomiar z transkryptów 9 sesji implementacyjnych (08–16.11) — gdzie idzie czas poza limitami; uśpienie PC zatrzymuje sesję
metadata:
  node_type: memory
  type: project
  originSessionId: cdad4b7d-a8cf-4343-9ab4-b2a9927d2fdb
  modified: 2026-11-16T08:10:19.116Z
---

Analiza z 2026-11-16 (skrypty pomiaru w scratchpadzie tej sesji, nietrwałe), czas poza limitami:
- **Zawieszenia sesji: 26 h w 4 z 9 sesji.** Trzy to uśpienie lub restart PC (dziennik System: Kernel-Power 42/41, event 187 SetSuspendState o 19:06 15.11). Jedno to hook PreToolUse „host client may be unreachable” 13.11 bez uśpienia. Sesja sama nie wraca, czeka na „wznów”.
- **Rework i weryfikacja przeważają:** w #2913 pierwsze przebiegi implementacji trwały ok. 2,7 h, a korekty, kontynuacje, recenzje, bramki i odbiory ok. 6,9 h czasu przebiegów. W #1548 było 114 uruchomień, w tym ok. 41 korekt i 48 recenzji.
- **Seryjność:** w #2913 przez 75 % aktywnego czasu działało dokładnie jedno zadanie w tle.
- **Pełne testy BE** (SQLEXPRESS, ok. 12–13 min) uruchamiali wielokrotnie wykonawcy i każdy odbiór fali.
- **Kontynuacje Opusa** po progu kontekstu: 5 w #2913, ok. 1,7 h.

Właściciel przyjął tego dnia dźwignie 2–6 i wpisano je do reguł 6, 11, 13, 14 i 15 globalnego CLAUDE.md. Pomiar i decyzja są w `routing-historia.md`, sekcja z 2026-11-16. Przegląd skutków po 3–5 funkcjach.

**Why:** właściciel pytał, czemu proste zadania trwają godziny także bez problemu z limitami.
**How to apply:** przy długiej sesji ostrzegaj przed usypianiem PC. Przy planie licz rundy recenzji i korekt jako główny koszt czasu. Szczegóły i dźwignie: [[workerzy-indeks]].
