---
name: project_oauth_deleted_account_handling
description: Bug
metadata: 
  node_type: memory
  type: project
  originSessionId: 20eff187-2219-4e38-b1ec-5b3339ba7502
---

Bug #610 (Done): logowanie przez Google na e-mail konta soft-deleted (karencja) dawało surowy 500 — lookupy `FindUserByEmail`/`FindUserByExternalLogin` filtrują `IsDeleted=0` → null → `CreateUserAsync` → INSERT z duplikatem e-maila (i unikat `ExternalLogins(Provider,ProviderUserId)`) → niezłapany SqlException.

Fix: w `ExternalAuthController.ResolveUserAsync` przed `CreateUserAsync` jest `IsAccountSoftDeletedAsync(email, provider, providerUserId)` (nowy SELECT, wykrywa po e-mailu LUB tożsamości dostawcy) → `AccountPendingDeletionException` (dziedziczy po `ExternalAuthException`, więc fallback = bezpieczny redirect) → redirect `account_pending_deletion`; FE `social-callback.ts` → toastr.warning `AUTH.SOCIAL.ERROR_ACCOUNT_PENDING_DELETION` (i18n ×4). Usunięto martwe czeki `if (linked.IsDeleted)`/`if (existing.IsDeleted)`.

**Decyzja bezpieczeństwa (reużywalna dla auth):** logowanie **hasłem** dla usuniętego konta zostaje GENERYCZNE ("błędne dane") — chroni przed enumeracją (każdy może wpisać dowolny e-mail). Logowanie **OAuth MOŻE być konkretne** ("konto w trakcie usuwania, przywróć z linku") — bo dostawca już potwierdził własność e-maila, więc to nie wektor enumeracji; restore i tak wymaga tokenu z maila. Nie auto-logujemy/przywracamy, nie zdradzamy tokenu/daty, nie hardkodujemy dni karencji (konfig `AccountDeletion:GraceDays`, prod 14 / dev 7).

**Why:** użytkownik prosił o czytelny komunikat bez ułatwiania pracy hackerom; różnica „hasło vs OAuth" nie wynika z kodu na pierwszy rzut oka.
**How to apply:** przy zmianach w logowaniu społecznościowym/odzyskiwaniu konta trzymaj tę asymetrię. Lokalnie nie da się odtworzyć pełnego 500 — Google OAuth nie skonfigurowane w dev ([[project_social_auth]]).

Powiązane: [[project_account_deletion_gdpr]], [[project_social_auth]], [[project_cqrs_crosscutting]]
