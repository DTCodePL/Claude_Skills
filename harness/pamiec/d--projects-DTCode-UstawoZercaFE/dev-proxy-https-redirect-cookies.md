---
name: dev-proxy-https-redirect-cookies
description: "Local auth/session testing — BE HTTPS redirect sends proxied /auth POSTs to :7233, so session cookies bind cross-origin (not FE :4200)"
metadata: 
  node_type: memory
  type: project
  originSessionId: e518ddb5-277e-43ca-8012-2733f20dfbe9
---

When testing login/session locally: the FE dev proxy (`proxy.conf.js`) targets `http://localhost:5047` for `/auth/*` JSON calls, but the ASP.NET BE answers with an HTTPS redirect (307) to `https://localhost:7233`. The browser follows it, so the actual `POST /auth/login` (and `/auth/me`, `/auth/logout`) hits `:7233` directly — **cross-origin from the SPA at `:4200`**.

Consequence: the invalid-credentials / validation paths test fine (no cookies needed), but the **success path's session cookies (`accessToken`/`refreshToken`, HttpOnly) get set on the `:7233` origin**, not `:4200`, so they won't be sent back on subsequent `:4200` requests — the session won't persist across reload locally.

**Why:** auth is cookie-based and the proxy is meant to keep everything same-origin so HttpOnly cookies work without CORS/`withCredentials`; the BE's `UseHttpsRedirection` breaks that intent in dev.

**How to apply:** to exercise the full logged-in flow locally, point the proxy `target` at the BE HTTPS origin (`https://localhost:7233`, `secure:false`) or disable HTTPS redirection in the BE dev profile — don't add `withCredentials` to the FE (architecture assumes same-origin). Not a defect in the login page code. Related: [[avoid-double-loader-skip-loading]].
