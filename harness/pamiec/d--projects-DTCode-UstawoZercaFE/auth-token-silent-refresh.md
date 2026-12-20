---
name: auth-token-silent-refresh
description: Auth = short access token (1h) + 7-day refresh token; silent refresh on 401 via sessionRefreshInterceptor
metadata: 
  node_type: memory
  type: project
  originSessionId: 70a0fb91-ec92-4564-a38a-84cd3b9684d4
---

FE↔BE auth is cookie-based: `accessToken` (HttpOnly JWT, **1h**, `ClockSkew=0`) + `refreshToken` (HttpOnly, **7 days**) + `XSRF-TOKEN` (JS-readable, double-submit; Angular auto-adds `X-XSRF-TOKEN` on mutating calls). BE `POST /auth/refresh` mints a new access token from the refresh cookie; `GET /auth/me` ALSO mints a fresh access token (that's why a page reload silently "fixes" an expired session — key debugging clue if someone reports 401s that vanish after refresh).

Silent refresh implemented (2026-07-05) in `core/auth/session-refresh.interceptor.ts` + `SessionRefresh` service: on a 401 (not skipped, browser only, not `/auth/refresh` itself) it calls `/auth/refresh` **single-flight** (shared across parallel 401s) and retries the original request; if refresh also 401s → `AuthState` cleared + redirect to `/auth/login` with one `COMMON.ERROR_UNAUTHORIZED` toast. Registered LAST (innermost) in `withInterceptors` so a successful retry never reaches `httpErrorInterceptor` (which now ignores 401). Requests that handle 401 inline opt out via `withSkipGlobalError([401])` (login, `/auth/me`).

To E2E-test interceptors without flaky SPA nav: grab Angular's real `HttpClient` in dev via `window.ng.getComponent(el).authState.authService.http` and fire a protected GET — full interceptor chain runs, no route/chunk load. Verify via network log (401 → POST /auth/refresh 200 → retry 200). See [[local-dev-login]].
