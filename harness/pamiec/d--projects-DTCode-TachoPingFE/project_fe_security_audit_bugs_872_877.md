---
name: project_fe_security_audit_bugs_872_877
description: Audyt bezpieczeństwa FE → bugi
metadata: 
  node_type: memory
  type: project
  originSessionId: 5cd37417-5fb6-4c33-84d6-fd7acf2387df
---

Audyt bezpieczeństwa FE (czerwiec 2026) → utworzone i naprawione bugi ADO **#872–#877** (każdy Bug + Fix→Done + Retest→Piotr T., komentarze z buildem). Wszystkie na main, ZWERYFIKOWANE e2e.

- **#872 (HIGH, FE)** brak nagłówków bezpieczeństwa w SSR → middleware w `src/server.ts` (X-Frame-Options DENY, nosniff, Referrer-Policy, Permissions-Policy, HSTS, COOP) + `app.disable('x-powered-by')`. **CSP CELOWO w trybie `Content-Security-Policy-Report-Only`** — DO ZROBIENIA: po obserwacji raportów zacieśnić i przełączyć na egzekwowany `Content-Security-Policy` (uwzględnia GA/Clarity/Turnstile/style inline); główny wysiłek = usunąć `'unsafe-inline'` ze `script-src` (nonce/`strict-dynamic`). Commit FE 271dd39. **Raporty CSP wpięte w Sentry** (commit 8c6eb7c, build 248+): `server.ts` buduje endpoint „Security Header" z `SENTRY_DSN` (override `CSP_REPORT_URI`) i dokleja `report-uri`; `deploy.yml` przekazuje `SENTRY_DSN` do kontenera SSR. AKCJA WDROŻ.: ustawić `vars.SENTRY_DSN` w Environments repo FE (pusty = bez raportowania). Źródło prawdy nagłówków FE vs Cloudflare = do uzgodnienia.
- **#873 (HIGH, FE+BE)** PIN kierowcy w query GET → POST z body. FE `driverHttp.service.ts` (8c13fa0). **BE część była już zrobiona przy #865** (commit 11cb314 `[HttpPost]/[FromBody]`).
- **#874 (MEDIUM, FE+BE)** brak CSRF (ciasteczka auth `SameSite=None` w prod) → **double-submit**: BE `Auth/XsrfTokenCookie.cs` + `Middleware/CsrfProtectionMiddleware.cs` (waliduje X-XSRF-TOKEN==XSRF-TOKEN dla mutujących żądań z ciasteczkiem sesji; **pomija /hangfire**; leniwie sadzi token na GET), wpięte w `AuthSessionManager`/`Startup`; FE `withXsrfConfiguration` w `app.config.ts`. BE a570b7c / FE 29b8b0d.
- **#875 (MEDIUM, FE)** treść artykułu przez `bypassSecurityTrustHtml` → `DomSanitizer.sanitize(SecurityContext.HTML)` w `article-detail.ts` (SSR-safe; **NIE DOMPurify** bo wymaga DOM na serwerze). 728b558.
- **#876 (MEDIUM, FE+BE)** claimToken auto-loginu w sessionStorage → ciasteczko HttpOnly `checkoutClaim` (BE ustawia przy `/auth/checkout` + czyści body token, czyta przy `/auth/checkout/claim`; `ref` z URL powrotu). Usunięto FE `checkout-claim.ts` + persist/read/clearClaim. BE 396fc6f / FE 6fafb2e.
- **#877 (LOW, FE)** `Secure` na ciasteczkach FE (warunkowo: tylko gdy `location.protocol==='https:'` — inaczej localhost http je odrzuca) + `rel="noopener noreferrer"`. ecf122e.

**Build do retestów: FE 247+** (deploy.yml ręczny, workflow_dispatch — push NIE wyzwala deployu!), **BE 166+** (deploy-mikrus.yml; #865 też tam jedzie). **DEPLOY-COUPLING:** #873/#874/#876 wymagają wspólnego deployu FE 247+ **i** BE 166+ (FE bez BE psuje logowanie/auto-login). Decyzje usera: tylko raport→potem fix po kolei; commit+push każdy na main; e2e płatności #876 + payload XSS #875 robione z lokalnym BE+FE+dev DB (P24 sandbox). Patrz [[reference_test_owner_account]] [[project_checkout_pay_first_staging]] [[feedback_user_runs_build]].
