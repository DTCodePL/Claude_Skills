---
name: ai-costs-moved-to-dashboard
description: AI cost card moved from Settings to Dashboard as unified CostPanel; Figma mirror still pending
metadata: 
  node_type: memory
  type: project
  originSessionId: 29551486-6da0-491e-abb2-3c4efecddddc
---

Koszty AI przeniesione w całości z Ustawień na Dashboard (pushed to main, commits `44de0b1..f06344e`, 2026-07-08, bez PBI za zgodą usera).

- Warstwa danych (`AiUsageService`, DTO `AiUsageSummaryResponse`, enum `BatchStep`, mapa `batchStepLabels`) przeniesiona `settings/` → `dashboard/`; i18n namespace `SETTINGS.AI_COST.*` → `DASHBOARD.AI_COST.*` (oba locale).
- Nowy komponent prezentacyjny `CostPanel` (`uz-cost-panel`, `dashboard/components/cost-panel/`) = jedna karta: pasek budżetu + wykresy kosztów + tabela. `ChartCard` ma teraz input `flat` (bezramkowy wariant do osadzania w panelu).
- 4 luźne kafle kosztów (SPEND, COST_BY_STEP, TOKENS, COST_BY_MODEL) usunięte z gridu; `AiCostCard` skasowany z Ustawień.

**Figma ZROBIONE** (2026-07-08, plik `NF2sMo5czLt2RCVpVHDDnb`, strona Logged/Dashboard 56:182, frame Pulpit 244:181): dodana karta „Koszty AI" (466:250) = pasek budżetu + wykresy (Koszt wg kroku, Tokeny, Dzienny wydatek AI — przeniesione i spłaszczone glify) + tabela; 3 rozrzucone kafle kosztów usunięte z gridu, reszta zreflowana w 4 pary rzędów, artboard dociągnięty do 2549px. Frame Ustawień (213:2 / 218:167) NIE miał karty kosztów — nic do usunięcia.

**Do zrobienia:** wizualny test manualny (`/dashboard` + `/settings`) — nie dało się lokalnie przez [[dev-proxy-https-redirect-cookies]] (BE 500 na /auth). Ewentualnie zaktualizować też mobilny frame dashboardu, jeśli istnieje. Zasada [[ux-changes-update-figma]] spełniona dla desktopu.
