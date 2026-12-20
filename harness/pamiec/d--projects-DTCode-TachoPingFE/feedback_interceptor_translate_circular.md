---
name: feedback-interceptor-translate-circular
description: HTTP interceptors that inject LanguageService (or any service that depends on TranslateService) must skip /assets/i18n/ requests to avoid a silent circular DI failure that breaks initial translation loads.
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 33f497da-a2b4-4eb9-9f28-32a8feb829cf
---

If an `HttpInterceptorFn` injects `LanguageService` (or anything that transitively depends on `TranslateService`), it MUST early-return for translation file URLs (e.g. `req.url.includes('/assets/i18n/')`).

**Why:** `TranslateService` constructor calls `setDefaultLang(...)` which synchronously fires an HTTP request via the configured `TranslateLoader`. Subscribe runs the interceptor chain synchronously. If the interceptor calls `inject(LanguageService)` while `LanguageService` is still being constructed (it injected `TranslateService` first), Angular sees a circular dependency and the interceptor throws. ngx-translate's `loadAndCompileTranslations` silently swallows the error and caches the failed observable in `_translationRequests[lang]`. Subsequent `translate.use(lang)` calls return that cached failed observable and never re-fetch — so the affected language (the default, plus whatever was in `localStorage` at init time) permanently shows raw translation keys.

**How to apply:** When writing any HTTP interceptor for this project that reads from `LanguageService` (or any service with a transitive dep on `TranslateService`), gate it with `if (req.url.includes('/assets/i18n/')) return next(req);`. Static asset requests don't need `Accept-Language` anyway — that header is meaningful only for the backend API.

Related: [[project-tacho-ping]]
