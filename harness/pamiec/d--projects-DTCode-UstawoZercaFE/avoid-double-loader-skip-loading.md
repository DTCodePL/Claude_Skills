---
name: avoid-double-loader-skip-loading
description: "Avoid double loaders — if a component shows its own loading UI, mark the HTTP request SKIP_LOADING"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e221c095-3321-4b22-a996-1e0b0d356173
---

UstawoŻerca FE has a **global loading backdrop** (`uz-loading-overlay`, the green `loading.gif`) driven by `LoadingService` + `loadingInterceptor` — it shows for any HTTP request after a 250 ms delay. If a component ALSO renders its own loading indicator for the same request (e.g. a PrimeNG button `[loading]` spinner, or a "verifying…" state), you get a **double loader** (global dimmed backdrop on top of the local one).

**How to apply:** When a component handles loading locally, opt that request out of the global backdrop with the `SKIP_LOADING` HttpContext token from `core/loading/skip-loading.ts`. Chain it onto the existing context, e.g. in a service:
`{ context: withSkipGlobalError([400, 409]).set(SKIP_LOADING, true) }`.
Already applied to `AuthService.register` (button spinner) and `AuthService.confirmEmail` (activation "verifying" state); `resendConfirmation` keeps the global loader (no local indicator). The sibling opt-out for the global error toast is `withSkipGlobalError([statuses])` (`core/errors/skip-global-error.ts`) — used when a component renders the error inline instead. Verify by asserting `.uz-loading-overlay` count stays 0 during the request.
