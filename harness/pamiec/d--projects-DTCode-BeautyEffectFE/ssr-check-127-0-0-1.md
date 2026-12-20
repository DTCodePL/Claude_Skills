---
name: ssr-check-127-0-0-1
description: "Browser/curl checks of the built SSR app must use 127.0.0.1:4200 — a background ng serve on [::1]:4200 silently answers \"localhost\" instead"
metadata:
  node_type: memory
  type: project
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-07T13:53:21.033Z
---

On 2026-10-07 an `ng serve --port 4200` for BeautyEffectFE (started outside the architect session, running since
morning) listened on `[::1]:4200`, while the built SSR server (`node dist/BeautyEffect/server/server.mjs`, `PORT=4200`)
listened on `0.0.0.0:4200`. Both bound without error. `curl` and Playwright Chrome resolved `localhost` to `::1` and got
the Vite dev server (`/@vite/client` in the HTML, no prerender, no critical CSS) — checks of build output were quietly
made against the dev server.

**Why:** behaviour checks still matched the source, but anything about the built output (preloads, critical CSS,
prerendered HTML) was wrong until the URL was switched.

**How to apply:** for checks of the built app use `http://127.0.0.1:4200` (browser-check `baseUrl`, diag scripts,
curl). Before trusting a result, `netstat -ano | grep ":4200 "` — two PIDs means a shadow server. Do not kill a dev
server you did not start; just address IPv4. Related: [[spark-playwright-rownolegle]].
