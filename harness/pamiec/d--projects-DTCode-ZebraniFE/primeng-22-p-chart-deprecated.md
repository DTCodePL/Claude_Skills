---
name: primeng-22-p-chart-deprecated
description: PrimeNG 22.1 oznacza p-chart (primeng/chart) jako @deprecated — wykresy przez Chart.js i własny cienki komponent
metadata:
  type: reference
---

`p-chart` / `UIChart` z `primeng/chart` w PrimeNG 22.1.0 ma `@deprecated Charts will be removed in a future release in favor of PrimeUI PRO Charts`; eslint (`@typescript-eslint/no-deprecated: error`) i AGENTS.md (FE · Deprecated APIs) go blokują. W #1726 (2026-12-13) wykresy rysuje Chart.js 4.6.3 przez komponent projektu `AdminChart` (`logged/admin-dashboard/charts/admin-chart/`), bez `TimeScale` (brak adaptera dat).

**Why:** plan #1726 wybrał p-chart bez sprawdzenia deprecacji; wykonawca F3 zatrzymał się na lincie.
**How to apply:** przed wyborem komponentu biblioteki sprawdź `@deprecated` w `node_modules/<pakiet>/types` — część „Najpierw gotowa biblioteka”. Kolejne wykresy w FE używają `AdminChart` (albo jego promocji do wspólnego miejsca), nie p-chart.
