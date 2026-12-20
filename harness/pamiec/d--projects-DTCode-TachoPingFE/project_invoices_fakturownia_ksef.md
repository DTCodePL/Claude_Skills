---
name: project_invoices_fakturownia_ksef
description: "Faktury przez Fakturownię (+KSeF) — outbox po każdej płatności, bezpieczne pobieranie PDF w owner/settings; pending real api_token + Enabled=true"
metadata: 
  node_type: memory
  type: project
  originSessionId: f56738e8-e1a6-4de8-acb0-0543cd1fd7cf
---

System faktur (Fakturownia + KSeF) zaimplementowany 2026-06-09 (na bazie dokumentacji github.com/fakturownia/API).

**Działanie:** dla KAŻDEJ udanej płatności P24 (checkout, odnowienie, upgrade) tworzony jest rekord faktury 'Pending' (outbox) zaraz po potwierdzeniu — w `ProcessP24WebhookCommandHandler` (po `ApplySuccessfulPaymentAsync`) oraz `CompletePendingCheckoutCommandHandler`, przez `IInvoiceQueueService` (defensywnie, nigdy nie rzuca → nie psuje płatności). Background `InvoiceIssuingService` (BackgroundServices/, wzorzec RecurringBillingService) cyklicznie woła Fakturownię (POST /invoices.json), KSeF (`gov_save_and_send` gdy KsefMode≠off), wysyłkę e-mail (send_by_email na e-mail logowania konta) i zapisuje wynik; błędy ponawia (RetryCount), po MaxRetries → 'Failed'.

**Bezpieczeństwo PDF (kluczowe):** `GET /owner/invoices/{id}/pdf` → `InvoicesRepository.GetByIdForUserAsync` JOIN-uje przez `Subscriptions.UserId`; cudza/nieistniejąca faktura → 404 (brak IDOR). PDF pobierany serwer-serwer kluczem API i streamowany — `api_token` NIGDY nie trafia do FE. `GET /owner/invoices` zwraca tylko faktury zalogowanego. FE: `InvoicesHistory` (settings/invoices-history, współdzielony desktop+mobile przez `showHeader`), sekcja `sec-history` (był placeholder).

**Netto/brutto (model NETTO — decyzja użytkownika 2026-06-09):** `Payments.Amount` oraz cennik `SubscriptionPricingService` (15/150 zł/pojazd) są NETTO. P24 pobiera BRUTTO = netto×1,23 — przez `ISubscriptionPricingService.ToGroszeGross`/`CalculateGross` (VatRate 0,23) we WSZYSTKICH 6 miejscach P24 (rejestracja: Checkout, SubscriptionController, PurchaseSubscription, RecurringBilling; weryfikacja: ConfirmPendingCheckout, PaymentReconciliation; ProcessP24Webhook używa notification.Amount). Klient płaci o 23% więcej niż przed zmianą. Faktura: net=Amount, gross=net×1,23, Fakturownia dostaje `price_net` (+ `paid`=brutto). FE: ceny są netto (labelki „netto" już były), brutto liczy `shared/pricing/vat.ts grossFromNet`; checkouty (buy-configurator, purchase/upgrade modal) pokazują dodatkowo „z VAT (23%)"; OwnerInvoiceResponse.netAmount → FE liczy brutto. Naprawiono błędną labelkę OWNER.SETTINGS.SUBSCRIPTION.VEH_PER „· brutto"→„· netto".

**Pending (ops, jak [[project_turnstile_pending_config]] / P24):** konto `https://dymekk208j.fakturownia.pl/`; w appsettings.Development `ApiToken:"b3kkfZBD2CtnM[placeholderKoncowkiAPi]"` (Damian dokończy końcówkę), `Enabled:false`→true, `KsefMode:"demo"`→prod po wgraniu certyfikatu/autoryzacji KSeF w panelu Fakturowni. Dopóki Enabled=false: enqueue tworzy 'Pending', ale job nie wystawia (no-op); own-PDF zwraca 502 FAKTUROWNIA_UNAVAILABLE.

**Schemat:** Script00032 rozszerzył istniejącą (pustą) tabelę Invoices o ExternalToken/GovStatus/GovId/EmailSentAt/RetryCount/LastAttemptAt/LastError, IssuedAt→NULL, seed statusów Pending/Issued/Failed (po Code, nie po Id — Issued już istniał=1, Pending=4, Failed=5). Faktury korygujące nieprzewidziane (brak zwrotów).

Zweryfikowane (test.user2): list 200 [], IDOR cudzej faktury→404, własna→502 (Fakturownia off), UI renderuje wiersz + „Pobierz PDF". NIE commitowane.
