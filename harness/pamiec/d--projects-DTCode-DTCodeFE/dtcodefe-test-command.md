---
name: dtcodefe-test-command
description: "W DTCodeFE testy uruchamia się przez `ng test --include`, nigdy przez `npx vitest run`"
metadata: 
  node_type: memory
  type: project
  originSessionId: 43758ff5-1ab3-4c3a-937a-0045f1096604
  modified: 2026-12-01T08:39:37.989Z
---

W repo DTCodeFE (Angular 22, builder `@angular/build:unit-test`) pojedynczy plik testowy uruchamia się przez:

```
npx ng test --include src/app/.../nazwa.spec.ts
npx ng test --include "src/app/public/home/**/*.spec.ts" --include "src/app/layout/**/*.spec.ts"
```

**`npx vitest run <plik>` NIE działa**, mimo że projekt używa Vitest. Builder Angulara musi najpierw wstawić `templateUrl` / `styleUrl` do komponentów; wywołany bezpośrednio Vitest tego nie robi i test wywala się na nierozwiązanych szablonach. Dotyczy też nietkniętych plików spec, więc nie jest to objaw zepsutego testu.

Cały zestaw: `npm test`.

**Wielka litera dysku (2026-12-01).** Z Git Basha (`cd /d/projects/...`, czyli `d:`) każdy spec, także nietknięty, kończy się błędem „Vitest failed to find the runner” (`angular:test-bed-init`), bo Vite ładuje dwie instancje vitest. `ng test` uruchamiaj z PowerShella w `D:\projects\DTCode\DTCodeFE` (wielkie `D:`). Workerzy z `-Repo D:\...` tego nie mają.

**Why:** trzech kolejnych wykonawców zadań uderzyło w tę samą ścianę, bo `npx vitest run` to naturalny odruch przy projekcie z Vitestem.

**How to apply:** pisząc plan albo instrukcję dla subagenta w tym repo, podawaj polecenie w formie `ng test --include` i zaznacz wprost, że wariant z `vitest` nie zadziała. Powiązane: [[verify-landing-visually]] — zielony `npm test` i tak nie dowodzi kontrastu, bo `axe.run` jest tam wołany z wyłączoną regułą `color-contrast`.
