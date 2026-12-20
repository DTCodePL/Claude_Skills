---
name: zebrani-konta-demo-w-skryptach-seed
description: "Logowania testowe Zebrani.pl mieszkają w skryptach seed ZebraniBE (zakres 950000+), nie w dokumentacji ani w.env"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 09dffb35-6db4-4fb3-9c40-4dd9fbe9d79f
  modified: 2026-11-03T21:21:05.329Z
---

Kont testowych Zebrani.pl **nie ma** w dokumentacji produktowej, w `.env.local` ani w pamięci —
mieszkają w skryptach seed backendu: `ZebraniBE/ZebraniBE/Scripts/Script9500*`. Zakres `950000+`
to dane demo; wykonuje się, gdy `env.IsDevelopment()` **albo** gdy ustawiona jest flaga
`DemoData__Enabled` (ustawia ją wyłącznie `deploy-preprod.yml`).

- `Script950000 - seed-demo-accounts.sql` — cztery konta: `klient.demo@`, `wlasciciel.demo@`,
  `administrator.demo@`, `pelne-role.demo@` (wszystkie `@zebrani.pl`).
- `Script950001 - seed-demo-onboarding-owners.sql` — `onboarding3.demo@` (3 miejsca, profil
  „Kawiarnia Maja sp. z o.o.") i `onboarding1.demo@` (1 miejsce). To **jedyne** konta z dodatnim
  `seatsToConfigure`, czyli jedyne, na których widać nakładkę kreatora onboardingu.

Hasła jawne celowo nie są zapisane w `Script950000` („tylko w komentarzu PR/PBI"), ale
`Script950001` je zdradza dla swojej rodziny skrótów: **`Zebrani-Admin3!`**. Zmierzone 2026-09-10:
działa dla `administrator.demo@` i `onboarding3.demo@`, **nie działa** dla `pelne-role.demo@`.

**Zmierzone 2026-11-03 na PRE (`POST /api/auth/login`):** `programy.demo@` + `Zebrani-Admin3!` → 200 — właściciel
z ukończonym onboardingiem i programami obu modeli (Pulpit bez kreatora; dobre konto do `browser-check` Pulpitu);
`wlasciciel.demo@` → 401 z `Zebrani-Admin3!`, **200 z `Zebrani-Wlasciciel2!`**; `onboarding-kopia1.demo@` → 200
z `Zebrani-Admin3!`; `onboarding-kopia2.demo@` loguje się, ale otwiera kreator onboardingu
nad Pulpitem (zrzut „ok” bez widoku). Nie pisz w briefach „hasło wszystkich kont demo”.

**Pre-prod bywa w tyle za skryptami.** Tego samego dnia `administrator.demo@` logował się na
`jan211.mikrus.xyz:40193`, a `onboarding3.demo@` dostawał 401 `INVALID_CREDENTIALS` — backend
nie był tam wdrażany od dodania `Script950001`. Sprawdzaj to `curl`-em na
`POST /api/auth/login` z ciałem `{"identifier","password"}`, zanim uznasz, że hasło jest złe;
Turnstile tej ścieżki nie blokuje.

**Jak dojść do nakładki kreatora lokalnie:** SQL Server Express na tej maszynie działa, więc
`dotnet run --launch-profile http` w `ZebraniBE/ZebraniBE` podnosi backend na `:5193` z gotową
bazą, a FE `npx ng serve --port 4300` bez `API_TARGET` celuje w niego przez `proxy.conf.js`
(`ReturnUrlBase` w `appsettings.Development.json` potwierdza, że 4300 to umówiony port FE).

Kreator rejestruje `beforeunload`, więc kliknięcia Playwrighta padają na „does not handle the
modal state" — patrz [[zebrani-kreator-blokuje-nawigacje-playwrighta]].

## Uzupełnienie 2026-09-16 — konto do testów wieloprogramowych i pułapki lokalne

- **`onboarding-kopia2.demo@zebrani.pl` / `Zebrani-Admin3!`** — AccountId 18, **3 programy**
  (Cukiernia Lukrowa 14, Bistro Pod Zebrą 15, Stara Piekarnia 16); jedyne konto demo z wieloma
  programami, więc jedyne do testów multiselectu/„poza bieżącym filtrem". Ma otwarte miejsca
  onboardingu, więc **kreator otwiera się przy każdym wejściu do `panel/*`** i rejestruje
  `beforeunload` — Playwright: `page.once('dialog', d => d.accept())` przed `goto`, potem zamknąć
  kreator X-em (`zeb-owner-onboarding button:has(.pi-times)`).
- `wlasciciel.demo@` nadal bez znanego hasła (401); pięć nieudanych prób daje **403 (throttle)** —
  nie zgaduj dalej.
- Logowanie API: `POST /api/auth/login` zwraca `accessToken` (Bearer, ~15 min), cookie niesie tylko
  `refreshToken` — `curl -b cookies` do `/api/*` daje 401, potrzebny nagłówek `Authorization`.
- **Cookies `localhost` są wspólne dla wszystkich portów** — drugi dev server (np. `--port 4310`)
  startuje już zalogowany kontem z pierwszego.

## Uzupełnienie 2026-09-18 — hasło klienta demo i pułapki logowania curl-em

- `klient.demo@zebrani.pl` → **`Zebrani-Klient1!`** (zmierzone 200 na `POST /api/auth/login`).
  Wzorzec haseł demo: `Zebrani-<Rola><nr konta>!` (`Zebrani-Admin3!` = konto 3 administrator).
- `POST /api/auth/login` **wymaga `protectionToken`** — bez niego 403 `PROTECTION_REJECTED`, nawet
  lokalnie. W Development klucz Turnstile to testowy `1x0000…AA`, więc DOWOLNY niepusty token
  przechodzi (np. `"protectionToken":"XXXX.DUMMY.TOKEN.XXXX"`).
- Pięć nieudanych prób = 429 `LOGIN_LOCKED_OUT` z `retryAfterUtc` (1 min wg `LoginThrottlePolicy`; wcześniejsze „~30 s” było obserwacją, poprawione 2026-09-30). Zgadywanie haseł
  curl-em blokuje konto — najpierw pamięć, potem jedna próba.
- Od 2026-09-18 `Script950004` daje kotwicy `klient.demo` 9 kart (8 nowych programów na
  **dedykowanym** koncie `programy.demo@zebrani.pl` / `Zebrani-Admin3!` / `+48509090909`, firma
  „Programy Demo sp. z o.o.", bez subskrypcji + „Program demonstracyjny" z `wlasciciel.demo`, który
  MUSI zostać jedynym programem tego konta — testy QA Sphere 604–612 dla PBI #2121; `wlasciciel.demo`
  → `Zebrani-Wlasciciel2!`): Myjnia Błysk 23/10 nadwyżka, Piekarnia 10/10,
  Kawiarnia Dobra Kawa 7/10 (przepustka Apple), Kwiaciarnia 14/20 (korekta +2, wycofanie),
  Złoty Widelec (Złoto 3/5), Spa Rubinowe (Rubin, szczyt), Pizzeria Wstrzymana, Bar Zamknięty.
- Drugi BE obok działającego `:5193`: `dotnet run --project ZebraniBE/ZebraniBE.csproj -c Release
  --no-build --launch-profile http -- --urls http://localhost:5194`; FE celuje w niego przez
  `API_TARGET=http://localhost:5194` (`proxy.conf.js`).
- Numery demo są zajęte gęsto (`+48501111111`…`+48506666666` przez `950000`–`950001`); `Customers.PhoneNumber`
  ma unikalny indeks, więc nowy seed sprawdza wolny numer, inaczej migracja pada. Bloki „Drugi/Trzeci klient demo"
  w `Script950003` są martwe od `950001` (kolizja `+48505555555`/`+48506666666`) — karty `ZEB1010…`/`ZEB0010…`
  nigdy nie powstają; defekt sprzed 2026-09-18, zgłoszony do założenia jako Bug.

**Uzupełnienie 2026-09-20:** hasło `wlasciciel.demo@zebrani.pl` zresetowane LOKALNIE do `Zebrani-Admin3!` (nowy PHC Argon2id przez `argon2-cffi`, m=19456,t=2,p=1, sól 16 B, skrót 32 B — format zgodny z `PasswordHasher`; zweryfikowane logowaniem). Na pre-prodzie seed 950000 może mieć inne hasło — tam używaj `pelne-role.demo@zebrani.pl` / `Zebrani-Admin3!` (Konto 4: Customer+Owner+Administrator). Numery drugiego/trzeciego klienta demo sprzedawcy od Bug #2144: `+48505555556` / `+48506666667` (bez konta). Liczniki blokad: tabela `dbo.LoginThrottles` (`FailedAttemptCount`, `LockedUntil`).


**Uzupełnienie 2026-10-20 (PBI #2723):** lokalny reset `wlasciciel.demo@` z 2026-09-20 już nie obowiązuje — baza była ponownie seedowana i konto 2 ma znów **`Zebrani-Wlasciciel2!`** (`Zebrani-Admin3!` dało 401). Konta scenariuszy narzędzia `_narzedzia\stripe-e2e-zebrani` (`e2e-2473-*`, `e2e-2694-*@example.test`) kopiują skrót konta 2, więc mają to samo hasło. **Sprawdzaj kandydatów offline, nie logowaniem:** `python -c` z `argon2.PasswordHasher().verify(skrót, kandydat)` na `Accounts.PasswordHash` (zmienna środowiskowa, skrótu nie wypisuj; bez `-I`, bo `argon2-cffi` siedzi w site-packages użytkownika) — zero prób logowania, zero ryzyka blokady.

## Uzupełnienie 2026-11-03 (Bug #2331) — `wlasciciel.demo` na PRE

`wlasciciel.demo@zebrani.pl` loguje się na PRE i lokalnie hasłem **`Zebrani-Wlasciciel2!`**;
`Zebrani-Admin3!` daje na PRE 401 — a przypadki QA Sphere „Kody QR” (folder 58 i podfoldery, zestaw z 2026-09-15)
podają `Zebrani-Admin3!`. Na PRE to konto (i `pelne-role.demo`) **nie ma żadnej partii kodów QR**; lokalna baza ma
4. Sondowanie `curl`-em `POST /api/auth/login`: po pierwszej nieudanej próbie kolejne dostają 403
`PROTECTION_REJECTED` (Turnstile) — nie da się już rozróżnić hasła; nie sonduj dalej (limit prób), sprawdzaj
przeglądarką albo historią logowań z sesji.
