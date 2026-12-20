---
name: project-subscription-one-time-pivot
description: Decyzja 2026-06-24 — subskrypcja cykliczna → płatność jednorazowa + ręczne przedłużanie (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: a3016b84-44ab-4c1c-a214-2936b8021e8b
---

**Pivot subskrypcji: cykliczna → jednorazowa + ręczne przedłużanie.** Decyzja właściciela (Damian) 2026-06-24.

**Skąd:** Przelewy24 (ticket #2026060901005954) wymaga osobnej umowy z abonamentem 120 zł/mc za płatności
cykliczne (karta/BLIK PAYID z zapamiętanym instrumentem). Na starcie (brak ruchu, karty czekają na Worldline —
[[project_card_payments_worldline_onboarding]]) rezygnujemy z tego kosztu. Rekurencję dointegrujemy przy ruchu.

**Co zmieniamy:**
- Sprzedaż + odnawianie = płatność jednorazowa przez **hostowaną stronę P24** (karta/BLIK/przelew — metody wybiera
  user na stronie P24; znika nasz selektor metody, pole kodu BLIK, `chargeByCode`/PAYID/PSU, zgoda cykliczna).
- Przypomnienia o przedłużeniu: e-mail **7 dni / 1 dzień / w dniu / +3 dni** względem końca okresu, na istniejącym
  outbox/planner (×4 jęz.). Dzwonek stale. **SMS off.** Mail ma link „Zaloguj się i przedłuż" (returnUrl, bez tokena).
- **Czyste usunięcie** kodu rekurencyjnego BE+FE w jednym commicie + tag `recurring-billing-v1` (git = backup,
  powrót = revert). **BEZ feature-flagi** — odrzucono, bo spójna flaga wymagałaby bramkowania FE = martwy kod na froncie.
- Usuwane: pętla auto-obciążeń `RecurringBillingJob`, `TryCaptureInstrumentAsync`, metody P24 charge/info, 3DS przy
  odnowieniu (`RequiresAction`/`Payment.ActionUrl`), e-maile `SendRenewalFailedEmailAsync`/`SendCardActionRequiredEmailAsync`,
  tabela `PaymentInstruments`. UI: karta zapisana, baner 3DS, toggle metody/BLIK/zgoda.
- Zostaje (współdzielone): ścieżka jednorazowa P24 (register/verify/webhook/`ApplySuccessfulPaymentAsync`),
  `EnforceLapsedAsync`, statusy, karencja. **PastDue repurposed** = „okno przedłużenia" (okres minął, ochrona jeszcze
  działa, nagabujemy do przedłużenia), NIE „nieudane pobranie".
- `SubscriptionController.Pay` uogólniony na „przedłuż": dopuszcza Active (doklej okres od końca) + Expired/Pending
  (od dziś), pełna lista metod P24 (zdjęty `CardChannel`). FE woła to jako `renew()`.

**Rename (decyzja: pełny, z DB):** `Subscriptions.NextBillingAt` → **`ValidUntil`** (sp_rename); **usunięte**
`Subscriptions.RecurringEnabled` (redundantne z `CancelledAt` — cancel ustawia CancelledAt, resume czyści; przypomnienia
= `Active AND CancelledAt IS NULL`); `RecurringBillingJob`→`SubscriptionLifecycleJob`, `RecurringOptions`→
`SubscriptionLifecycleOptions`, `HeartbeatKeys.RecurringBilling`→`SubscriptionLifecycle`; audit `Sub03CancelRecurring`/
`Sub04ResumeRecurring`→`Sub03Cancel`/`Sub04Resume` (numer/wartość bez zmian). FE DTO `nextBillingAt`→`validUntil`.

**ADO:** PBI **#908** (Epic #67 „Moduły" → Feature #267 „Zakup i subskrypcja"), taski FE #909 / BE #910 / DB #911 /
Figma #912 / Manual #913 / E2e #914. **Plan:** `C:\Users\Damian\.claude\plans\dosta-em-taka-oodpowiedz-z-cached-clover.md`.
Powiązane: [[project_recurring_billing_hangfire]], [[project_pbi699_card_3ds_renewal]], [[project_bug713_blik_capture_race]].
