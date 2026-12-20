## FE · Errors & Monitoring

- Global `ErrorHandler` (`{ provide: ErrorHandler, useClass: AppErrorHandler }`) reports runtime errors and surfaces a message via `Notification`.
- HTTP error interceptor maps statuses to user messages (in a project with sign-in, `401` → refresh/logout); no raw errors leak to the UI.
- A monitoring SDK (Sentry-class), when the project has one, is initialized **separately for client and SSR server**; source maps in build; no PII. Log SSR via the server logger, not `console`.
- Wrap fragile template sections in `@boundary` so a section error does not crash the page.
