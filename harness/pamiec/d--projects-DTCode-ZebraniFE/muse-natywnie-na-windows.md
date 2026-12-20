---
name: muse-natywnie-na-windows
description: "Muse 1.4.14 działa natywnie na Windows — wrapper -MuseHost windows, zawsze --no-foreign-personal-context; WSL to tryb awaryjny; otwarte punkty sondy G4"
metadata:
  node_type: memory
  type: project
  originSessionId: ebb20338-b74f-4115-8eb6-1b5809f368e2
  modified: 2026-12-20T17:43:46.750Z
---

Od 2026-11-01 (zgłosił właściciel) `muse` jest zainstalowany natywnie w `%LOCALAPPDATA%\Programs\muse`. Łańcuch uruchomienia: `muse.cmd` → PowerShell 5.1 → `.muse-launcher.ps1` → `muse-bin-<wersja>.exe`. Wrapper `worker-run.ps1 -MuseHost windows` woła binarkę wprost, więc PID w rekordzie należy do muse. Wrapper ma domyślnie `wsl`, dopóki sonda G4 nie potwierdzi hosta natywnego. Sonda: Spark `low`, `-Access read` i `write`, po resecie puli 2026-11-02 00:00Z. Po niej przełączasz domyślny host na `windows`.

**Why:** WSL dawał całą klasę błędów: `/mnt/c` tylko do odczytu, brak odczytu spoza workspace'u, linuksowy esbuild w drzewie, interop Node/dotnet i MCP przez `WSLENV`. Zob. [[spark-nie-zapisze-poza-workspace]], [[spark-w-wsl-psuje-windowsowe-drzewo]], [[spark-nie-zbuduje-dotnet-w-wsl]].

**How to apply:**
- `--no-foreign-personal-context` jest obowiązkowe. Bez tej flagi natywny muse wczytuje globalny `CLAUDE.md` i skille z `~/.claude` i `~/.codex` jako własne reguły (sprawdzone darmową sondą `--provider echo`).
- Skille hosta Windows leżą osobno, w `%USERPROFILE%\.config\muse\`; MCP nie ma na żadnym hoście (decyzja właściciela z 2026-11-26). Po zmianie konfiguracji jednego hosta sprawdź drugi.
- Sesje natywne zapisują się w `%USERPROFILE%\.local\share\muse\sessions`. `token-report.py` i `kontekst-workerow.py` czytają oba katalogi.
- Do sprawdzenia w sondzie G4:
  - czy natywny muse czyta stdin (wrapper go nie przekierowuje; jeśli przebieg wisi, przekieruj stdin i zamknij);
  - ~~jakiej powłoki używa~~ — **rozstrzygnięte 2026-11-02** (BW-2406, Spark `high`, 6/6 PASS): natywny muse pracuje w **PowerShell**. Skrypt bash `pwcli` i `&&` nie działają. Worker sam przeszedł na `node D:\projects\DTCode\Claude_Skills\browser-check\node_modules\playwright\cli.js cli -s=<sesja> …` i `;`. Wyrażenia `eval` podawał w podwójnym cudzysłowie, z pojedynczymi wewnątrz, bo PowerShell gubi cudzysłowy przy wywołaniu natywnym. Brief przeglądarkowy dla `-MuseHost windows` ma podawać tę postać od razu. `CLI-WORKER.md` wciąż wymaga poprawki;
  - czy `--trust-workspace` pokazuje skill projektu `implement-ado-feature-zebrani`.
