---
name: ng-test-wielkosc-litery-dysku
description: "ng test (Vitest) pada „Vitest failed to find the runner” na KAŻDYM specu, gdy cwd/--repo to d:\\ (mała litera) — uruchamiaj z D:\\"
metadata:
  node_type: memory
  type: feedback
  originSessionId: aa079694-0d47-4cb0-b61e-85677ce7b465
  modified: 2026-12-20T17:42:40.186Z
---

`ng test` (Angular unit-test builder + Vitest 4) uruchomiony z katalogu `d:\projects\DTCode\ZebraniFE` (mała litera dysku — tak startuje bieżący katalog sesji Claude Code) kończy się na każdym pliku błędem „Vitest failed to find the runner” w `angular:test-bed-init:16:5`, 0 testów, kod 1. Ten sam spec z `D:\projects\DTCode\ZebraniFE` przechodzi (Vitest ładuje się dwa razy przez różne ścieżki). Zmierzone 2026-11-12 przy odbiorze FE-W (#2368): 698/698 plików „failed”, pojedynczy niezwiązany spec też — po `Set-Location 'D:\…'` zielono.

**Why:** fałszywy alarm „BŁĘDY” w `fala-odbior --pelny` kosztował ~6 wywołań diagnozy; łatwo go wziąć za regresję wykonawcy.

**How to apply:** `fala-odbior.py` i `ng test` dla FE uruchamiaj z PowerShella po `Set-Location 'D:\projects\DTCode\ZebraniFE'` i z `--repo 'D:\projects\DTCode\ZebraniFE'` (wielka litera), nie z Basha `cd /d/...` ani z `--repo .`. Objaw „0 test” na wszystkich plikach + „failed to find the runner” = najpierw sprawdź literę dysku. Dotyczy też pełnego `npm test`; w PowerShellu użyj `Set-Location -LiteralPath 'D:\projects\DTCode\ZebraniFE'`.

**Git Bash vs PowerShell (zmierzone 2026-09-26/27, Feature 1755):** z Git Basha `npm test` i `ng test --include` dwa razy dały „Test Files 290/291 failed, Tests no tests” (także nietknięte specy), a ten sam kod z PowerShella po `Set-Location -LiteralPath` — 291 passed. Mechanizm: gdy cwd sesji ma małą literę dysku (`d:\…` — harness resetuje cwd do `d:\projects\DTCode\ZebraniFE`), node raportuje cwd z małą literą i Vitest na Windows ładuje drugą kopię siebie. `cd /d/projects/...` w tym samym poleceniu Bash nie zawsze pomaga — wynik bywał zielony i czerwony przy identycznym poleceniu, więc „N failed / no tests” dla wszystkich plików najpierw powtórz z PowerShella, dopiero potem diagnozuj albo zlecaj „naprawę”. Powiązane: [[angular-primeng-testy-indeks]], [[workerzy-indeks]].
