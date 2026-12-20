---
name: project_buyer_invoice_data_refactor
description: Refactor — faktura obowiązkowa przy KAŻDYM zakupie; nabywca wybiera Osoba prywatna (imię+nazwisko+adres) albo Firma (NIP+nazwa+adres); usunięty toggle wantsInvoice; dane nieusuwalne (tylko edycja)
metadata: 
  node_type: memory
  type: project
  originSessionId: e7a116f7-6e1b-4053-83d7-779f62218576
---

Duży refactor (2026-06-09/10). **STATUS: Figma + kod (BE+FE) wdrożone i zweryfikowane statycznie**
(dotnet build OK, ng build dev OK = bundling przeszedł, eslint 0 błędów, prettier czysty). Runtime
E2E (Playwright osoba/firma + „faktura zawsze") ZABLOKOWANE do czasu odtworzenia bazy przez usera
(baza `TachoPingBE` nie istnieje → backend 500 → app-init FE pada na /public/500). Nie commitowane.
Powód: każda płatność P24
generuje fakturę (Fakturownia/KSeF), więc dane nabywcy muszą być ZAWSZE — albo na firmę, albo na
osobę fizyczną. Wcześniej faktura była opcjonalna (toggle „Chcę fakturę VAT"), a dla osoby BE nie
wysyłał adresu.

**Decyzje (z użytkownikiem):**
- Rejestracja (`auth/register`) bez zmian (e-mail+hasło); dane do faktury tylko w punktach zakupu.
- Ścisłe albo/albo: firma = NIP+nazwa+adres; osoba = imię+nazwisko+adres (brak imienia przy firmie).
- **Model danych:** `Users.FirstName/LastName/Phone` zostają pod marketingiem (sekcji marketingu
  NIE ruszamy). `BillingData` dostaje WŁASNE `FirstName/LastName` (NOWE kolumny) — tożsamość do
  faktury samowystarczalna w BillingData. Dyskryminator implicytny: `isCompany = TaxId != null`.
- Faktura zawsze, dane nieusuwalne — usuwamy `wantsInvoice` (DTO/UI) i `ClearForUserAsync`.
- Baza odtwarzana od zera (brak legacy) — schemat zmieniamy czysto.
- Domyślny typ w UI = **Firma**.

**Plan etapów (plik planu: C:\Users\Damian\.claude\plans\fizzy-booping-wadler.md):**
- DB: `BillingData ADD FirstName/LastName`; `PendingCheckouts DROP WantsInvoice`; DbDiagram.dbml.
- BE: `BillingDataEntity`+repo SQL (Create/Update/GetByUser); `CheckoutRepository` insert; faktura
  `GetPendingForProcessingAsync.Sql` czyta FirstName/LastName z `bd` (nie `u`); `InvoiceIssuingService.
  BuildInvoice` wysyła adres OSOBY (usuń bramkę isCompany); usuń WantsInvoice z Checkout/Purchase/
  UpdateBillingData; siatka bezpieczeństwa: sweep płatności Completed bez faktury.
- FE: wspólny `BuyerIdentityFields` (2 karty osoba/firma, NIP-lookup `CompanyLookupService` +
  `shared/validators`); buy-form, subscription-purchase-modal, ustawienia (invoice-settings +
  vat-invoice-sheet); DTO (checkout/purchase/update-billing/summary-response); buy-draft;
  prefill modala 1. logowania z danych płatności; i18n x4. Public/Buy dodaje checkbox zgody cyklicznej.

**Figma (GOTOWE, zaakceptowane):** komponent `Common/DetailsData → „Dane do faktury"` (warianty
Typ=Osoba|Firma × Widok=Desktop|Mobile; zagnieżdża `Selektor nabywcy`). Wkomponowany w Public/Buy
(S1–S7 desktop+mobile; układ desktop: lewa=Twoja flota+Twoje konto, prawa=Dane i płatność; kolumny
wyrównane FILL), Owner/Buy (5+5; lewa kolumna ma booster „Co zyskujesz" — 4 korzyści+gwarancja+★),
Owner/Settings (desktop sekcja `sec-invoice` + mobilny sheet; mobilna lista: wiersz „Dane do faktury:
Firma"). File key `aF4IGcuZGCT2rgdl1o9E7g`. Zob. [[reference-figma-file]], [[project_settings_billing_vat]],
[[project_invoices_fakturownia_ksef]], [[project_checkout_pay_first_staging]].
