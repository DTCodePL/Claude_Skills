---
name: pasuje-licencja-primeui-worktree
description: npm run build/start/test w worktree PasujeFE bez zmiennej środowiskowej nadpisuje plik licencji PrimeUI → czerwony baner „Invalid PrimeUI License” na zrzutach
metadata:
  node_type: memory
  type: project
  originSessionId: 29f0ceaa-9e5e-42a6-8f5a-f25b8604b227
  modified: 2026-11-22T20:29:47.962Z
---

Skrypty `prebuild`/`prestart`/`pretest`/`postinstall` w PasujeFE uruchamiają `scripts/generate-primeui-license.mjs`, który odtwarza `src/environments/primeui-license.generated.ts` ze zmiennej środowiskowej. W worktree bez tej zmiennej `npm run build` (albo `npm start`/`npm test`) nadpisuje klucz pustym/nieważnym i aplikacja pokazuje czerwony baner „Invalid PrimeUI License” (2026-11-22, zrzuty fali B CRM — fałszywy alarm, produkcja bez banera).

**Why:** licencja jest weryfikowana offline przy starcie (`verifyLicense`), a plik generowany nie jest w repo.

**How to apply:** w worktree uruchamiaj `npx --no-install ng serve/test/build` (nie przez `npm run`, które odpala hooki `pre*`), a po przypadkowym `npm run build` skopiuj plik z głównego repo (`nowe-worktree.sh` robi to przy tworzeniu). Treści pliku nigdy nie wypisuj — porównuj tylko md5. Powiązane: [[worktree-junction-node-modules]], [[fe-testy-z-powershell]].
