## FE · Animations

- The UI is **always animated** (entrances, hover/press, state transitions), but animations are authored **only in SCSS** (`@keyframes` / `transition` + motion tokens for duration/easing) — **never in TypeScript**.
- **Never import `@angular/animations`** and never use the `animations:` metadata key. Use CSS / `animate.enter` / `animate.leave` when a lifecycle hook is required.
- All motion is gated by `@media (prefers-reduced-motion: reduce)`; no infinite loops (justified exceptions only).
- Anything that would require mutating DOM text or styles over time from TypeScript must be solved in CSS instead. If a media element ever needs the imperative API (`play()` / `pause()`), wrap it in RxJS (`defer` + `from`) so no `async`/`await` or `.then()` enters the app layer.
