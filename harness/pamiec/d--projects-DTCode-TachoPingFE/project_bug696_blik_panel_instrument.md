---
name: project_bug696_blik_panel_instrument
description: Bug
metadata: 
  node_type: memory
  type: project
  originSessionId: 52f6a471-ef53-4ca0-8ae0-bb3e3c40ab69
---

Bug ADO #696 (HOLE-2, Severity 2-High): zakup/upgrade BLIK **z panelu zalogowanego** nie zapisywał instrumentu płatniczego → `Subscriptions.PaymentInstrumentId` NULL → `GetDueForRenewalAsync` (INNER JOIN PaymentInstruments) pomijał subskrypcję → cicha śmierć przy odnowieniu (Active→PastDue→Expired). Zakup anonimowy NIE dotknięty (czerpie metodę z `PendingCheckouts.PaymentMethod`).

Przyczyna: płatność z panelu domyka **rekoncyliacja** (owner-polling `GetPaymentStatusQueryHandler`→`TryReconcileAsync`, bez karencji — częstszy sprawca niż patrol `PendingPaymentReconciliationJob`), która woła `ApplySuccessfulPaymentAsync` bez MethodId/aliasu → `isBlik=false` → BLIK jak karta → `GetCardInfoAsync` null → wyjście bez zapisu. To **wyścig**, nie martwy webhook (HOLE-4): rekoncyliacja oznacza płatność Completed PRZED webhookiem, a webhook potem ucina się na `Status==Completed`. `Payments` nie utrwalał metody.

Fix (wariant B z ticketu): ZACOMMITOWANY na main (3c956da), E2E PASS lokalnie (BEFORE: card/info 404 → instrument NULL; AFTER: Type=Blik, Reference=sessionId), #697 Fix=Done, #696=Ready for tests (Piotr), wdrożony na PreProd (Actions BE+FE z main, success). Dodano **`Payments.PaymentMethod` nvarchar(10)** (Script00048 — DbUp auto-apply via `EmbeddedResource **\*.sql`; DBML zaktualizowany). `PurchaseSubscriptionCommandHandler` zapisuje `command.Payment.PaymentMethod`; `TryReconcileAsync` ustawia `BlikAliasValue = IsBlik(payment.PaymentMethod) ? payment.SessionId : null` (alias PAYID = sessionId, jak rejestruje `chargeByCode`). GOTCHA: `BlikAliasValue`≠null SAMO flipuje `isBlik` i daje alias wprost — `MethodId` zbędny. SELECT-y `GetByIdAsync`/`GetPendingForReconciliation`/`GetBySessionId` dostały `[PaymentMethod]` (Dapper auto-map). Pod-taski: #697 Fix, #698 Retest.

Powiązany ODRĘBNY bug **#706** (root cause HOLE-4): webhook P24 trafia w SPA (Angular index.html 200) zamiast w BE, bo `StatusUrlBase` (env `P24_STATUS_URL_BASE` w deploy-mikrus.yml) nie ma `/api`, a FE prod/preprod używa `apiUrl: '/api/'` → wszystko domyka wolny polling → dlatego #696 boli na pre. Fix #696 jest niezależny (defense-in-depth). Poza zakresem: backfill 6 sierot na pre (RecurringEnabled=1 + PaymentInstrumentId NULL). Powiązane: [[project_recurring_billing_hangfire]], [[reference_przelewy24_recurring_api]], [[project_przelewy24_integration]], [[reference_e2e_standard_password]].
