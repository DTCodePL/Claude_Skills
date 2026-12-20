---
name: project_change_password_set_first_password_662
description: Bug
metadata: 
  node_type: memory
  type: project
  originSessionId: 565d7d73-c54d-4f7c-8f2b-bac2203cf6eb
---

Bug #662 (release/day-0-patch, FE a7c60a8 + BE 172e2ff): konto social (Google/FB) bez `PasswordHash`
nie mogło ustawić hasła, bo formularz „Zmień hasło" wymagał „obecnego hasła".

**Rozwiązanie:**
- BE `ChangePasswordCommandHandler`: gałąź na realnym `user.PasswordHash` z bazy — puste → ustaw bez
  weryfikacji; ma hasło → weryfikuj jak dotąd. Decyzja TYLKO po stanie w DB (nie po danych z żądania),
  więc leniency nie rozlewa się na konta z hasłem.
- Nowa flaga `AuthUserResponse.HasPassword` (= `!IsNullOrEmpty(PasswordHash)`) w odpowiedzi `/me`.
  Ustawiana przez nową fabrykę `AuthUserResponse.From(user, channels)` użytą we wszystkich **6**
  miejscach budujących DTO (GetAuthResponseQueryHandler + 5× OwnerController) — inaczej po zapisie np.
  danych kontaktowych flaga cicho spadłaby na false. FE: `hasPassword` steruje trybem „Ustaw hasło"
  (ukryte pole „obecne hasło", inne tytuły/przycisk, i18n `SET_*`).

**GOTCHA (kosztowała restart BE w E2E):** rozluźnienie samej FluentValidation NIE wystarczy. DTO
`ChangePasswordRequest.CurrentPassword` było `[Required] required string` → model-binding ASP.NET
odrzucał pusty string ("The CurrentPassword field is required.") ZANIM żądanie trafiło do handlera.
Trzeba było zrobić property `string?` (nullable, bez `[Required]`) + w kontrolerze `?? string.Empty`.
Lekcja: dla pól, które mają przyjmować puste/null, sprawdź OBA poziomy — `[Required]`/non-nullable
ref-type (model-binding) ORAZ FluentValidation.

**Uwaga:** `Users.PasswordChangedAt` jest NULL także dla zwykłych kont z hasłem (ustawiane dopiero
przy pierwszej zmianie) → NIE nadaje się jako sygnał „czy konto ma hasło"; stąd osobna flaga
`hasPassword`. Powiązane: [[project_settings_change_password]], [[project_social_auth]],
[[project_forgot_password_flow]] (reset też tworzy konto hybrydowe). Figma: dodany wariant „Ustaw hasło"
(mobile, obok node 66:1201 „Zmiana hasła"). E2E przez null `PasswordHash` na test.user2 (UserId=2),
sesja JWT żyje po wyzerowaniu hasła.
