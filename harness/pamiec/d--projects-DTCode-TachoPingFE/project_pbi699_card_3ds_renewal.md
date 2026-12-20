---
name: project_pbi699_card_3ds_renewal
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 796d9e49-4d8c-4cf2-897f-3f27f4659ea5
---

PBI #699 (HOLE-5): odnowienie kartą wymagające 3DS (SCA) nie jest już cicho odrzucane; dodano też brakujące maile porażki odnowienia.

**Co zmienione (zaimplementowane, build BE czysty, FE lint/format czyste):**
- `RecurringBillingJob.ChargeRenewalAsync` (gałąź karty): `ChargeCardAsync` → `ChargeCardWith3dsAsync`. 3 wyniki: `null`→Failed+PastDue+mail porażki; `RedirectUrl`→stan `RequiresAction`+karencja+mail 3DS; `RedirectUrl==null`→frictionless, czeka na webhook. BLIK (`ChargeByAliasAsync`) bez zmian (brak 3DS).
- Nowy `PaymentStatus.RequiresAction=5` (seed słownika) + `Payments.ActionUrl`/`ActionExpiresAt` (Script00050, DbDiagram zaktualizowany). `MarkPaymentRequiresActionAsync` w repo.
- **Luka szersza niż 3DS**: wcześniej ŻADEN mail nie szedł przy porażce odnowienia. Dodano `SendRenewalFailedEmailAsync` + `SendCardActionRequiredEmailAsync` (×4 języki, reuse szablonu `SubscriptionNotification`, InvoiceLine=linia statusu z datą karencji). Mail porażki wysyłany RAZ na przejściu Active→PastDue (`HandleFailureAsync`/`EnterGraceAsync`) oraz w webhooku przy `!verified` dla odnowienia (BillingIntervalId==null). Sukces=istniejący `SendSubscriptionRenewalEmailAsync`.
- Guard `GetDueForRenewalAsync.Sql`: pojedynczy wznawialny link 3DS na całą karencję (EXISTS na PaymentStatusId=5 z ActionExpiresAt>now), bez ponawiania co tick.
- `GET /subscription` summary: `requiresPaymentAction`+`paymentActionUrl` (DAO+SQL subquery+kontroler). FE: ekran P7 „Nie udało się pobrać opłaty / Zaktualizuj kartę" jako banner w `owner/.../subscription-settings` (redirect `window.location` na paymentActionUrl), i18n `OWNER.SETTINGS.SUBSCRIPTION.ACTION_TITLE/DESC/BTN`.
- Figma (Buy page, key aF4IGcuZGCT2rgdl1o9E7g): seria to S1–S7 + M1–M3 (NIE „P1–P7"); dodano M4 result-screen klonując M3 „BLIK oczekiwanie" → desktop `1719:2914`, mobile `1721:3052` (amber warning box, ikona trójkąt, tab „Karta" aktywny, przycisk „Zaktualizuj kartę").

**Decyzje:** brak nowych kodów audytu (PAY-04/SUB-10 wystarczają — nowe wymagałyby seedu słownika AuditEventTypes + i18n event-logu). Maile przez `subscriptions.GetUserEmailAndLanguageAsync`.

**Status:** świadomie NIEPILNE, **zablokowane** do włączenia rekurencji kartą przez P24 + działającego webhooka (HOLE-4 / [[project_bug706_webhook_url_api]]). E2E na realnym 3DS dopiero po odblokowaniu. **Zacommitowane+wypchnięte na main: BE a7f3392 (17 plików), FE 8b1e318 (8 plików)** — commit przez pathspec, świadomie POMINIĘTE niepowiązane zmiany BE (osobny feature usuwania instrumentu płatniczego: IPaymentInstrumentsRepository/PaymentInstrumentsRepository/SubscriptionRepository/LinkPaymentInstrumentAsync.Sql/DeleteAsync.Sql/PaymentReconciliationService). Plan: `C:\Users\Damian\.claude\plans\https-dev-azure-com-dtcode-tachoping-wor-happy-axolotl.md`. Powiązane: [[project_recurring_billing_hangfire]], [[project_przelewy24_recurring_api]], [[project_owner_subscription_purchase]].
