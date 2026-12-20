---
name: project_settings_change_password
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 02ad8248-f403-4e61-99ab-cc5605639127
---

PBI #391 (Ustawienia – Zmiana hasła), implemented desktop + mobile in [[project_settings_page_layout]].

**FE** (`owner/components/settings/`):
- Shared `security/password-form-group.ts` (buildPasswordForm + passwordsMatchValidator, MIN_PASSWORD_LENGTH=8) + `security/password-fields.ts` (`tp-password-fields`, 3 inputs w/ inline validation, `serverCurrentError` input for wrong-current-password).
- Desktop: `security-settings/` card (`sec-security`, replaces placeholder) → clickable "Zmień hasło" row showing last-change date (Intl, locale=translate.currentLang) or "never"; opens `security/change-password-modal/` via NgbModal (windowClass `change-password-modal-wrap` in styles.scss).
- Mobile: `mobile/password-sheet/` (`tp-password-sheet`) wired into settings-mobile-page (passwordSheetOpen signal, replaces coming-soon for CHANGE_PASSWORD row).
- `AuthService.changePassword()` = POST `auth/change-password` (NoContent) then `switchMap(()=>me())` to refresh currentUser → last-change date updates. AuthUserResponse gained `passwordChangedAt`.
- Wrong current password: FE reads `err.status===400 && err.error.code==='INVALID_CURRENT_PASSWORD'` → inline error (see [[project_cqrs_crosscutting]]).

**BE**: endpoint on `AuthorizationController` ([AllowAnonymous] class) using `sessionService.GetUserIdFromToken` + reject 0 — same pattern as AcceptTerms. `ChangePasswordCommand` handler verifies current via IPasswordHasher.VerifyPassword (empty hash → also InvalidCurrentPasswordException, code INVALID_CURRENT_PASSWORD), then reuses existing `UpdateUserPassword` repo method. Does NOT revoke refresh tokens (keeps session). Validator: current NotEmpty, new MinimumLength(8) — matches FE/AC (no complexity rules unlike Register).

**Redesign (2026-06-09)**: modal/sheet teraz mają TYLKO obecne hasło + nowe hasło (usunięto pole powtórzenia + `passwordsMatchValidator`). Oba pola z przyciskiem „Pokaż/Ukryj" (signals `showCurrent`/`showNew`). Pod nowym hasłem wskaźnik siły (weak/medium/strong) + lista reguł spełnione/brakujące — reużyte z rejestracji: `passwordRequirementsValidator()` z `src/app/auth/validators` (min8+upper+lower+digit+special), markup `.tp-strength`/`.tp-password-req` + style skopiowane do `password-fields.scss` (`@use 'variables' as vars`). `PasswordFields` liczy checks/strength z `newPassword.valueChanges` przez `toObservable(form)`+`switchMap`. BE `ChangePasswordCommandValidator` dostał te same reguły `.Matches(...)` co Register (było tylko MinimumLength(8)). i18n SECURITY: dodane SHOW/HIDE_PASSWORD(_BTN), STRENGTH_*, PASSWORD_REQ_* ; usunięte REPEAT_LABEL/PLACEHOLDER, ERROR_NEW_MIN/REQUIRED, ERROR_REPEAT_REQUIRED, ERROR_MISMATCH (4 locale).

**Bug fix (2026-06-09)**: desktop `ChangePasswordModal` showed NO success/error message — its `<form (ngSubmit)="save()">` had no form directive (the `[formGroup]` lives in the child `tp-password-fields`, not on the `<form>`), and the component imported only `[TranslateModule, PasswordFields]`. With no `NgForm`/`FormGroupDirective` on the `<form>`, `(ngSubmit)` never fired and the `type="submit"` button did a NATIVE submit → full page reload → `save()` never ran, no POST, no toast/inline error. Fix: import `FormsModule` in the modal so `NgForm` binds the `<form>` and prevents native submit. Mobile `PasswordBottomSheet` was unaffected (uses `type="button"` + `(click)="save()"`). General gotcha for shared field components whose formGroup is internal: the parent `<form>` still needs FormsModule (or `[formGroup]` on the form element).

**DB**: Script00029 adds `Users.PasswordChangedAt datetime2 NULL`. `UpdateUserPassword.Sql` now also stamps `PasswordChangedAt = SYSUTCDATETIME()` (so reset-password also stamps it). `FindUserById.Sql` selects the new column; `PasswordChangedAt` added to AuthUserResponse mapping in GetAuthResponseQueryHandler **and** all 3 OwnerController inline mappings (else editing contact/marketing would null it on FE currentUser). DbUp ([[project_tacho_ping]] BE) runs the script on startup before serving → safe ordering.
