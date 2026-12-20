## FE · Templates

- Use native control flow `@if` / `@for (… ; track …)` / `@switch`. Never `*ngIf` / `*ngFor` / `*ngSwitch`.
- Use the **async pipe** for observables.
- Do **not** assume globals like `new Date()` are available (SSR) — the component supplies the value.
- Lazy-render with `@defer` (use `@defer (hydrate on …)` under SSR).
