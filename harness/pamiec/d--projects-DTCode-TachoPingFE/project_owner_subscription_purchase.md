---
name: project_owner_subscription_purchase
description: "Owner-panel subscription purchase/upgrade flow (modal \"Rozszerz ochronę floty\") — proration rules, no fleet reduction, how chosen terms flow through P24"
metadata: 
  node_type: memory
  type: project
  originSessionId: 957a0939-d030-4754-a82c-6be800da534a
---

Owner panel can buy/(re)subscribe/increase a subscription via a modal ("Rozszerz ochronę floty"), built 2026-06 reusing the public `/public/buy` flow.

**Business rules (decided by user, not just code):**
- **No in-place fleet reduction or interval change.** To shrink the fleet or switch mc↔rok you must cancel + re-subscribe. Modal enforces: when subscription is active, stepper min = current vehicle count and the mc/rok toggle is locked (`buy-configurator` got new inputs `minVehicles` + `lockInterval`).
- **Increase (same interval):** one-time **prorated difference** charged today (`remainingFraction × Δvehicles × pricePerVehicle`); new VehicleCount applies immediately, `NextBillingAt` unchanged, and the higher recurring amount kicks in automatically at next renewal.
- **(Re)subscribe** when there's no active paid period (none / Expired / PastDue / Cancelled-lapsed): full price today, new period from now, full term choice (vehicles + mc/rok).

**Key mechanism:** `Payments.BillingIntervalId` (nullable, Script00028) carries the **target** interval of a change payment; `Payments.VehicleCount` carries the target count; `IsProrated` distinguishes increase vs (re)subscribe. `PaymentReconciliationService.ApplySuccessfulPaymentAsync(..., PaymentEntity? payment)` branches on `payment.IsProrated`: prorated → `ApplyTermsKeepPeriodAsync`; else → `ApplyTermsAndReactivateAsync` + capture card. Legacy renewals/checkout pass null payment → old path (back-compatible). Prices come from `ISubscriptionPricingService` (single source: 15/150, replaced hardcoded constants in CheckoutCommandHandler + SubscriptionController.Pay).

**Entry points** all route through `SubscriptionPurchaseModalService.open()` / `.openForCurrent()`: settings CTA, dashboard read-only banner, topbar button, and the 4 read-only table actions (via `SubscriptionAccessService.requestRenewal()`). Return from P24 → `/owner/payment/return?paymentId=...` (`OwnerPaymentReturn`) reuses the shared `PaymentResultModal` + polls `GET /payments/{id}/status`.

**Two modals (split 2026-06):** the service decides by `hasActivePeriod` (Active && cancelledAt==null && nextBillingAt>now). Active paid period → **dedicated `SubscriptionUpgradeModal`** (`components/subscription/subscription-upgrade-modal/`, compact 1-col card "Dodaj pojazdy do subskrypcji" per Figma node 814-14171): delta stepper (vehicles *added*, min 1), prorated "do zapłaty teraz" + "po odnowieniu" projection w/ struck old price, single "Zapłać" CTA, charges saved method + reuses on-file billing data (no invoice form / NIP / interval toggle). Else → `SubscriptionPurchaseModal` ("Rozszerz ochronę floty"), now **(re)subscribe-only** — all `isIncrease`/proration/`lockInterval` dead code removed; `buy-configurator` lost its `minVehicles`/`lockInterval`/`hideInterval` inputs (only that modal used them). Both send the SAME `subscription/purchase` request (upgrade: `vehicleCount = current + added`); proration preview uses BUY_PRICING 15/150 to match BE. i18n under `OWNER.SUBSCRIPTION.UPGRADE.*` (4 locales).

Related: [[project_przelewy24_integration]] (recurring still mock-mode), [[project_checkout_pay_first_staging]], [[feedback_one_file_one_type]].
