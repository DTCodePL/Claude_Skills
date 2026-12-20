---
name: vitest-mala-litera-dysku-git-bash
description: "npm test z Git Bash potrafi paść w całości („291 failed, no tests”, „Vitest failed to find the runner”), gdy cwd ma małą literę dysku (d:\\) — to środowisko, nie regresja; uruchamiaj z PowerShell po Set-Location -LiteralPath 'D:\\…'"
metadata:
  node_type: memory
  type: reference
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-26T22:06:09.586Z
---

Zmierzone 2026-09-26/27 (Feature 1755): `npm test` (i `ng test --include`) uruchomione z Git Bash dwa razy
dało „Test Files 290/291 failed, Tests no tests” — każdy spec padał, także nietknięte. Ten sam kod
z PowerShell po `Set-Location -LiteralPath 'D:\projects\DTCode\ZebraniFE'` — 291 passed. Przyczyna
(diagnoza wykonawcy Opus): gdy katalog roboczy sesji jest zapisany małą literą dysku (`d:\…` — w tej sesji
harness resetuje cwd do `d:\projects\DTCode\ZebraniFE`), node raportuje cwd z małą literą, a Vitest na
Windows ładuje DRUGĄ kopię siebie („Vitest failed to find the runner”). `cd /d/projects/...` w tym samym
poleceniu Bash nie zawsze pomaga — wynik bywał zielony i czerwony przy identycznym poleceniu.

**Why:** zbiorcza porażka wszystkich speców wygląda jak katastrofa w kodzie; bez tej wiedzy traci się
czas na diagnozę albo — gorzej — zleca „naprawę” wykonawcy.

**How to apply:** pełne `npm test` i `ng test` uruchamiaj narzędziem PowerShell z
`Set-Location -LiteralPath 'D:\projects\DTCode\ZebraniFE'` (duża litera). „N failed / no tests” dla
wszystkich plików = najpierw powtórz z PowerShell, dopiero potem diagnozuj. Pokrewne:
[[ng-test-pada-przez-pozostawiony-dev-server]], [[ng-test-filtrowanie-include-filter]].
