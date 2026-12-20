---
name: project-account-deletion-gdpr
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 41b09915-27ed-42ea-b865-de5531bc6edf
---

GDPR account deletion = **PBI #396** "Ustawienia – Usunięcie konta" (parent #386 Settings, Sprint 1). Plan: `C:\Users\Damian\.claude\plans\trzeba-zaprojektowa-system-usuwania-refactored-summit.md`. **Implemented** (BE + FE + email + restore + Figma mockup) on 2026-06-09; pending only a BE restart (to apply Script00031) + live e2e.

Design decisions: **hard-delete ALL local data** (invoices live on 3rd-party Fakturownia) after a **14-day grace** (`AccountDeletion:GraceDays`), confirm by typing localized word (PL "USUŃ").

**Flow (2-phase):**
- `DELETE /account` (`AccountController`, [Authorize]) → `RequestAccountDeletionCommand`: `SubscriptionRepository.CancelAsync` (stop P24 recurring) → `AccountRepository.MarkForDeletionAsync(userId, restoreToken)` sets `Users.IsDeleted=1` + `DeletionRequestedAt` + `DeletionRestoreToken` → `RevokeAllRefreshTokensForUser` → `ClearAuthCookies`. Sends `SendAccountDeletionEmailCommand` (try/catch, non-blocking).
- Background `AccountDeletionPurgeService` (registered Startup.cs) → `AccountRepository.PurgeAccountAsync` (transactional multi-table DELETE in FK order; `PurgeAccountAsync.Sql`).
- Restore: `POST /account/restore` [AllowAnonymous] `{token}` → `RestoreAccountCommand` → `RestoreAccountAsync` (clears IsDeleted/DeletionRequestedAt/DeletionRestoreToken). Email "Przywróć konto" links to `{BaseFeUrl}/public/restore-account?token=`.

**Schema:** Script00031 adds `Users.DeletionRequestedAt` + `Users.DeletionRestoreToken` (DbDiagram updated; also added missing ExternalLogins table to diagram).

**Login/register for deleted accounts (no code change needed — already works):** `FindUserByEmail.Sql` filters `IsDeleted=0` → login = InvalidCredentials; `IsEmailTakenAsync.Sql` checks `IsActive=1` (unchanged on soft-delete) → register = email taken. Both free up after purge.

**FE:** desktop danger-zone card in [[project-settings-page-layout]] account-settings → `DeleteAccountModal` (NgbModal); mobile `DeleteAccountBottomSheet`; shared `DeleteAccountFields` (warning list + typed-confirm input, button disabled until value===CONFIRM_WORD). After delete → toast + redirect to `/public` (home). `AuthService.deleteAccount`/`restoreAccount`. Public `/public/restore-account` page. Proxy: `/account/**` + bare `/account`. i18n `OWNER.SETTINGS.DELETE_ACCOUNT.*` + `PUBLIC.RESTORE_ACCOUNT.*` (4 locales).

**Email:** `EmailTemplates/AccountDeletion/AccountDeletion.html` ([{RestoreUrl}]/[{RestoreButton}] CTA, cid:logo-dark-small), 4-lang content in `SendAccountDeletionEmailCommandHandler`. Figma mockup on **Emails** page (node 1227:158).

**Legal (needs lawyer review):** Regulamin §7 "Usunięcie konta" added (no-refund for unused period + 14-day technical erasure window). 14-day delay is RODO-compliant (art.17+12(3) ≤1 month, restricted processing during grace).
