---
name: ng-test-po-zmianie-wersji-npm-test
description: "Po zapisie nowej wersji (release_version.py --write) samo `npx ng test` pada na register-version-endpoint.spec.ts; uruchamiaj `npm test -- --watch=false`"
metadata:
  type: project
---

Po podbiciu wersji FE test `src/register-version-endpoint.spec.ts` pada z `expected '1.36.2' to be '1.36.3'`, gdy pakiet
uruchomiono przez `npx ng test` (2026-12-23, #2518). To nie regresja: `src/environments/build-metadata.generated.ts`
odświeża dopiero krok `pretest` (`npm test`) albo `prebuild` (`npm run build`).

**Why:** `ng test` omija kroki npm, więc plik niesie numer sprzed podbicia.

**How to apply:** pełny pakiet po zapisie wersji uruchamiaj jako `npm test -- --watch=false`. Powiązane: [[ng-test-pada-przez-pozostawiony-dev-server]].
