repo: DTCodePL/Dokumentacja
branch: main
path: Zebrani

## Last sync

date: 2026-12-29

### Updated in this project

- Smallest text 14/20; 12px corners on buttons and fields, 24px on the bottom sheet; weight 600 on
  button and field labels; tooltip and toast metrics, opaque toasts.
- New `zebraniTint` primitives and `extend` colour tokens (ticket, avatars, customer card, charts,
  shadows); button widths and the 48px icon button; the zebra on empty and end screens.

### Previous sync — 2026-08-02

- Re-read both product repositories. The previous entry claimed `ZebraniFE` was empty — that
  was already false when it was written and is corrected under "Related repositories" below.
- Re-synced `tokens/semantic.css` with `ZebraniFE/src/app/theme/`: all `102` Aura semantic
  colour tokens plus the `2` Zebrani `extend` tokens, Light and Dark.
- **Removed the React component layer.** 34 `.jsx` mirrors, their 34 `.d.ts` props contracts,
  7 demo cards loading React/ReactDOM/Babel from `unpkg`, the `_ds_bundle.js` bundle built from
  those mirrors, and `templates/` (both control frames, which only worked through that bundle).
  The product is Angular and has no React at all, so this was a second implementation of the
  same PrimeNG components in the wrong framework, never compared against real code. Components
  are now looked at in the live gallery at `/design/komponenty`. What stayed: the 34
  `components/*.prompt.md` usage rules, with their examples rewritten to PrimeNG 22 for Angular,
  and the class layer `styles/primeng-aura.css` for static mocks. 187 → 103 files.

### Previous sync — 2026-08-01T12:00:24Z

- Built the whole design system from the `Zebrani/` product spec: participants, roles, programme models, interface documents and the open-questions register.
- Generated all colour tokens from `zebrani-aura-preset.ts` and the Aura 3.0.0 colour inventory — 242 Aura primitives, 44 brand primitives, all 102 semantic aliases, Light + Dark.
- Imported the official palette board `paleta-zebrani.svg` / `.png` into `assets/brand/`.
- Added the approved Figtree typography: local normal/italic variable WOFF2 files, OFL licence, size/line-height tokens and the mandatory Polish glyph test.
- Recorded every undecided item as `PROPOSAL`, `MISSING SPEC`, `LIBRARY GAP` or `BLOCKED` rather than inventing it.

## Related repositories

### `DTCodePL/ZebraniFE` — has code, and it owns the token values

Angular 22 application (standalone, signal-first, zoneless, `OnPush`, SSR) on PrimeNG 22 with
the Aura preset. Roughly 47 TypeScript, 14 HTML and 16 SCSS files under `src/`.

What exists there today:

- `src/app/theme/` — **the source of truth for every colour token in this package**:
  `palette.ts` (brand primitives), `semantic-colors.ts` (the 102 semantic overrides),
  `component-tokens.ts` (button severities), `extended-tokens.ts` (the two `zebrani.*` tokens),
  plus `foundations.scss` (`--zeb-*` aliases) and `fonts.scss` (self-hosted Figtree WOFF2).
  `app.preset.ts` wires them through `definePreset(Aura, …)`.
- Three layout shells matching the three access contexts: `PublicLayout`, `LoggedLayout`,
  `StaffLayout` (`src/app/layout/`).
- A living design preview at `/design` — `typografia`, `kolory`, `komponenty`
  (`src/app/public/design/`). The colours page measures contrast at runtime from
  browser-resolved token values, per theme; it is the practical check for a token change.
- Cross-cutting `core/`: SEO service, i18n (`pl` + `en`), notifications facade, global error
  handler and HTTP error interceptor, and the `ThemeMode` service that toggles `.app-dark`.
- Brand assets in `public/brand/` (logotypes, symbol, favicon) and Figtree in `public/fonts/`.

What does **not** exist there yet — do not mirror it, and do not assume it:

- No product feature screens. No authentication, purchase, registration, loyalty-programme,
  owner, customer, staff-POS or administrator views. `logged/` and `staff/` hold placeholder
  pages only.
- No custom base UI components. The package's target of `0` own base components still holds;
  the app composes PrimeNG directly. `shared/` contains only `BrandLogo`.
- No forms beyond the demo form on the `/design` components page.

Consequences for this package:

- `tokens/semantic.css` and `tokens/primitive-zebrani.css` are **mirrors**. When they disagree
  with `ZebraniFE/src/app/theme/`, the code wins and the package is what gets fixed
  (`Zebrani/architektura-techniczna/design-system.md` § "Źródło wartości i przestrzenie nazw").
- That direction is now enforced automatically. `ZebraniFE/src/app/theme/design-system-mirror.spec.ts`
  runs in `npm test`, resolves the preset (`light-dark()` split into both modes, `{alias}`
  substitution) and compares it token-by-token against this package's `tokens/semantic.css` —
  including the separate copy installed as the `zebrani-design` skill. It fails with the list
  of drifted tokens and the sync procedure. It skips, without failing, on a machine that does
  not have the package on disk.
- The class layer in `styles/primeng-aura.css` has **not** been verified against real feature
  screens, because there are none yet. The `components/*.prompt.md` usage rules had their code
  examples rewritten against the installed PrimeNG 22 and the `/design/komponenty` gallery on
  2026-08-02, but their product rules still come from the interface documents, not from shipped
  code.

### `DTCodePL/ZebraniBE` — genuinely empty

`main` is a single "Initial commit" containing only a one-line `README.md`. No solution, no
projects, no `Scripts/`, no `DbDiagram.dbml`. There is no API contract, no schema and no
enum vocabulary to mirror. Anything this package says about backend data remains derived from
the product documentation, not from code.

Re-check both on the next sync: `ZebraniFE` once real feature screens land (then the
`components/*.prompt.md` rules and `styles/primeng-aura.css` become verifiable), `ZebraniBE`
once it stops being empty.

## Screen map

| Project file | Built from |
| --- | --- |
| `tokens/primitive-zebrani.css`, `tokens/semantic.css` | `ZebraniFE/src/app/theme/palette.ts`, `semantic-colors.ts`, `extended-tokens.ts` (source of truth); background: `Zebrani/architektura-techniczna/system-kolorow-ui.md` |
| `tokens/primitive-aura.css` | `Zebrani/zasoby/identyfikacja-wizualna/prime-ng/aura-3.0.0-color-tokens.json` |
| `tokens/typography.css`, `assets/fonts/*`, `guidelines/type-*.card.html` | `Zebrani/produkt/typografia.md`, `Zebrani/decyzje/2026-08-01-typografia-figtree.md`, `Zebrani/architektura-techniczna/system-kolorow-ui.md` (16px base invariant) |
| `guidelines/00-foundations.html` | `Zebrani/architektura-techniczna/system-kolorow-ui.md` |
| `guidelines/01-library-map.html` | `Zebrani/architektura-techniczna/system-kolorow-ui.md`, `Zebrani/interfejsy/**/README.md` |
| `guidelines/02-responsive-playground.html` | `Zebrani/interfejsy/layout/**/README.md`, `Zebrani/interfejsy/README.md` |
| `guidelines/03-layout-contracts.html` | `Zebrani/interfejsy/layout/README.md`, `layout/zalogowany/README.md`, `layout/publiczny/README.md`, `layout/sprzedawca/README.md` |
| `guidelines/99-audit.html` | `Zebrani/kwestie-otwarte/*.md`, `Zebrani/produkt/identyfikacja-wizualna.md`, `Zebrani/produkt/typografia.md` |
| `guidelines/brand-*.card.html`, `assets/logo/` | `Zebrani/zasoby/identyfikacja-wizualna/logo/README.md` and the supplied logo package |
| `components/forms/*` | `Zebrani/interfejsy/strony-publiczne/kup/README.md`, `logowanie/README.md`, `rejestracja-klienta/README.md`, `Zebrani/wymagania-przekrojowe/format-pinu-personelu.md`, `format-email-i-hasla-konta.md` |
| `components/data/*`, `components/panel/*` | `Zebrani/interfejsy/wlasciciel/sprzedawcy/README.md`, `strony-publiczne/landing-page/README.md`, `zarzadzanie-zgodami-cookies/README.md`, `umow-rozmowe/README.md` |
| `components/menu/*` | `Zebrani/interfejsy/layout/zalogowany/README.md`, `layout/publiczny/README.md`, `Zebrani/interfejsy/{klient,wlasciciel,administrator}/README.md` |
| `readme.md` (product context, content fundamentals) | `Zebrani/produkt/*.md`, `Zebrani/SLOWNIK.md`, `Zebrani/interfejsy/**`, `Zebrani/kwestie-otwarte/**` |
