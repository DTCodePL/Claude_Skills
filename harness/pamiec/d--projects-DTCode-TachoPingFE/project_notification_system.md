---
name: project_notification_system
description: "System powiadomień o terminach odczytu tachografów (SMS/e-mail) — outbox + planner/dispatcher/watchdog, Script00034"
metadata: 
  node_type: memory
  type: project
  originSessionId: 92447d16-3f91-4f8c-98d5-7bbc8b3545e7
---

Zaimplementowany (2026-06-11) system powiadomień o zbliżających się terminach odczytu tachografów dla kierowców/pojazdów. Plan: `~/.claude/plans/jak-przeanalizujesz-nasz-system-clever-cascade.md`.

**Architektura (BE, `TachoPingBE`):** outbox z gwarancją dostarczenia — 3 hosted services w `BackgroundServices\`: `NotificationPlannerService` (co 15 min, idempotentnie planuje digesty per właściciel+kanał+dzień), `NotificationDispatcherService` (co 60 s, claim UPDLOCK/READPAST → re-walidacja → render → wysyłka → backoff/DeadLetter, at-least-once), `NotificationWatchdogService` (co 10 min, alerty admina + cooldown). Tabele: `NotificationOutbox` + `NotificationOutboxItems` + `ServiceHeartbeats` + 3 słowniki (Script00034). Repo: `NotificationOutboxRepository`, `ServiceHeartbeatsRepository`. Kanały przez `INotificationChannelSender` (`Notifications\`): `EmailDigestSender` (szablon `EmailTemplates\TachographReminder`), `SmsPlanetSender`/`FakeSmsSender`. Treści i18n (4 jęz.) w `NotificationContentProvider`. Health: `GET /api/health/notifications` (200/503 pod UptimeRobot). Delivery webhook SMS: `POST /sms-webhook` (HMAC).

**Konfiguracja biznesowa** w `dbo.AppConfig` (`Notifications.*`: ReminderDaysBefore=14,5,1; OverdueMode=Daily; SendHourLocal=08:00; flagi kanałów; AdminAlertEmails). **Sekrety** w appsettings sekcja `SmsPlanet`/`Notifications`. Odbiorca = WŁAŚCICIEL (`ContactData`), język = `Users.LanguageId` re-resolvowany przy wysyłce. Subskrypcje Active+PastDue.

**PENDING (do uzupełnienia przez użytkownika):**
- `SmsPlanet.ApiToken` w `appsettings.Development.json` = placeholder `ybBn9Rl93c741073ce834976829f84ddd9PLACEHOLDER` → wstawić realny.
- `SmsPlanet.WebhookSignatureKey` (panel smsplanet API→Webhooks), `From` (zatwierdzona nazwa nadawcy przez `addSenderField`), `Enabled=true` gdy gotowe (dziś false → `FakeSmsSender`).
- Test wysyłki na REALNĄ skrzynkę/numer NIE wykonany (akcja zewnętrzna) — zweryfikowano build + cały łańcuch SQL na żywej bazie + boot 3 serwisów + health 200.
- WhatsApp = osobny, przyszły flow (kontakty WHATSAPP → fallback SMS); zob. [[project_tacho_ping]].
- Zmiany NIE zacommitowane (gałąź main).
