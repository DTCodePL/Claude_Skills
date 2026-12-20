---
name: reference-fakturownia-correction-format
description: "Fakturownia API format for correction invoices (faktura korygująca) — non-obvious, cost iteration"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7616459a-db63-48a2-91bb-f010b80f32aa
---

Faktura korygująca w Fakturowni (`POST /invoices.json`, `kind: "correction"`) — format pozycji jest NIEOCZYWISTY:

- Pozycja MUSI mieć `correction_before_attributes` i `correction_after_attributes` (z sufiksem `_attributes`! sam `correction_before`/`correction_after` → HTTP 422 „Nieprawidłowe pozycje na fakturze korygującej"). Ujemny `total_price_gross` bez before/after → 422; before/after bez `_attributes` → 500.
- Każdy z before/after: `name`, `tax`, `quantity`, `total_price_gross`, `kind` = `"correction_before"` / `"correction_after"`.
- Pozycja nadrzędna: `name`, `tax`, `kind: "correction"`, oraz RÓŻNICA (po − przed): `quantity` (np. -1) i `total_price_gross` (np. "-553.50"). Pełny zwrot = przed (oryginał), po = 0.
- Wymagane `from_invoice_id` (ExternalInvoiceId oryginału) + `correction_reason`. NIE wysyłać `status`/`paid` (saldo liczy Fakturownia z różnicy).
- `buyer_company` wysyłać ZAWSZE (false dla osoby) — bez niego korekta żąda `buyer_tax_no`. KSeF: `gov_save_and_send: true` działa (GovStatus `demo_processing` na koncie demo).

Implementacja: [[project_invoices_fakturownia_ksef]] — `FakturowniaClient.CreateInvoiceAsync` (gałąź `kind=="correction"`); test E2E zrobiony lokalnie (Stripe CLI refund → outbox → 201). Konto dev: `dtcode1.fakturownia.pl`, KsefMode demo.
