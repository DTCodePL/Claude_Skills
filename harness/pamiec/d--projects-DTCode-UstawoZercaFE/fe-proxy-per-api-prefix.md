---
name: fe-proxy-per-api-prefix
description: New BE API prefix needs a matching entry in BOTH FE proxy.conf.js (dev) AND server.ts API_PREFIXES (prod SSR)
metadata: 
  node_type: memory
  type: project
  originSessionId: e5b0b927-03cb-4431-a2d6-f3be4a0ed92b
---

Every new backend controller route prefix consumed by the FE (e.g. `/ideas`, `/acts`, `/ai-usage`) must be registered in **TWO** places because `apiUrl` is `'/'` (same origin, for HttpOnly session cookies):

1. **Dev:** a `context: ['/newprefix']` block in `proxy.conf.js` (target `http://localhost:5047`, `secure:false`, `changeOrigin:true`), mirroring the existing `/acts` block. Then **restart `ng serve`** — `proxy.conf.js` is only read at dev-server start, not hot-reloaded.
2. **Prod/SSR:** add `'/newprefix'` to the `API_PREFIXES` array in `src/server.ts` (the SSR Express server proxies these to `API_TARGET`). Requires a **redeploy** to take effect.

**Why:** easy to forget one (or both). Symptom: the API path returns the SPA/404 instead of JSON — dev serves index.html, prod SSR returns 404 (no matching Angular route). Real example: `/ai-usage/summary` 404 on prod `ustawozerca.bieda.it/dashboard/settings` because `/ai-usage` was missing from both lists.

**How to apply:** add the prefix to both files together. `/auth` is special (bypasses GET text/html to the SPA); pure API prefixes (SPA page lives under `/dashboard/*`) are simple. See [[dev-proxy-https-redirect-cookies]], [[ustawozerca-deploy-mikrus]].
