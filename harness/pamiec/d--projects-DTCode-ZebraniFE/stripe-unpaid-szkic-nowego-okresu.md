---
name: stripe-unpaid-szkic-nowego-okresu
description: Stripe at unpaid — renewal creates a draft; paying the old invoice does not reactivate; cancel leaves open + draft; mark-uncollectible reactivates
metadata:
  node_type: memory
  type: reference
  originSessionId: c0dc536e-9241-4687-843d-3e6f9a9f5e86
  modified: 2026-10-14T15:54:25.491Z
---

Measured with test clocks in the Zebrani sandbox (PBI #2694, probe `_narzedzia\stripe-e2e-zebrani` `s2694`, 2026-10-14):

- **Renewal while the subscription is `unpaid`**: the new-period invoice is a `draft`, is never finalized automatically, and becomes `latest_invoice`.
- **Paying the old open invoice**: the subscription stays `unpaid`, because "most recent invoice settled" means the draft.
- **Paying the draft**: `invoices.pay` finalizes it, and the subscription becomes `active` even though the older invoice stays `open`.
- **`cancel(prorate=false, invoice_now=false)`**: the old invoice stays `open` and the draft stays a draft. Voiding or deleting them is on us.
- **`markUncollectible`** (from `past_due` or `unpaid`): the subscription becomes `active` immediately.
- **Error codes**:
  - pay with a detached payment method → 400 `invalid_request_error`, `param=payment_method`, `code` null;
  - pay an already-paid invoice → 400 "Invoice is already paid", `code` null.

Decision in Zebrani (owner, 2026-10-14): "Opłać teraz" settles **two payments in sequence**: the old invoice, then the draft.

**How to apply:** before designing anything around arrears or invoices, check it against these facts. Never assume paying the old invoice restores the subscription. See [[stripe-wlasny-harmonogram-ponowien]], [[zebrani-preprod-stripe-sandbox-wlaczony]].
