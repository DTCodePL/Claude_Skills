## FE · Tooling

- ESLint (flat config; the version in `package.json`) + angular-eslint + Prettier + stylelint. Tests with **Vitest** (builder `@angular/build:unit-test`, jsdom, shared providers via `providersFile`, browser-API shims via `setupFiles`).
- Spec files in one Vitest worker share `window`, `document`, `history`, globals and modules (the Angular builder defaults to `isolate: false`), so a spec cleans up whatever global state it changes.
  - A spec that substitutes a global or a `document`/prototype property restores it after each test (e.g. via a restore helper from `core/testing`, or `vi.stubGlobal` with `vi.unstubAllGlobals`).
  - Never spy on global timer functions (`setTimeout`, `setInterval`, …): a restored spy can leave a dead fake clock behind and hang `delay`/`debounceTime` in later files; assert `vi.getTimerCount()` with fake timers instead.
  - History is shared as well: history-length assertions stay relative, and a spec never relies on entries ahead of the current one.
  - A spec that boots the Angular server platform cleans up `globalThis` after each test: restores the DOM types Domino replaced and deletes `ngServerMode`, set already by importing the server config.
- Lint enforces: `@typescript-eslint/no-deprecated`, `explicit-member-accessibility`, `no-explicit-any`, no `@HostBinding`/`@HostListener`, inline `template:`/`styles:`, Observable-over-Promise (`no-floating-promises`, `no-misused-promises`), `max-classes-per-file: 1`, no `@angular/animations`; stylelint enforces `color-no-hex` outside `theme/`; angular-eslint template rules add the accessibility preset and `prefer-control-flow` / `prefer-ngsrc`.
- **Quality gates** run the same loop — `npm ci`, `npm run lint`, `npm run format:check`, `npm test`, `npm run build` on Node 26 — in CI (`.github/workflows/ci.yml`). **AXE runs inside `npm test`**, not as a separate lint rule. Deployments stay manual-only, never a quality gate.
