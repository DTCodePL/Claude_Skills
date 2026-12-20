---
name: ng-test-filtrowanie-include-filter
description: "Pojedynczy spec w ZebraniFE uruchamia się przez `ng test --include <ścieżka>`; flagi w stylu Jest (`--test-pathPattern`) nie istnieją i kończą się exit 1"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 4ea7f6f8-80f9-42eb-bafa-e0b1d68787fb
  modified: 2026-09-22T15:58:26.553Z
---

`npm test` to `ng test` (builder `@angular/build:unit-test`, runner Vitest). Żeby puścić
jeden plik specyfikacji zamiast całych 251:

```
npx ng test --include "src/app/.../foo.spec.ts" --watch false --reporters verbose
```

- `--include` — glob PLIKÓW względem korzenia projektu (domyślnie `**/*.spec.ts`).
- `--filter` — regex po NAZWACH testów i suite'ów, nie po ścieżkach.
- `--reporters verbose` wypisuje nazwy pojedynczych testów (potrzebne, gdy chcesz dowodu,
  że nowe testy naprawdę się wykonały, a nie tylko że suma rośnie).

**Why:** flagi z Jesta (`--test-pathPattern`) i vitestowe `-t` nie przechodzą przez CLI
Angulara — kończą się gołym `exit 1` bez komunikatu, co wygląda jak padnięty test.
Zmarnowane dwa przebiegi 2026-09-22.

**How to apply:** filtrując pojedynczy spec, sięgaj po `--include` (plik) albo `--filter`
(nazwa); pełną listę flag daje `npx ng test --help`. Przy całym zestawie pamiętaj o
[[ng-test-pada-przez-pozostawiony-dev-server]].
