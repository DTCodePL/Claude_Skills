---
name: git-worktree-remove-przechodzi-przez-junction
description: "`git worktree remove --force` na Windows wchodzi w junction node_modules i kasuje PRAWDZIWY katalog repo; junction nie działa też z esbuildem (ścieżki fontów)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5e0e3e97-4684-460d-94e6-a29d19358c4f
  modified: 2026-09-18T10:08:20.687Z
---

2026-09-18: żeby uruchomić spec w izolacji od cudzych zmian w drzewie, założyłem worktree
w scratchpadzie i podpiąłem `node_modules` junctionem (`mklink /J`) do repo. Dwa skutki:

1. esbuild rozwiązuje junction do prawdziwej ścieżki i skleja `…\zfe-wt\D:\projects\…\primeicons.eot`
   — build padł na `angular-css-resource`, spec nie ruszył.
2. `git worktree remove --force` **wszedł do junctiona i wyczyścił prawdziwy `node_modules`
   repozytorium**. `npm ci` dodatkowo padł na `EPERM esbuild.exe`, bo trzymał go dev server
   drugiej sesji — trzeba było prosić o zgodę na ubicie `ng serve` (PID z `netstat`/`tasklist`).

**Why:** izolacja przez worktree jest atrakcyjna przy równoległych sesjach
([[rownolegle-sesje-w-jednym-repozytorium]]), ale na Windows z junctionem kosztuje pełną
reinstalację i czyjś dev server.

**How to apply:** przy cudzych zmianach łamiących kompilację bundla testowego — **poczekaj
i ponów** (tamta sesja domyka swój stan w minutach), a nie izoluj. Jeśli worktree jest
naprawdę potrzebny: pełne `npm ci` w worktree (bez linków), a przed `worktree remove`
usuń link ręcznie (`rmdir node_modules` na junctionie, nigdy `rm -rf`). Wzorzec: samo
`--include` w `ng test` nie izoluje — builder kompiluje cały `tsconfig.spec.json`.
Pokrewne: [[ng-test-pada-przez-pozostawiony-dev-server]], [[brief-zakaz-zabijania-procesow]].

**Dopisek 2026-11-03 (Bug #2331):** worktree z junctionem do `node_modules` zadziałał do przebiegu czerwieni
(`ng test --include` na starym commicie dał prawdziwe asercje). Ale `ng test` w worktree i w repo głównym
**uruchomione równolegle** dały w repo „Test Files 1 failed / no tests” (wspólny cache pod junctionem) —
powtórka w pojedynkę: 4/4. Przebiegi czerwień/zieleń uruchamiaj sekwencyjnie.

**Powtórka 2026-12-12 (paczka #3462) — mimo tej notatki.** Przy sprzątaniu worktree `_robocze/3462-bugi/wt/fe-base`
(junction `node_modules` → repo) zwykłe `git worktree remove` **bez `--force`** też weszło w junction, skasowało
m.in. `@angular` w prawdziwym `node_modules` i padło na „Invalid argument”. Naprawa: `[IO.Directory]::Delete(<junction>, $false)`,
zabicie osieroconych procesów starego `ng serve` z tej ścieżki (node `ng.js serve`, `esbuild.exe`, `dart.exe` trzymały
pliki → `npm ci` EBUSY), potem `npm ci` w repo (619 pakietów z lockfile'a) i kontrola eslint + jeden spec.
**Przed KAŻDYM `worktree remove` / `rm -rf` katalogu roboczego:** `Get-ChildItem <katalog> -Recurse -Force -Attributes ReparsePoint`
→ każdy link usuń samym `[IO.Directory]::Delete(p, $false)`, dopiero potem usuwaj katalog.
