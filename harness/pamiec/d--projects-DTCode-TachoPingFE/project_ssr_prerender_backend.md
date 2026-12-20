---
name: project_ssr_prerender_backend
description: ng build prerender fails with /version timeout when backend is offline — not a code error
metadata: 
  node_type: memory
  type: project
  originSessionId: d0794f44-c506-414a-8c73-3e34d90b2c0b
---

`ng build` (SSR/prerender mode, `outputMode: server`) tries to prerender 12 static routes. `VersionService` (instantiated via `PublicFooter`, on every public route) fires an HTTP GET to `environment.apiUrl + 'version'` in its constructor. With no backend running during the build, that request hangs → `AbortError: Request ... was aborted` / `TimeoutError` → `Error: Terminating worker thread`, and the build exits 1.

**Why:** This is environmental (backend offline), NOT a compilation error. The compile phase completes fine — look for `Prerendered N static routes` and absence of `TS####`/`NG####` errors to confirm your code compiled.

**How to apply:** When verifying a change, treat a `/version` timeout / `Terminating worker thread` prerender failure as pre-existing. To truly verify compilation, run lint + format and check the build reaches the prerender phase without TS/NG errors; or run the dev server (no prerender) instead.
