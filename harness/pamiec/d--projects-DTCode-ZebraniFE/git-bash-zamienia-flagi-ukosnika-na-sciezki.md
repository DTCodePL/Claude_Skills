---
name: git-bash-zamienia-flagi-ukosnika-na-sciezki
description: "W Git Bashu `tasklist /FI \"PID eq N\"` dostaje `C:/Program Files/Git/FI` — flagi z ukośnikiem trzeba osłonić `MSYS_NO_PATHCONV=1`"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 49e38332-ccd5-45f0-8423-a8778f40d7ed
  modified: 2026-09-14T15:43:47.448Z
---

MSYS w Git Bashu **przepisuje argumenty zaczynające się od `/` na ścieżki Windows**. `tasklist /FI "PID eq 27908"`
kończy się `ERROR: Invalid argument/option - 'C:/Program Files/Git/FI'`, a `grep -c` na tym wyjściu daje `0`
— co wygląda jak „proces nie żyje”.

**Why:** 2026-09-14 monitor przebiegów Sparka dwa razy zgłosił „BOTH WORKERS FINISHED” przy obu workerach
żywych (rekord `running`, wsl.exe na liście procesów). Fałszywy alarm pochodził wyłącznie z konwersji ścieżki,
nie z workera. Drugi błąd tego samego pomiaru: w rekordzie `worker-status` pole `pid` to PID **`wsl.exe`**
(dziecka), nie `pwsh.exe` — szukanie `pwsh` po tym PID też daje zero.

**How to apply:** narzędzia Windows z flagami `/X` wołaj jako `MSYS_NO_PATHCONV=1 tasklist /FI "PID eq N"`
(albo `//FI`), a żywotność procesu sprawdzaj po nazwie obrazu, którą naprawdę ma to PID. W `ps -W`
Windowsowy PID stoi w kolumnie **WINPID** (czwartej), nie w pierwszej. Zanim monitor uzna proces za martwy,
zweryfikuj jednym ręcznym `tasklist` — koszt sekundy, oszczędza ponowne uruchomienie 10-minutowego przebiegu.

Pokrewne: [[bash-heredoc-zjada-odwrotne-ukosniki]] oraz skill `external-workers`
