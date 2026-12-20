---
name: project_recurring_billing_hangfire
description: "Płatności cykliczne subskrypcji przeniesione z ręcznej pętli BackgroundService na joby Hangfire (trwały harmonogram, multi-instance, dashboard, guard anty-podwójne-obciążenie, endpointy testowe pre-prod)"
metadata: 
  node_type: memory
  type: project
  originSessionId: bffa3114-0240-45fc-80f6-c5c7f6da51bd
---

Odnowienia subskrypcji (BE) zhartowane pod „100% niezawodność" — przeniesione z ręcznych pętli `while + Task.Delay` (IHostedService) na **Hangfire 1.8.23** (Hangfire.AspNetCore + Hangfire.SqlServer, storage w `DefaultConnection`, schema `[HangFire]`). Build net10.0 czysty; **e2e ZWERYFIKOWANE** (16 VI 2026, mock, konto test.user2 UserId=2 = Administrator). **Pending: commit + 3 decyzje usera.**

**E2E REALNY (P24 sandbox, 16 VI 2026, MockMode=false) — PRZESZEDŁ:** pełny przepływ usera 1:1 przez Playwright (FE buy → realna karta na P24 sandbox + 3DS → konto+subskrypcja+realny instrument refId) ORAZ odnowienie z **realnym `card/charge`→201** → płatność odnowieniowa Completed (realny orderId) → AdvancePeriod +1 rok → Active. Szczegóły/test-card w [[przelewy24-integration]]. Guard 26h trzeba obejść postarzeniem 1. płatności. Potwierdzenie obciążenia przez reconciler (~2,5 min, webhook zależy od ngrok).

**E2E (mock) — wynik:** schema Hangfire auto-instaluje się przy starcie; oba recurring joby zarejestrowane (recurring-billing `* * * * *`/test, pending-payment-reconciliation `*/2 * * * *`, UTC); renewal → Payment Completed (netto 150 = 15×10/mc), okres +1 mc, status Active, heartbeat processed=1, faktura w kolejce (netto 150/brutto 184,50/VAT 34,50); **guard udowodniony obustronnie** (w oknie 26h → processed=0, brak 2. płatności, sub→PastDue przez EnforceLapsed; po postarzeniu płatności poza okno → nowa płatność, sub→Active); health `/api/health/recurring`=200 healthy; dashboard `/hangfire` bez auth=401, z adminem=200; `POST /admin/billing/mark-due/{id}`=204 (NextBillingAt=teraz), `POST /admin/billing/run-recurring-now`=200 {jobId}. GOTCHA testowe: proces BE startowany z CLI/run_in_background jest ubijany między turami (rób testy zależne od BE w JEDNEJ turze, curl `--retry` zamiast `sleep`); UPDATE na Payments przez sqlcmd wymaga `SET QUOTED_IDENTIFIER ON` (filtrowany indeks).

**Co zrobione (commit jeszcze nie zrobiony):**
- 2 hosted services USUNIĘTE → joby Hangfire: `Payments/Jobs/RecurringBillingJob.cs` (cron `Recurring:Cron`, domyślnie co godzinę `0 * * * *`) i `Payments/Jobs/PendingPaymentReconciliationJob.cs` (cron `Reconciliation:Cron`, `*/2 * * * *`). Oba `[DisableConcurrentExecution]` (distributed lock → multi-instance safe); billing dodatkowo `[AutomaticRetry(Attempts=0)]` (nie ponawiać całego skanu — ryzyko ponownych obciążeń; ponowienie = kolejny tick + cykl PastDue/karencja). Logika biznesowa 1:1 ze starych serwisów. Rejestracja recurring jobów w `Startup.Configure` (IRecurringJobManager, TimeZoneInfo.Utc).
- **Guard anty-podwójne-obciążenie** (kluczowy — Hangfire sam tego NIE rozwiązuje): `GetDueForRenewalAsync.Sql` ma `NOT EXISTS` na Payments (Pending/Completed, IsProrated=0) z ostatnich `Recurring:MinRechargeWindowHours` (26h). Sygnatura repo zmieniona: `GetDueForRenewalAsync(now, minRechargeWindowHours)`.
- **Naprawiono głodzenie po restarcie**: stara pętla miała `Task.Delay` na POCZĄTKU → 1. przebieg 24h po starcie; przy częstych restartach mikr.us mógł nie odpalać wcale. Hangfire cron jest trwały (w SQL).
- **Dashboard** `/hangfire` z `Infrastructure/Hangfire/AdminDashboardAuthorizationFilter` (rola Administrator, JWT z cookie accessToken; po UseAuthentication/Authorization). Daje też „Trigger now" do testów. Proxy FE: dodane bloki `/hangfire` + `/hangfire/**` BEZ bypassHtmlRequests.
- **Health** `GET /api/health/recurring` (200/503) — `Queries/Payments/GetRecurringBillingHealth`, czyta heartbeat `HeartbeatKeys.RecurringBilling` (job robi UpsertHeartbeatAsync: LastRunAt zawsze, LastSuccessAt na sukces) + `CountOverdueRenewalsAsync`. Progi w RecurringOptions (HealthMaxRunAgeMinutes=180, HealthOverdueThresholdHours=6).
- **Testowanie pre-prod bez czekania**: `AdminBillingController` (`admin/billing`, [Authorize Administrator] + gate flagą `Testing:BillingShortcutsEnabled`): `POST /mark-due/{id}` (NextBillingAt=teraz, repo `MarkDueNowAsync`) i `POST /run-recurring-now` (Enqueue RecurringBillingJob). Flaga: appsettings.json=false (PROD!), appsettings.Development.json=true. Komendy w `Commands/Admin/MarkSubscriptionDue` + `RunRecurringBillingNow`.

**DECYZJE DO POTWIERDZENIA przez usera (3):** (1) schema Hangfire jest auto-zarządzana (PrepareSchemaIfNecessary=true) i ŚWIADOMIE NIE dodana do DbDiagram.dbml ani do Script{NNNNN} — odstępstwo od reguły CLAUDE.md „tabela→DbDiagram+Script"; (2) czy dashboard ma być dostępny na prod; (3) na prod `Testing:BillingShortcutsEnabled` MUSI zostać false.

Powiązane: [[project_owner_subscription_purchase]], [[reference_przelewy24_recurring_api]], [[project_przelewy24_integration]], [[project_inapp_notification_center]] (heartbeaty/ServiceHeartbeats), [[project_dev_proxy_route_prefixes]], [[feedback_db_migrations]].
