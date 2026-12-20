---
name: project_forgot_password_flow
description: Password reset request flow (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 2bc548dc-5325-4c64-9928-c358bea68aaa
---

PBI #58 „Przypomnienie hasła" — zaimplementowane TYLKO wywołanie (request): strona FE + token w DB + wysyłka maila. Sam reset z linku to OSOBNY task.

**FE:** `public/forgot-password` → `tp-forgot-password` (auth/components/forgot-password); 4 stany z Figmy (Fill / Fill error / Sent cooldown 45s / Sent resend z eskalacją po 3 próbach). i18n `AUTH.FORGOT_PASSWORD.*` w 4 językach. `AuthService.forgotPassword()` → `POST auth/forgotPassword`, odpowiedź ignorowana (zawsze ekran „Sprawdź skrzynkę").

**BE:** endpointy `forgotPassword`/`resetPassword` JUŻ istniały; kolumny `Users.ResetPasswordToken`/`ResetPasswordExpiresAt` są od Script00001 (BEZ migracji). Dołożyłem: realną wysyłkę maila (`SendPasswordResetEmailAsync` + szablon `EmailTemplates/PasswordReset/PasswordReset.html` zgodny z Figmą node 310-374/310-406, logo jako PNG cid:logo-dark-small, blok fallback z surowym URL, 4 języki), TTL 30 min (było 1h), URL z `BaseFeUrl` = `/public/auth/resetPassword/{token}`. **Usunąłem wyciek `previewResetPath`** w odpowiedzi (zwracał działający token = obejście maila). Odpowiedź zawsze identyczna (anty-enumeracja), mail tylko gdy konto istnieje.

**DECYZJA (wariant A): konto social-only (`PasswordHash == null`) MOŻE zresetować hasło.** Wysyłamy normalny link; po resecie konto staje się hybrydowe (social + hasło). Standard branżowy (Google/GitHub), recovery przy utracie dostępu do social. **Why:** email zweryfikowany = wystarczający dowód własności; brak lockoutu. **How to apply:** w tasku resetu handler ma tylko USTAWIĆ `PasswordHash` — NIE wymagać ani nie czyścić `ExternalLogins`; zero rozgałęzień po typie konta.

**PBI #66 (reset z linku) — ZROBIONE:** strona FE `public/auth/resetPassword/:token` (RenderMode.Client, NIE prerender — token dynamiczny; trasa serwerowa w app.routes.server.ts), stany loading/form/success/invalid; ekran wygasłego tokenu doprojektowany (brakowało w Figmie). Verify `GET auth/resetPassword/{token}` zwraca teraz `email` (pokazywany na ekranie). `ResetPasswordCommandValidator` (min 8 + 1 cyfra). Mail „Hasło zostało zmienione" (`PasswordChanged.html` + `SendPasswordChangedEmailAsync`, 4 jęz., Figma 310-236/310-186): Data + Urządzenie z User-Agent (`DescribeUserAgent`), alert „To nie Ty?"; LOKALIZACJA pominięta (brak GeoIP).

**Bezpieczeństwo resetu:** token JEDNORAZOWY — `UpdateUserPassword.Sql` JUŻ zeruje `ResetPasswordToken`/`ResetPasswordExpiresAt` (NIE dodawać osobnego czyszczenia); wszystkie refresh-tokeny unieważniane po resecie. **Why:** odporność na ponowne użycie linku + przejęte sesje. **How to apply:** polityka resetu UJEDNOLICONA z rejestracją (min8 + duża + mała + cyfra + znak specjalny) — FE używa `passwordRequirementsValidator()` (ten sam co rejestracja; osobny `resetPasswordPolicyValidator` USUNIĘTY), BE `ResetPasswordCommandValidator` = 5 reguł jak `ChangePasswordCommandValidator`. Zmieniając politykę, ruszać oba miejsca razem.

**Rate-limit per e-mail ZROBIONY:** `ForgotPasswordCommandHandler` używa `IMemoryCache` (klucz `pwdreset:rl:{email}`), max 5 żądań / 30 min; po przekroczeniu pomija wysyłkę, ale odpowiedź pozostaje identyczna (anty-enumeracja). NIE zrobione (hardening na osobny task): rate-limit per IP + normalizacja czasu odpowiedzi + hashowanie tokenu at-rest.

UWAGA config: linki w mailach (reset + restore konta) budują się z `BaseFeUrl`. Produkcyjne URL-e NIE są w appsettings.json (tam zostają dev-owe localhost) — są wstrzykiwane jako `-e` env w `TachoPingBE/.github/workflows/deploy-mikrus.yml` (ASPNETCORE_ENVIRONMENT=Production). `BaseFeUrl=https://tachoping.pl` było tam pominięte → maile szły z localhost; dodane. Dodając nowy URL prod, dopisz `-e` w deployu (jak ExternalAuth__FeReturnUrl, Przelewy24__ReturnUrlBase).

UWAGA workflow: zespół merguje PR-y #58/#66 do `main`, a poprawki polityki/rate-limit/deploy poszły BEZPOŚREDNIO na `main` (bez PR) na życzenie. Powiązane: [[feedback_db_migrations]].
