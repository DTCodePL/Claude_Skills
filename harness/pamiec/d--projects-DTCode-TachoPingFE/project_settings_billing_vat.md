---
name: project_settings_billing_vat
description: Owner-settings VAT-invoice (Dane do faktury / PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 6713814c-424c-4f36-b3d3-5956d1de0aff
---

Settings „Faktury VAT" (PBI #389) reuses existing billing infra — NO new DB columns:
- **Storage:** `BillingData` table + `Users.BillingDataId` FK. „Wants invoice" = a BillingData row is linked (no flag). `IBillingDataRepository.UpsertForUserAsync` (create+link / update) + new `ClearForUserAsync` (sets `Users.BillingDataId = NULL`, keeps row for payment history).
- **BE:** `PUT /owner/billing-data` { wantsInvoice, taxId, companyName, street, postalCode, city } → upsert or clear; reads current from the **subscription summary's `billingData`** (`SubscriptionBillingData`).
- **FE (desktop + mobile, both done):** shared `VatInvoiceFields` (`owner/components/settings/invoice/`, takes a `VatInvoiceFormGroup`) renders the toggle + NIP-lookup + company fields; reuses `BuyService.lookupCompany` (`GET company/nip/{nip}`, MF White List, public) + NIP validators `isValidNip`/`nipValidator`/`normalizeNip` from `public/components/buy/validators`. Field labels reuse `PUBLIC.BUY.*` i18n; chrome under `OWNER.SETTINGS.VAT.*`.
  - **Mobile:** `VatInvoiceSheet` (`mobile/vat-invoice-sheet/`) — bottom-sheet opened from the „Faktury VAT" row in **Subskrypcja** (Tak/Nie from `subscription.billingData.taxId`; page re-fetches subscription after save).
  - **Desktop:** `InvoiceSettings` (`invoice-settings/`) mounted at `sec-invoice` (fetches subscription itself, gates field render on `loaded`, inline Save).

Related settings IA (this session): „Dane kontaktowe"→„Kanały komunikacji" (email+phone from ContactData), „Zmień hasło"→„Konto", VAT→„Subskrypcja". See [[project_marketing_consent]] (marketing = Users-level, ContactData = notifications) and [[project_settings_page_layout]].
