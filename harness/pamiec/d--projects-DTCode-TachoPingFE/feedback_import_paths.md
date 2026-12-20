---
name: feedback-import-paths
description: "Gdy ścieżka względna ma wiele poziomów w górę (../../..), użyj ścieżki absolutnej od src/ lub innego skonfigurowanego path aliasu"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d526af9f-2949-4e1e-a842-dc1324643515
---

Gdy import wymaga wielu poziomów `../` (np. 5+), użyj ścieżki od `src/` lub skonfigurowanego aliasu TypeScript zamiast długiej ścieżki względnej.

**Why:** Długie ścieżki `../../../../../../../` są nieczytelne i kruche — zmiana struktury katalogów psuje je masowo.

**How to apply:** Sprawdź `tsconfig.json` pod kątem skonfigurowanych `paths` aliasów. Jeśli projekt ma alias np. `@app/*` → `src/app/*`, użyj go. Jeśli nie ma aliasów, rozważ import od `src/app/...` jeśli TypeScript jest skonfigurowany z `baseUrl: "src"`.
