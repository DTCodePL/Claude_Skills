---
name: primeng21-version-deviations
description: Why UstawoZercaFE deviates from CLAUDE.md on animations/PrimeNG/ngx-translate (version-forced)
metadata: 
  node_type: memory
  type: project
  originSessionId: 579ad584-2441-4e21-bf48-8cc66b1c6b16
---

UstawoŻerca FE baseline (Angular 22) made deliberate, version-forced deviations from `.claude/CLAUDE.md`. Do NOT "fix" these back toward the literal CLAUDE.md text — they are correct for the installed versions and required for lint to pass.

- **No `@angular/animations` / `provideAnimations()`.** CLAUDE.md keeps `provideAnimations()` as tracked debt "because PrimeNG requires it". With **PrimeNG 21 (styled mode via `@primeuix/themes`)** and **ngx-toastr 20**, neither needs `@angular/animations` (both use CSS). Also `provideAnimations()` is `@deprecated` in Angular 22 and our ESLint `@typescript-eslint/no-deprecated` is an error → it would break lint. The package is uninstalled.
- **PrimeNG themes import from `@primeuix/themes`, not `@primeng/themes`.** `@primeng/themes` is a deprecated shim in PrimeNG 21. `definePreset`/`Aura` come from `@primeuix/themes` + `@primeuix/themes/aura`. Theme lives in `src/app/theme/` ([[ustawozerca-fe-baseline]]).
- **ngx-translate v18 is standalone:** no `TranslateModule`. Import `TranslatePipe` (and `TranslateService`) directly into component `imports`. In tests use `provideTranslateService({})`, not `TranslateModule.forRoot()`. `TranslateService.currentLang` is now a `Signal`; use `getCurrentLang(): string | null` for a snapshot (interceptor does this).
- **`@Service()` (CLAUDE.md) = `@Injectable({ providedIn: 'root' })`.** A literal custom `@Service()` decorator breaks Angular AOT DI.
- **`@angular/localize` removed** (we use ngx-translate, not `$localize`); tsconfig path-aliases need `baseUrl` + `ignoreDeprecations: "6.0"` under TS6.
- **`security.allowedHosts` must be non-empty** in `angular.json` — the `ng new` default `[]` makes the prod SSR server reject every request with HTTP 400.

Verified clean: `npm run lint`, `format:check`, `stylelint`, `npm test` (4/4 incl. Home AXE), `npm run build` (prerender + SSR home/404).
