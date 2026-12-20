## FE · Deprecated APIs — NEVER USE

- Never use any symbol marked `@deprecated` — `@typescript-eslint/no-deprecated` flags this as an error; build deprecation warnings are treated as errors.
- Never import from `@angular/animations` — use CSS animations (see FE · Animations).
- Never use `@HostBinding` / `@HostListener`, `ngClass` / `ngStyle`, `*ngIf` / `*ngFor` / `*ngSwitch`, or signal `mutate`.
- **No exceptions.** `provideAnimations()` is **not** used: PrimeNG 22 has migrated to `animate.enter` / `animate.leave` and no longer imports `@angular/animations`. The package is not installed — adding it back would be a regression.
- `withFetch()` is deprecated — fetch is the default `HttpClient` transport from Angular 22. Call `provideHttpClient(withInterceptors([...]))` without it.
