---
name: project_settings_contact_channels
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 6d1b4ae5-b560-40bc-8da8-f9e7a64f3025
---

PBI #390 (Ustawienia – Dane kontaktowe) implemented & pushed to main (FE `de0c1f5`, BE `5167403`), DevOps → "Ready for tests".

Requirement changed from the PBI text (which said 1 phone + 1 email): **phone 0–1, emails 0–20, rule = at least one channel** (phone OR ≥1 email). Modeled on first-login dialog step 2 ([[project_marketing_consent]] `McStep2`).

- **No DB change.** Reuses `ContactData` table (one row per channel EMAIL/SMS/WHATSAPP; UserId index non-unique → many EMAIL rows allowed). Multiple emails = multiple EMAIL rows. See [[project_settings_billing_vat]] for the sibling #389 pattern.
- **BE:** `PUT /owner/contact-data` (`OwnerController.UpdateContactData` + `OwnerRepository.ReplaceContactDataAsync`, reuses DeleteContactDataForUser+InsertContactData SQL). Phone channel type (SMS/WHATSAPP) now comes from `request.PhoneType` (validated SMS|WHATSAPP, falls back to existing/`SMS` when missing — backward-compat); empty/dupe emails dropped, cap 20; returns refreshed `AuthResponse`.
- **FE (desktop):** shared `contact-form-group.ts` (FormArray emails + phone + `phoneType` control, `PhoneChannelType`='SMS'|'WHATSAPP', `atLeastOneContactChannelValidator` group validator) drives desktop card `ContactSettings` (sec-contact, two sub-cards Telefon+E-mail with view/edit modes). `OwnerService.updateContactData` taps `currentUser` so views refresh. Backend replaces ALL channels per save → each editor must send the full payload (its slice + the rest from `currentUser`).
- **FE (mobile) — REFACTORED (June 2026) to 3 separate row→sheet flows** per new `contact-channel-selector.png` mockups (was 1 combined `ContactBottomSheet`+`ContactFields`, both DELETED). `settings-mobile-page` "Kanały komunikacji" now has 3 rows: **Numer telefonu / Sposób przypomnień / E-mail**, each opening its own bottom-sheet:
  - `phone-sheet/ContactPhoneSheet` — segmented +48 field only; error `PHONE_INCOMPLETE`; hint `PHONE_CHANNEL_NOTE`.
  - `reminder-method-sheet/ReminderMethodSheet` — SMS/WhatsApp option cards (radio) bound to `phoneType`.
  - `email-sheet/ContactEmailSheet` — Główny + Dodatkowe (trash) + Dodaj adres + counter; no-channel banner `ERROR_NO_CHANNEL_SAVE`.
  - All three extend `contact-channel-sheet.base.ts` (`ContactChannelSheetBase`, `@Directive()` abstract: builds full `ContactFormGroup` from `contactPrefillFromUser(currentUser)`, shared `save()` sends full payload, scroll-lock/focus). Shared styles in `mobile/contact-channel-sheet.scss` (`.ccs-*`). New i18n keys under `OWNER.SETTINGS.CONTACT.*` (PHONE_SHEET_*/REMINDER_*/EMAIL_SHEET_*/EMAIL_ADDITIONAL_LABEL/EMAIL_MAX_NOTE/ERROR_NO_CHANNEL_SAVE) + `MOBILE.ROW.REMINDER_METHOD`, all 4 locales. Verified via Playwright at 390px.
- **Phone channel type is user-editable** (was onboarding-only gap). Mirrors `McStep2` SMS/WhatsApp cards.
- **FormArray email gotcha (fixed June 2026, desktop `ContactSettings`):** the primary email must NOT be rendered as a fixed `[formControlName]="0"` OUTSIDE the `@for` of additional addresses — when you remove the primary (X), the index-0 control changes but that reused DOM input keeps the OLD value (stale view; save data was correct, UI lied). Fix = ONE `@for (control of emails.controls; track control)` loop with `[formControlName]="i"`, index 0 styled as „Główny" (badge moved ABOVE the input so it doesn't eat input width). Mobile `ContactEmailSheet` is unaffected (no remove-X on primary) but keeps GŁÓWNY/DODATKOWE labels above.
- **Block adding extra email until primary filled** (both desktop + mobile): `addEmail()` guarded by `primaryHasValue` (primary index-0 non-empty) and the „Dodaj adres" button `[disabled]="!primaryHasValue"` — FE-only guard because backend saves all at once.
- **Desktop „Anuluj" (cancel) in action bar** (June 2026): when the form is dirty (`@if (form.dirty)`) the action bar shows an „Anuluj" secondary button next to „Zapisz zmiany"; `cancel()` re-prefills from `currentUser` and exits edit mode. Fixes the dead-end where clearing the only channel disabled save with no escape. Mobile already had Anuluj in each sheet footer. Figma: added matching „Anuluj" to desktop Stan-2 action bar (`1197:399`).
- **Figma updated (June 2026)** to the new mobile design on page Owner/Settings (`14:4653`): one-page list `1145:385` Kanały-komunikacji card → 3 rows; 3 new sheet frames built (`Numer telefonu`/`Sposób przypomnień`/`Adresy e-mail (mobile)` at y≈2120), old combined `66:1063` renamed `[ZASTĄPIONE]…`. See [[reference_figma_file]] — mobile frames use 42dot Sans (unloadable) so new text built in **Inter**; the sheet inner frames are absolute (layoutMode NONE) — for the email sheet I converted the sheet to VERTICAL auto-layout + bottom-anchored it so it grows with content. Color tokens are LOCAL vars (slate 11:2442/14:673/11:2439/11:2440/14:671; green 11:2434/Dark 11:2435/Success 56:8819; red 11:2437/Dark 11:2438).
