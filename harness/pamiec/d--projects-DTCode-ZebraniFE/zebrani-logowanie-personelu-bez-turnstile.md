---
name: zebrani-logowanie-personelu-bez-turnstile
description: Logowanie personelu PIN-em jest wyłączone z Turnstile i ma własną politykę prób (od 2026-10-25 DEC-POLITYKA-PROB-PINU-PERSONELU, Bug #2826) — nie reużywaj bramki konta
metadata: 
  node_type: memory
  type: project
  originSessionId: c5cd11da-5de7-4d2d-92ba-fc86073bc9d6
  modified: 2026-09-16T13:26:34.875Z
---

Logowanie personelu (`POST /api/staff/auth/login`, PBI #1821) **nie jest objęte Turnstile** —
`WP-OCHRONA-FORMULARZY-PUBLICZNYCH` (zatwierdzony), linia 50: urządzenie stoi przy kasie w sieci
współdzielonej przez lokal, odmowa mechanizmu unieruchomiłaby stanowisko; chroni je wyłącznie
limit prób z `WP-FORMAT-PINU-PERSONELU` i `DEC-POLITYKA-PROB-PINU-PERSONELU` (od 2026-10-25,
Bug #2826 — dawna blokada 1/5/15 min dawała ~31 prób/h, wszystkie PIN-y w ~13 dni). Zdarzenia bezpieczeństwa personelu
`301 STAFF_LOGIN_FAILED` / `302 STAFF_LOGIN_LOCKED_OUT` istnieją w seedzie od dawna
(`Script900002`), obok kontowych 101/102.

**Why:** mój brief BE-0 kazał „reużyć `ILoginAttemptGate` bez zmian” i „lustrzanie odwzorować
progresywny Turnstile z `login.ts`” — obie premisy fałszywe. Skutki, gdyby przeszły: po jednej
pomyłce PIN-u bramka żądałaby tokenu, którego ekran nie ma (kasa zablokowana do wygaśnięcia
licznika); udane logowanie PIN-em zerowałoby blokadę hasła konta o tym samym numerze; każda
porażka PIN-u lądowała jako zdarzenie konta 101. Wykryła to recenzja Sol, nie testy — testy
sprawdzały to, co brief kazał.

**How to apply:** personel ma własną bramkę `StaffLoginAttemptGate` (zdarzenia 301/302, zero Turnstile),
ekran `StaffLogin` bez `zeb-turnstile`. Zakresy w `LoginThrottles` od #2826: `StaffPhone` (numer
`+48…`; `StaffPinThrottlePolicy` 5/8/11/14/17/20 → 1 min…24 h, okno 7 dni), `StaffTrustedDevice`
(`numer|znacznik`, 1/5/15 min), `StaffDevice` (znacznik, 1/5/15 min), `StaffPinDraw`
(`<AccountId>|numer`, 20 losowań PIN-u przez właściciela / 24 h). Zaufanie liczy się per rekord
(sesja personelu na znaczniku), czysta decyzja w `StaffLoginAttemptRules`. Konto ma nadal
`LoginThrottlePolicy` 1/5/15 — nie mieszaj polityk.
Przed każdym „reużyj X bez zmian” w briefie sprawdź, czy X nie niesie polityki, którą inny
zatwierdzony dokument wyłącza dla tego przypadku — grep po nazwie ekranu w `wymagania-przekrojowe/`.
Pokrewne: [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]], [[zebrani-adres-powrotu-po-zalogowaniu]].
