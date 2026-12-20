---
name: project_stripe_migration_e2e
description: Pełne E2E migracji P24→Stripe (czerwiec 2026) — przetestowane ścieżki + znalezione/naprawione bugi
metadata: 
  node_type: memory
  type: project
  originSessionId: b0e2a413-911e-460f-8eb7-2489ce68465f
---

Pełne E2E wszystkich ścieżek płatności po migracji P24→Stripe (branch feature/stripe-migration, 25 VI 2026). Lokalnie: BE https://localhost:7233 (profil `https`, NIE domyślny `http`:5047 — FE proxy.conf.js celuje w 7233), FE 4200, `stripe listen --forward-to https://localhost:7233/payments/stripe/webhook --skip-verify` (whsec w appsettings.Development MUSI = whsec z `stripe listen`; API `dahlia` 2026-05-27). mssql MCP = lokalna baza dev (ta sama co lokalny BE).

**Przetestowane LIVE (Playwright + DB + Stripe CLI):**
- A. Zakup subskrypcji (mode=subscription, 4242) → konto+Active+Payment Completed+karta zapisana+faktura Fakturownia(ExternalInvoiceId)+KSeF(GovStatus demo_processing), VAT 553,50/450/103,50 ✅
- B. Idempotencja: efekty pojedyncze ✅
- C. Dopłata floty KARTĄ (mode=payment, proracja jednorazowa 184,50) → sub quantity↑ w Stripe bez podwójnej proracji, period unchanged ✅
- D. Dopłata floty BLIK-iem (mode=payment, async_payment_succeeded) → quantity↑ ✅
- E. Anuluj (cancel_at_period_end=true, CancelledAt+RecurringEnabled=false, Active do końca okresu) + Wznów (odwrotnie) ✅
- G. Odnowienie przez Stripe Test Clock → invoice.paid → Payment Completed + Fakturownia/KSeF + AdvancePeriod ✅ (ale patrz BUG #3)

**3 BUGI znalezione podczas E2E:**
1. (NAPRAWIONY) Idempotencja webhooków: `WebhookExists` (sprawdź) + `SaveWebhook` (wstaw) to wyścig — współbieżna podwójna dostawa → duplicate-key 2601 na UX_PaymentWebhooks → 500 (Stripe ponawia w nieskończoność). Fix: try/catch `SqlException 2601/2627` wokół SaveWebhookAsync → return Ok (200). LIVE-zweryfikowany ('concurrent duplicate delivery ignored').
2. (NAPRAWIONY) `GetByUserIdAsync.Sql` i `GetByCompanyGuidAsync.Sql` NIE selectowały `StripeCustomerId`/`StripeSubscriptionId` (a `GetByIdAsync` tak). PurchaseSubscription ładuje sub przez GetByUserId → guard `current is { StripeSubscriptionId: not null, StripeCustomerId: not null }` padał → dopłata floty szła w gałąź (re)subskrypcji = NOWY mode=subscription Checkout 738/rok zamiast jednorazowej 184,50 (utworzyłby DRUGĄ subskrypcję Stripe na tej samej encji). Fix: dodać obie kolumny do SELECT.
3. (NAPRAWIONY + re-test Test Clock) Odnowienie — podwójne przesunięcie okresu zależne od kolejności webhooków. Było: `AdvancePeriodAsync` (invoice.paid) WZGLĘDNY `DATEADD(YEAR,1,NextBillingAt)`; `MirrorStripeAsync` (customer.subscription.updated) ABSOLUTNY `current_period_end` — gdy mirror pierwszy, advance liczył od zmirrorowanej wartości → przeskok o rok (2026→2028). Fix: invoice.paid ustawia okres ABSOLUTNIE z `invoice.Lines.Data[0].Period.Start/End` (nowy `AdvancePeriodAsync(subId, periodStart, periodEnd)` + SQL); H-grace liczona od `Period.Start`+graceDays (nie od NextBillingAt). Oba handlery piszą to samo → niezależne od kolejności. Re-test Test Clock: 2026→2027 (pojedynczy advance). To samo naprawiło zawyżone okno karencji w H.

**ZREALIZOWANE w tej turze (czerwiec 2026):**
- H — LIVE-zweryfikowany Test Clock (karta dobra na 1. fakturę → swap na `pm_card_chargeCustomerFail` → advance): invoice.payment_failed → PastDue(5)+GraceUntil + realny e-mail „We couldn't collect your payment" wysłany. Handler był poprawny; jedyny błąd to grace zawyżone przez bug #3 (naprawione).
- F. Zmiana karty (mode=setup) ZAIMPLEMENTOWANA+LIVE: nowy `POST /subscription/change-card` (SubscriptionController) → `CreateSetupCheckoutSessionAsync` z Metadata[subscriptionId]=**Stripe sub id** (webhook setup używa go wprost do SetSubscriptionDefaultPaymentMethod). GOTCHA: setup wymaga `Currency="pln"` + `PaymentMethodTypes=["card"]` (inaczej „Missing required param: currency"). Odświeżanie wyświetlanej karty: webhook setup woła nowe `RefreshSavedCardAsync`→`PaymentInstrumentsRepository.UpdateCardAsync` (TryCaptureCard pomijał gdy karta już jest). FE: przycisk „Zmień kartę" w `.pay-card` (subscription-settings, desktop), `subscription.service.changeCard()`, powrót `?cardChanged=1`→toast+czyść param; i18n CHANGE_CARD_SUCCESS/ERROR ×4. Test: visa 4242→mastercard 4444 (DB instrument + Stripe default + panel). Audit SUB-13. **Mobile parytet DOROBIONY (live-test 390px): 2 nowe bottom-sheety w mobile/ — `subscription-payment-sheet` (zmiana karty) i `subscription-cancel-sheet` (anuluj/wznów, wariant wg cancelledAt); settings-mobile-page rows PAYMENT_METHOD i CANCEL_SUBSCRIPTION (były placeholderem „coming soon") teraz realne, wiersz dynamiczny CANCEL↔RESUME, danger gdy nie anulowana; ?cardChanged=1 też obsłużone na mobile; reuse globalnych `.sheet-*` z _sheet.scss; i18n CHANGE_CARD_HINT + ROW.RESUME_SUBSCRIPTION ×4.**
- I. Ręczne wznowienie Expired (`POST /subscription/pay`): endpoint BE + `subscription.service.pay()` istnieją, trigger UI niejasny (brak przycisku w subscription-settings) — NIE dotknięte, do weryfikacji.

Sub jednego użytkownika: UNIQUE `UQ_Subscriptions_UserId` (1 sub/user na zawsze). Test Clock renewal: sub Stripe musi powstać przez API (Checkout nie podpina test clocka); podpiąć encję DB do usera z danymi faktury (albo system user 1 — `ResolveBillingDataIdAsync` auto-tworzy snapshot BillingData gdy brak).
