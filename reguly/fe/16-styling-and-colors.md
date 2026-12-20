## FE · Styling & Colors

- Style PrimeNG **only through theming** (preset + design tokens). **Never override PrimeNG with your own CSS** — no `::ng-deep`, no targeting `.p-*` classes.
- **Never hardcode color values** (hex, rgb, rgba, hsl, named colors) in SCSS or templates. Colors come **only** from variables: `var(--p-*)` or `dt('…')`.
- Maintain one color base as the source of truth: `theme/palette.ts` (primitives) + `theme/app.preset.ts` (`definePreset(...)` mapping primitive → semantic → component), wired in `providePrimeNG`. Dark mode via `darkModeSelector` + `colorScheme`, not separate CSS.
- If no existing variable/token fits, **STOP and ask** before adding a new token. Never introduce a raw color unilaterally.
- **Exception — data-driven colors from the backend.** Colors that the user configures and the API returns (e.g. a category or label color) render whatever hex the API returns; they are legitimately dynamic at runtime and are **not** a "colors come only from tokens" violation. Declare each such case in the product documentation.
- **Light + dark are both mandatory across the whole application**, public area included — no area may force a single scheme. Dark mode is driven by the project's `darkModeSelector` class on the root element (named in the project facts), never by a parallel set of CSS rules.
