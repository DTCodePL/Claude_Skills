## FE · Design System Preview

- Living preview at **`/design`** (`typografia`, `kolory`, `komponenty`): real components against the real preset, so a token regression shows up there before it reaches the product. Keep it current when the preset changes. Not product content: `Disallow: /design/` in `robots.txt`.
- Light/Dark is driven by the shared **`ThemeMode`** service (`core/theme/`) — toggles `.app-dark` on the root element, SSR-safe (server always renders Light), persists the choice via ngx-webstorage. Never hand-roll a second theme toggle.
- The colours page **measures** contrast at runtime from browser-resolved token values, per theme. Tokens built on `color-mix()` resolve to `color(srgb … / a)` and are flattened over the surface before measuring — a translucent colour must never be scored as if it were opaque.
