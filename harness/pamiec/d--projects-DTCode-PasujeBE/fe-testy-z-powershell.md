---
name: fe-testy-z-powershell
description: PasujeFE ng test z Git Bash daje „Vitest failed to find the runner” dla wszystkich plików; z PowerShell działa
metadata:
  node_type: memory
  type: project
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-18T08:22:14.424Z
---

`npx ng test` w `D:\projects\DTCode\PasujeFE` uruchomiony z narzędzia Bash (Git Bash) zaczął 2026-11-18 kończyć się
błędem „Vitest failed to find the runner” dla 100 % plików (także pojedynczego `--include`), mimo braku równoległych
przebiegów; `ng cache clean` pomagał tylko na jeden przebieg. Ten sam przebieg z PowerShell przechodzi.

**Why:** środowisko Git Bash (prawdopodobnie zmienne TMP/ścieżki MSYS) psuje stan runnera Vitest; workerzy Spark
(natywny Windows) nie mieli problemu.

**How to apply:** walidację FE (`ng test`, pełną i `--include`) uruchamiaj narzędziem PowerShell, nie Bash. Gdy
pojawi się ten błąd, najpierw sprawdź powłokę, dopiero potem równoległe przebiegi. Zob. [[pasuje-prosty-projekt]].
