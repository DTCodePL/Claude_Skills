---
name: project_analytics_ga4_clarity
description: "GA4 + Microsoft Clarity analytics — opt-in consent gating, config + consent-log endpoints, SILENT_REQUEST token"
metadata: 
  node_type: memory
  type: project
  originSessionId: 18747746-0bd5-43f5-bc30-42af119588b2
---

GA4 + Microsoft Clarity (Project ID `x2cx48rn78`) analytics added across FE/BE/DB.

- **Dwa strumienie GA4** w usłudze „TachoPing" (konto Dymekk208j): **prod = `G-D69ZTNRJY4`**, drugi/pre-prod = `G-WK3SNKEQHE`. Prod ID siedzi w BE `appsettings.json` (Enabled:true) + FE `environment.prod.ts`. Pre-prod trzyma `G-WK3SNKEQHE` w `environment.preprod.ts` ale ma `enabled:false`, więc realnie nic nie wysyła. (Przełączone 2026-07-02.)

- **Loading is strict opt-in**: nothing loads until the `analytics` category of [[feedback...]] `CookieConsentService` is granted. `AnalyticsService` (FE, `shared/services/analytics.service.ts`) watches consent via `effect()`, loads GA4 (manual gtag.js loader) + Clarity (official `@microsoft/clarity` package, `Clarity.init` + `consentV2`). Revoking consent deletes `_ga*`/`_clck*` cookies and reloads the page. SPA page_view sent manually on `NavigationEnd`.
- **IDs**: primary source is BE `GET /config/analytics` (`AnalyticsOptions`, section `Analytics` in appsettings; real IDs + `Enabled:true` in base appsettings.json = prod, `Enabled:false` in appsettings.Development.json). FE `environment.analytics` is the SSR/offline fallback; merge prefers non-empty BE values.
- **Consent audit (RODO)**: every decision is POSTed to BE `POST /consent/cookie-log` (anonymous, `ConsentController`) → `CookieConsentLogs` table (Script00021). Anonymous browser id stored in localStorage key `cookie_consent_id`; logged-in users also get `UserId`.
- **SILENT_REQUEST** (`shared/http/silent-request.token.ts`): HttpContextToken that makes `loadingInterceptor` skip the loading bar and `serverErrorInterceptor` skip the /public/500 redirect. Set it on any background/fire-and-forget HTTP call. Used by `AnalyticsConfigService` + `ConsentLogService`.
- GA4 has **no official Angular library**; community ones load at bootstrap + break SSR, so GA4 is a ~15-line manual loader. Clarity DOES have an official npm package (`@microsoft/clarity`) — its module is SSR-safe to import (only touches `window` inside method bodies).
