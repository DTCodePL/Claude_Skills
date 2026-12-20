---
name: gemini-architekt-workerzy-w-tle
description: architekt na Gemini (agy) — worker uruchomiony w tle ginie razem z końcem sesji agy; recenzje w tle uruchamia sesja Claude'a
metadata:
  type: feedback
---

Gdy architektem jest Gemini (agy), każdy worker uruchomiony z jego sesji (`worker-run.ps1`) ginie razem z końcem tej sesji, bo agy zabija drzewo procesów. Rekord `worker-status` zostaje wtedy jako `running` bez procesu. Zdarzenie z 03.12.2026: R-Q2 (Codex) zginął po 1804 s sesji Gemini w #3202.

Przyczyna końca sesji: `worker-run.ps1` daje agy domyślnie `-TimeoutMinutes 30` (`--print-timeout 30m`). Sesja architekta Gemini dwa razy z rzędu skończyła się po 1804 s, za drugim razem w środku K2 (Muse). Dla sesji architekta podawaj `-TimeoutMinutes 120`.

**Why:** brief przekazania pozwolił Gemini uruchomić recenzję i zakończyć się raportem, zanim recenzja skończyła; wynik przepadł.

**How to apply:** w briefie przekazania dla Gemini wymagaj uruchamiania workerów synchronicznie, z czekaniem do końca w tej samej sesji. Długie recenzje (Codex ~10 min) uruchamiaj z sesji Claude'a łańcuchem w tle (`worker → agy`). Osierocony rekord oznacz jako `killed`. Powiązane: [[odpowiedzi-po-polsku]].
