---
name: project_checkout_pay_first_staging
description: Checkout now creates the account ONLY after P24 payment is confirmed (PendingCheckouts staging + claim token) — closes the no-OTP/no-payment account-creation hole
metadata: 
  node_type: memory
  type: project
  originSessionId: 2662e518-478d-4df1-ae0c-183a823cbe4f
---

Fixed 2026-06-07 (security hole reported by user): previously `POST /auth/checkout` created an `IsActive=true` account (no OTP) + Pending subscription and logged in BEFORE payment — so an abandoned/failed payment left a usable account, an OTP bypass. Worse, with `p24.Enabled=false` it minted free active accounts.

**New model — account created ONLY after payment is confirmed:**
- `POST /auth/checkout` now writes a single `PendingCheckouts` row (new table, `Script00025`) holding all checkout data + `ClaimTokenHash` (SHA-256) + P24 `SessionId` + public `CheckoutRef` (Guid) + `ExpiresAt` (60 min). It registers the P24 transaction (return URL `…/public/payment/return?ref={checkoutRef}`) and returns `{ redirectUrl, checkoutRef, claimToken }`. **No User/Subscription/session created.** If `!p24.Enabled` → `503 PAYMENTS_UNAVAILABLE`, nothing created.
- On payment, the **P24 webhook** (`PaymentsController.P24Webhook`) looks up `PendingCheckouts` by `SessionId` FIRST (before the renewal Payment path) → verify → `CheckoutCompletionService.CompleteFromPendingAsync`: in ONE tx creates `User(IsActive=true)` + BillingData + `Subscription(Pending→Active via reused ApplySuccessfulPaymentAsync)` + `Payment(Completed)`, captures recurring card token, marks pending `Completed` with `CreatedUserId`. Idempotent (Status guard + `IsEmailTakenAsync` guard).
- **Login after payment (no session pre-payment):** FE stores `{ref,claimToken}` in `sessionStorage` (key `tp_checkout_claim`, shared const in `buy/checkout-claim.ts`) before redirecting; `/public/payment/return?ref=` polls `GET /payments/checkout/{ref}/status`, and on `Completed` calls `POST /auth/checkout/claim {ref,claimToken}` (hash compared FixedTimeEquals, one-shot via `ClaimedAt`) → starts session → navigate `/owner`. If token missing/claim fails: shows success, CTA `/owner` routes through guard to login.
- Reliability: `PendingPaymentReconciliationService` also sweeps `PendingCheckouts` (`TryConfirmPendingAsync`) for missed webhooks; `PendingCheckoutCleanupService` deletes expired unpaid rows.

Key files: BE `Payments/CheckoutCompletionService.cs`, `Controllers/AuthorizationController.cs` (Checkout + ClaimCheckout), `Controllers/PaymentsController.cs`, `Repositories/PendingCheckoutRepository.cs`, `Repositories/CheckoutRepository.cs` (now also inserts Payment in the tx). FE `public/components/buy/services/buy.service.ts`, `buy-form/buy-form.ts`, `payment-return/payment-return.ts`. Supersedes the old "checkout auto-activates" notes in [[project_nip_lookup_whitelist]] and [[przelewy24-integration]].
