---
name: project-notifications-devops-items
description: Azure DevOps work items dla systemu powiadomień o terminach odczytu tachografów (Feature
metadata: 
  node_type: memory
  type: project
  originSessionId: 0f100f57-aed2-4cd2-8f63-5953fdeb100c
---

System powiadomień o terminach odczytu tachografów (SMS/E-mail) został rozpisany w Azure DevOps (2026-06-11) na podstawie planu `jak-przeanalizujesz-nasz-system-clever-cascade.md` (backend-only, smsplanet.pl + własny SMTP; WhatsApp poza zakresem → fallback SMS).

Struktura: **Epic #67 „Moduły" → Feature #552 „Powiadomienia o terminach odczytu tachografów"** → 3 PBI (podział wg obszarów testowalnych, każdy z 6 taskami FE/BE/DB/Figma/Manual/E2e):
- **PBI #553** — Przypomnienia e-mail (fundament: Script00034 + planner + dispatcher/outbox + szablon e-mail). Taski 556-561.
- **PBI #554** — Przypomnienia SMS (smsplanet client/sender + delivery webhook + Polly). Taski 562-567.
- **PBI #555** — Niezawodność: alerty administratora (AdminAlertService) + watchdog + health endpoint. Taski 568-573.

Opisy PBI + Manual/E2e/Figma = **nietechniczne** (dla testera), FE/BE/DB = techniczne (dla deweloperów). PBI #553/#554 mają osadzone screenshoty z Figmy (e-mail node 788:158, SMS node 1372:158) jako załączniki ADO.

Plan implementacyjny i fakty domenowe: [[project_sms_reminders_design]]. Schemat = Script00034 (4 tabele: NotificationOutbox, NotificationOutboxItems, ServiceHeartbeats, słowniki). Nic jeszcze nie zaimplementowane w kodzie — to tylko backlog.
