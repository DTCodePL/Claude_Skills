## FE · Figma Design System & Brand Assets

- The project's Figma file defines the design language; PrimeNG provides component anatomy and behavior. Do not recreate PrimeNG components in custom HTML/CSS.
- Colour system: primitives in `theme/palette.ts`, the primitive → semantic → component mapping in `theme/app.preset.ts`, semantic aliases in `theme/foundations.scss`. Contrast is enforced at the semantic-token level (WCAG AA, light + dark): 4.5:1 for text, 3:1 for large text and UI components — always state the worst surface, not the average.
- **Path trap in Aura:** filled button variants live under `button.root.<severity>`, not `button.<severity>`. A token in the wrong path is **silently ignored** — no compile error. Always verify visually in the running app, not just by the build.
- UI icons use the locally bundled `primeicons` package (`pi pi-*`). Do not fetch icon assets from Figma or a CDN. Third-party brand marks (identity providers, payment operators, wallets) are the vendor's official artwork, never repainted into tokens and never replaced with a PrimeIcons glyph — each such case needs its own recorded decision.
- Typography: self-hosted WOFF2 only — **never** Google Fonts, a CDN, or an `@import` from the internet; `font-display: swap`; no component declares its own `font-family`; `font-synthesis: none`; Polish glyphs `ĄĆĘŁŃÓŚŹŻ ąćęłńóśźż` are a **blocking** requirement.
- Brand assets (logotypes, symbols, favicon) used by the app live in the project's brand folder under `public/` and are referenced through one constants file, never hand-typed paths (both named in the project facts). Figma MCP asset URLs are temporary and must never be committed.
- Static raster images use `NgOptimizedImage`; choose the Light/Dark logo variant that matches the active theme.
- **Figma MCP asset sourcing**
  - Never transfer an asset through the conversation as Base64 or a data URL. After searching, use URLs/metadata, download only the selected source as binary, and upload it through the Figma MCP asset-upload flow. Import SVGs as editable vectors.
  - MCP cannot operate other Figma plugin UIs (for example, Iconify or Unsplash); never claim that it can. Source the asset outside the plugin and upload it through MCP.
  - Default stock-photo sources are Pexels or Unsplash. Preserve the source-page link in the handoff or Figma source notes.
  - Never replace PrimeIcons with a broad icon library.
