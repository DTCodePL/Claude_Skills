---
name: project-prerender-client-state-flash
description: UI gated on localStorage flashes on the prerendered home page; defer rendering until after hydration with afterNextRender
metadata: 
  node_type: memory
  type: project
  originSessionId: 20c0332a-10bd-41f5-8e3f-9a5b8c0cf949
---

The catch-all route `**` in `src/app/app.routes.server.ts` uses `RenderMode.Prerender`, so the home page (and most public pages) is rendered ONCE at build time into static HTML — there is no per-request `REQUEST`/cookie available.

Consequence: any UI whose visibility depends on browser-only state (e.g. `localStorage`) gets baked into the static HTML in its "no data" state, then the client flips it after hydration → a visible flash on every load/refresh. This bit the cookie consent banner (`tp-cookie-consent-banner`): it was rendered in the prerendered HTML and disappeared once hydration read the stored decision.

**Why:** reading the cookie on the server (the `LanguageService` `inject(REQUEST)` pattern) does NOT help prerendered routes — there is no request at build time. It only helps `RenderMode.Server` routes.

**How to apply:** for such client-only widgets, keep them out of the server output and render only after hydration. Add a `hydrated = signal(false)`, set it in the constructor via `afterNextRender(() => this.hydrated.set(true))` (no-op on the server, so the initial client render still matches the empty server DOM — no hydration mismatch), and gate the template with `@if (hydrated() && ...)`. Verify by curling the dev server HTML and checking the component host is an empty `<!--container-->` (note: the component's scoped CSS is always in `<head>`, so grep for rendered DOM markers like `role="dialog"`, not class names that also appear in `<style>`). See [[project-ssr-prerender-backend]].
