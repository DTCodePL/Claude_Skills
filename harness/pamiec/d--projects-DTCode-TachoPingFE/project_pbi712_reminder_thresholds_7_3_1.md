---
name: project_pbi712_reminder_thresholds_7_3_1
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 25721d6e-6bdd-4c44-9ef2-8d84cb2d85c2
---

PBI #712 (parent Feature #552; child tasks 723–728): progi przypomnień **14/5/1/0 → 7/3/1/+1** (7,3,1 dni przed + T+1 po terminie; BEZ dnia terminu T0). Dotyczy 3 kanałów (wspólny planner/outbox) i kierowców (28d) + pojazdów (90d).

**Kluczowe sprzężenie (jedno źródło prawdy):** progi przypomnień = `ExtraReminderDays ∪ {Upcoming, Danger}` z `dbo.TachographRules`, łączone w [[project_tachograph_rules_config]] (NotificationPlannerService.cs). Żeby usunąć 14/5 z przypomnień TRZEBA zmienić reguły na Upcoming=7, Danger=3 — co CELOWO zmienia też kolorowanie/statusy dashboardu (FE `TachographStatusService.computeStatus` → `TachographRulesService`: red ≤3, żółty ≤7). Danger=3 steruje też podziałem SMS Soon/Upcoming.

Decyzja użytkownika: ostatni ping = **1 dzień przed** (zgodnie z PBI), NIE dzień terminu. Makieta Figmy 1372-158 miała wariant T-1 z treścią „DZIŚ ostatni dzień" → zmienione na „JUTRO ostatni dzień".

**Co zmieniono (NIE zacommitowane na koniec sesji):**
- BE `Script00051 - changeReminderThresholdsTo7-3-1.sql`: TachographRules→7/3, AppConfig `Notifications.ExtraReminderDays` '1,0'→'1', `OverdueMode`→'Once' (=T+1). Idempotentny, działa też dla świeżej bazy (Script00020 sieje 14/5).
- BE composer: nowy bucket `SmsUrgencyBucket.LastDayBefore` (daysBefore==1) + pole `SmsSingleLastDayFormat` „JUTRO ostatni dzień…" ×4 jęz. (ShortChannelDigestComposer.cs, DigestContent.cs, NotificationContentProvider.cs). `Today` (<=0) zostaje jako defensywny fallback.
- FE: 3× environment fallback danger 5→3 / upcoming 14→7 + bump `CACHE_VERSION` 1→2 w tachograph-rules.service.ts (localStorage cache 24h → bump wymusza natychmiastowe pobranie nowych progów).
- Figma 1372-158: T-1 i wariant karty „DZIŚ"→„JUTRO" (przez delete/insert prefixu — zachowuje styl linku), nagłówki bez „(dziś)", liczniki +1, zbiorczy item „DZIS"→„jutro".

Build BE zielony, lint:fix+format FE czyste, skrypt zastosowany na lokalnej bazie dev ([[project_mcp_db_is_local_not_live]]) i zweryfikowany (7/3/'1'/Once). Diff: 4 pliki FE + 6 BE. **Commit: zrobił user.** DevOps: #723 FE/#724 BE/#725 DB/#726 Figma → Done, #712 → Ready for tests + assign Piotr Tuński + komentarz testerski (z ostrzeżeniem o konieczności migracji Script00051 na środowisku); #727 Manual/#728 E2e zostawione dla testera. **E2E PASS** (running stack): dashboard coloring DB→BE(/config/tachograph-rules)→FE(cache v2)→render na 7/3 — dowód: wiersz ~9 dni bez odczytu już NIE żółty (był ≤14); `effectiveReminderDays=1,3,7` + Once przez read-only SQL replikujący planner. Runtime SMS „JUTRO" zostaje do sprawdzenia przez testera na wdrożonym env z przebudowanym binarką BE (#728).
