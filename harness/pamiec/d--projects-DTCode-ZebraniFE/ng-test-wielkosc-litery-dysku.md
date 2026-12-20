---
name: ng-test-wielkosc-litery-dysku
description: "ng test (Vitest) pada „Vitest failed to find the runner” na KAŻDYM specu, gdy cwd/--repo to d:\\ (mała litera) — uruchamiaj z D:\\"
metadata:
  node_type: memory
  type: feedback
  originSessionId: aa079694-0d47-4cb0-b61e-85677ce7b465
  modified: 2026-11-12T21:03:59.823Z
---

`ng test` (Angular unit-test builder + Vitest 4) uruchomiony z katalogu `d:\projects\DTCode\ZebraniFE` (mała litera dysku — tak startuje bieżący katalog sesji Claude Code) kończy się na każdym pliku błędem „Vitest failed to find the runner” w `angular:test-bed-init:16:5`, 0 testów, kod 1. Ten sam spec z `D:\projects\DTCode\ZebraniFE` przechodzi (Vitest ładuje się dwa razy przez różne ścieżki). Zmierzone 2026-11-12 przy odbiorze FE-W (#2368): 698/698 plików „failed”, pojedynczy niezwiązany spec też — po `Set-Location 'D:\…'` zielono.

**Why:** fałszywy alarm „BŁĘDY” w `fala-odbior --pelny` kosztował ~6 wywołań diagnozy; łatwo go wziąć za regresję wykonawcy.

**How to apply:** `fala-odbior.py` i `ng test` dla FE uruchamiaj z PowerShella po `Set-Location 'D:\projects\DTCode\ZebraniFE'` i z `--repo 'D:\projects\DTCode\ZebraniFE'` (wielka litera), nie z Basha `cd /d/...` ani z `--repo .`. Objaw „0 test” na wszystkich plikach + „failed to find the runner” = najpierw sprawdź literę dysku. Powiązane: [[angular-primeng-testy-indeks]], [[workerzy-indeks]].
