---
name: panel-weryfikacja-atrapa
description: Jak obejrzeć wdrożony panel dtcode.pl/panel bez logowania (Turnstile) — atrapa API w Playwright + ciasteczko dt.xsrf; pułapka p-menu w p-drawer
metadata:
  node_type: memory
  type: reference
  originSessionId: 87789856-ade2-47b3-8998-3087d7854a83
  modified: 2026-10-29T15:52:08.435Z
---

Panel `/panel/**` na PreProd można sprawdzić wizualnie bez konta: Turnstile na /login blokuje automat, ale `AuthSession.restore()` próbuje `POST auth/refresh` tylko, gdy istnieje ciasteczko `dt.xsrf`. W Playwright: `context.addCookies([{name:'dt.xsrf',value:'mock',domain:'dtcode.pl',path:'/',secure:true}])` + `context.route('**/api/**', …)` z atrapą (`auth/refresh` → `{accessToken, expiresAtUtc}`, `account`, listy CRM, `account/api-keys`, `crm/companies/trash`). Wzorzec atrapy: scratchpad sesji 2026-10-29 (`crm-mock.js`) — przepisz, jeśli zniknął. Ogląda się prawdziwy wdrożony build, tylko z danymi z atrapy.

Pułapka znaleziona tak 2026-10-29: `p-menu [popup]` wewnątrz `p-drawer` bez `appendTo="body"` ląduje poza ekranem (szuflada ma transform, pozycja liczona podwójnie) — testy jednostkowe i bramka tego nie złapały. Każde menu/overlay w szufladzie: `appendTo="body"`. Powiązane: [[verify-landing-visually]], [[panel-logowania-stan]].
