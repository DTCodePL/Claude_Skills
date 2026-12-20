---
name: project_turnstile_pending_config
description: Cloudflare Turnstile is wired into login+register but needs real Cloudflare keys + enabling before it protects production
metadata: 
  node_type: memory
  type: project
  originSessionId: 7cc0c790-de34-464f-9e38-324683089bb5
---

Cloudflare Turnstile (anty-bot) jest w pełni zaimplementowany na logowaniu i rejestracji, ale **nieaktywny na produkcji** dopóki użytkownik (administracyjny laik) nie wykona kroków w panelu Cloudflare i nie wklei kluczy.

Stan na 2026-06-06 (zaimplementowane):
- FE: komponent `tp-turnstile` (`src/app/auth/components/turnstile/`), `TurnstileService` (ładowanie skryptu, SSR-safe), typy w `src/app/auth/models/`, wpięte w login/register (token w DTO, blokada submitu, reset po błędzie). Site key w `environment.ts`/`environment.prod.ts` pod `turnstile: { siteKey, enabled }`.
- BE: `TurnstileVerificationService` (siteverify, wzorzec jak GoogleAuthProvider), `TurnstileOptions`, rejestracja w `StartupSettings/TurnstileConfiguration.cs` → `ConfigureTurnstile` w Startup.cs. Pole `TurnstileToken` w `LoginRequest`/`RegistrationRequest`. Kontroler `Login`/`Register` woła weryfikację → 400 `{ code: "TURNSTILE_FAILED" }`.

Domyślne ustawienia kluczy:
- **Dev** używa publicznych kluczy testowych Cloudflare (zawsze przepuszczają): FE site key `1x00000000000000000000AA` (environment.ts, enabled=true), BE secret `1x0000000000000000000000000000000AA` (appsettings.Development.json, Enabled=true). Działa lokalnie bez konta.
- **Prod** celowo wyłączony, by nie zablokować logowania przed konfiguracją: `environment.prod.ts` siteKey='' + enabled=false; appsettings.json (base) SecretKey='' + Enabled=false. Gdy enabled=false → widget się nie pokazuje, BE pomija weryfikację.

**Co zostało do zrobienia (zadanie użytkownika):** założyć konto na dash.cloudflare.com → Turnstile → Add widget (hostnames: tachoping.bieda.it + localhost, mode: Managed) → wkleić prawdziwy **Site Key** do `environment.prod.ts` i ustawić `enabled: true`, oraz prawdziwy **Secret Key** do `appsettings.json` i `Enabled: true`. FE i BE muszą być włączone razem (BE Enabled=true przy FE enabled=false = login zablokowany, bo brak tokenu).

Zakres NIE obejmuje "zapomniałem hasła" — formularz nie istnieje jeszcze na FE (link w login.html to martwe `href="#"`). Dorobić Turnstile gdy powstanie ten formularz. Plan: `~/.claude/plans/zaplanuj-dodanie-turnstile-od-enumerated-hammock.md`. Por. [[project_social_auth]] (analogiczny pending-config).
