---
name: project_landing_blank_hydration_fix
description: "Jam: landing ~2s pusty (sprawia wrażenie zepsutego); fix A hero animacja czyste CSS + fix B leniwa sesja w guardach"
metadata: 
  node_type: memory
  type: project
  originSessionId: 6efe7b48-838e-4475-9fa0-bf04ddd65411
---

Zgłoszenie z Jam (19f5f220-…, Damian, pre.tachoping.pl/public, 19 VI 2026): po wejściu na stronę ~2s nic nie widać → „strona sprawia wrażenie, że nie działa". Sieć była szybka (<1,3s, brak błędów) — winna architektura.

**Przyczyna:** Hero ukrywał prerenderowaną treść `:host:not(.is-ready){opacity:0}` i odsłaniał ją sygnałem `ready` (setTimeout+rAF) DOPIERO po hydratacji. Hydratacja była blokowana przez `provideAppInitializer` (forkJoin z `auth/me` + translate + rules + company) → above-the-fold puste od pierwszego paintu (~0,5s) aż do ~1,5s. Dodatkowo `I18N_VERSION = Date.now()` w app.config.ts cache-busti `pl.json` co wejście (osobny, NIENAPRAWIONY drobiazg — wariant C odrzucony).

**Fix A (hero):** animacja `fadeUp` jako czyste CSS z `animation-fill-mode: both` bezpośrednio na `.hero__title/.hero-sub/.hero-actions/.urgency-block` — startuje przy pierwszym render-blokującym paincie, niezależnie od JS/hydratacji, bez flashu. Usunięty sygnał `ready`, host-binding `is-ready`, setTimeout/rAF w [hero.ts](src/app/public/components/landing-page/components/hero/hero.ts). (Sekcje poniżej zagięcia: penalties/faq/final-cta nadal `is-visible` via IntersectionObserver — OK, są poza ekranem.)

**Fix B (auth):** `auth/me` WYRZUCONE z blokującego forkJoin. Nowe `AuthService.ensureSession()` (browser-only — na SSR zwraca `of(null)`, by prerender nie wołał backendu; w przeglądarce woła `me()` raz, `shareReplay`, cache przez sygnał `sessionChecked`, ustawiany też w `syncUserAndLanguage`). Wszystkie 3 guardy (`authGuard`/`noAuthGuard`/`adminGuard`) zwracają teraz `Observable<boolean|UrlTree>` przez `ensureSession().pipe(map(...))`. KLUCZOWE: guardy czytały `isLoggedIn()` SYNCHRONICZNIE i polegały na tym, że blokujący initializer wypełni `currentUser` przed routingiem — stąd musiały stać się async. `noAuthGuard` jest też na samym landingu (`''`) oraz /login,/register,/buy,/forgot-password,/verify-otp. Interceptor próbuje refresh tokena tylko dla `/owner`, więc `me()` 401 z landingu = czysty null. `social-callback` woła `me()` sam, `subscription.guard` niezależny.

Uwaga: „analytics" z mojej rekomendacji B już NIE był w forkJoin (`/api/config/analytics` ładuje się po bootstrapie przez cookie-consent) — nic do usuwania.

**Fix B² (skutek uboczny B): flash landingu u ZALOGOWANEGO.** Po B prerenderowany landing migał ~0,5s zanim async `noAuthGuard` zdążył odbić na /owner. Rozwiązane SERWEROWO w [server.ts](src/server.ts): `app.get(['/','/public'])` przed handlerem Angulara — jeśli request ma cookie `refreshToken`, `res.redirect(302,'/owner')` ZANIM cokolwiek się odmaluje. Tylko obecność cookie (nie ważność); walidację robi authGuard/interceptor na /owner. Działa bo: cookie `accessToken`/`refreshToken` mają `Path="/"` (BE AuthSessionManager.cs, httpOnly, refresh 7 dni) → docierają na `/`; oraz `/owner`+`/owner/**` to `RenderMode.Client` w app.routes.server.ts (server NIE odpala authGuard → brak omyłkowego SSR-redirectu na login). Kliencki `noAuthGuard` zostaje jako siatka dla nawigacji w SPA (sesja w cache → redirect natychmiastowy, bez flasha). Lista przekierowań rozszerzona (const `REDIRECT_WHEN_LOGGED_IN`) na WSZYSTKIE prerenderowane trasy z noAuthGuard: `/`,`/public`,`/public/login`,`/public/register`,`/public/forgot-password`,`/public/buy`,`/public/verify-otp`. Pominięta świadomie `/public/auth/resetPassword/:token` — RenderMode.Client (brak prerenderowanego flasha). Uwaga utrzymaniowa: nowa trasa z noAuthGuard = dopisać do tej listy.

Weryfikacja: lint+format+`tsc --noEmit` zielone; pełny `ng build`/prerender + sprawdzenie na żywo po stronie usera (build robi sam, [[feedback_user_runs_build]]). NIE zacommitowane (8 plików).
