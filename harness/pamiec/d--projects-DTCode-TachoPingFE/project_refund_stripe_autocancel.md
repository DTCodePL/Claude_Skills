---
name: project-refund-stripe-autocancel
description: Stripe refund → auto-cancel subscription + correcting invoice (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 7616459a-db63-48a2-91bb-f010b80f32aa
---

PBI #1052 (Feature #267 „Zakup i subskrypcja"). Webhook Stripe `charge.refunded` (BE, reaktywnie, brak zmian UI):
pełny zwrot → **instant anulacja** (`ExpireAsync` + `CancelSubscriptionNowAsync`) + **faktura korygująca** przez
istniejący outbox (Fakturownia `kind=correction` + KSeF `gov_save_and_send` + `send_by_email`) + zdarzenia
**PAY-08/SUB-14/INV-06** + dzwonek (`SubscriptionRefunded`=14) + e-mail anulacji ×4 jęz.

Decyzje: **tylko pełny zwrot** (częściowy → `PartialRefundIgnored`); idempotencja przez rowcount `MarkPaymentRefunded`
(status Completed→Refunded=4). Mapowanie charge→payment: `StripePaymentIntentId`, fallback przez fakturę
(`GetInvoiceIdForPaymentIntentAsync` — `InvoicePayment`, bo Charge w „dahlia"/Stripe.net 52 nie ma pola invoice).

Gotchy (z review + E2E):
- **Guard `HasNewerSettledPaymentAsync`**: zwrot „przebitej" starej płatności (po reaktywacji współdzielony wiersz
  subskrypcji wskazuje nową subskrypcję Stripe) NIE anuluje bieżącej subskrypcji → `RefundProcessedNoCancel`.
- Korektę kolejkować po idempotentnym `EnqueueForPaymentAsync` (gdyby oryginał nie powstał) i PRZED anulacją Stripe
  (owiniętą try/catch), by przejściowy błąd nie pominął korekty/zdarzeń.
- Format Fakturowni korekty: [[reference_fakturownia_correction_format]].

DB: `Script00059` (Payments.RefundedAt/Amount; Invoices.InvoiceKindId/OriginalInvoiceId/CorrectionReason+FK;
AuditEventTypes 106/107/108; NotificationTypesDictionary 14). Branch `feature/1052-refund-stripe` (FE+BE),
zacommitowane=NIE (czeka). **E2E przetestowane lokalnie** (Stripe CLI refund → 201 korekta+KSeF+mail). [[project_invoices_fakturownia_ksef]] [[project_subscription_one_time_pivot]]
