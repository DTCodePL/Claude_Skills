---
name: zebrani-design
description: Use this skill to generate well-branded interfaces and assets for Zebrani.pl, either for production or throwaway prototypes/mocks/etc. Contains essential design guidelines, colors, type, fonts, assets, and UI kit components for prototyping. Zebrani.pl is a Polish B2B-first SaaS for digital loyalty programmes (stamps or levels), built on PrimeNG 22 + Aura.
user-invocable: true
---

Read the README.md file within this skill, and explore the other available files.
If creating visual artifacts (slides, mocks, throwaway prototypes, etc), copy assets out and create static HTML files for the user to view. Style them with `styles/primeng-aura.css`, which reproduces PrimeNG's own `.p-*` classes on Zebrani tokens — that is how a plain HTML mock ends up looking like the real app. If working on production code, you can copy assets and read the rules here to become an expert in designing with this brand.

**This package ships no component implementation.** `components/*.prompt.md` carries the usage rules — what each component is for in Zebrani, the approved Angular markup, and the brand constraints — and `styles/primeng-aura.css` carries the class layer for static mocks. To *look* at a component, open **`/design/komponenty`** in the running app: real PrimeNG 22 on the real preset, in both themes.
If the user invokes this skill without any other guidance, ask them what they want to build or design, ask some questions, and act as an expert designer who outputs HTML artifacts _or_ production code, depending on the need.

## Non-negotiables for Zebrani.pl

Read `readme.md` first — including its **Relationship to the product code** section — then `guidelines/99-audit.html` for what is undecided. Before designing anything substantial, read the product spec at `github.com/DTCodePL/Dokumentacja` under `Zebrani/` — it is the normative source of truth and it changes.

0. **This package is a mirror, not the source.** Token values come from `ZebraniFE/src/app/theme/`; the normative rules come from `Zebrani/`. If a value here disagrees with the code, the code wins. This package uses the prefix `--z-*`, the product uses `--zeb-*` — same values, two namespaces. Last sync: `2026-12-29`.
1. **PrimeNG 22 + Aura is the base.** Look up the PrimeNG component first, use it, and only compose existing components when something is missing. Do not author new base components. Target: 0. Read the matching `components/<Name>.prompt.md` before you use one — and mind the deprecations: `p-button` is out (use the `[pButton]` directive on a native `<button>`), `MultiSelect` is out (use `Select` with `[multiple]="true"`), and control width comes from the `[fluid]` input, not from CSS.
2. **Icons: PrimeIcons only.** Never redraw a glyph, never use emoji, never use a unicode character as an icon, never add a second icon set.
3. **Charts: Chart.js only.** Never draw a chart as SVG or styled divs.
4. **Colour comes from tokens.** Use the `--p-*` aliases. Never write a brand HEX in a component.
5. **Wasabi is a background, not a text colour.** A Wasabi CTA carries Ink text; white on Wasabi is forbidden (1.49:1), and Wasabi *as text* is 1.11:1 on the worst light surface (the chrome band, Cream 300) — the 1.42:1 sometimes quoted is the measurement on the content surface (Cream 100), not the one to quote. For text, outlines and icons use `--p-zebrani-accent-text-color` (Jade) or, when the accent must stay in the CTA family, `--p-zebrani-readable-primary-color`. One primary Wasabi action per view — it is an accent, not a fill.
6. **Jade is the secondary role.** Links, focus rings, secondary buttons and field focus/hover borders are Jade. **Jade is not `success`** — `success` / `info` / `warn` / `danger` / `help` keep Aura's functional palettes.
7. **Focus is Jade, not primary.** The ring must clear 3:1 against the surface and Wasabi does not. Always visible; `outline:none` without a replacement is forbidden.
8. **Colour is never the only signal.** Text or an icon comes with every error, success and selection.
9. **Cream is the light page, not white. Ink is the dark page, not black.** Even `surface.0` — the lightest step — is Cream 50, not `#FFFFFF`.
10. **Filled functional buttons are mode-dependent.** Light: a dark fill with a Cream label. Dark: a light fill with an Ink label. Both thresholds (4.5 label-vs-fill, 3.0 fill-vs-page) only hold that way — do not force one scheme across both themes.
11. **The logo is the supplied SVG.** Never re-typeset `Zebrani.pl` from a font, never recolour the Wasabi dot, never add an outline/shadow/gradient. Minimums: 24px lock-up, 16px symbol. The public name always includes `.pl`.
12. **Figtree is the only text family.** Use the supplied local normal/italic variable WOFF2 files through `--z-font-sans` (`--zeb-font-ui` in the product); never add a second family. Polish glyph support is mandatory. The scale is normative in `PROD-TYPOGRAFIA` — nine steps, `14/20` through `48/56`; do not invent an intermediate size. Nothing is smaller than 14px. Button and field labels are 600, buttons and fields have 12px corners.
13. **The zebra stands on empty and end screens only**, in the existing product drawings (this package ships none). It is decorative, never next to an error. An empty panel page is a ticket with the zebra and the drawing of that page, both taken from the product. Do not draw new zebras, illustrations or stripes: the mascot style is not approved. The only stripes are those of the page-loading state, specified in `Zebrani/wymagania-przekrojowe/wczytywanie-strony.md`.
14. **Screens live inside a layout component.** The layouts are specified in `Zebrani/interfejsy/layout/` (publiczny, zalogowany, sprzedawca, wlasciciel, administrator); use the one for the screen's area and do not invent a layout. A screen whose area has no layout there is `BLOCKED — MISSING LAYOUT COMPONENT`.
15. **Do not fill in missing decisions.** Flag `PROPOSAL` or `MISSING SPEC` instead. Prices, marketing copy, FAQ answers, company details and most sub-page responsibilities are open questions.
16. **Copy is Polish, sentence case, second person, no emoji.** Use the exact domain vocabulary from `Zebrani/SLOWNIK.md`.
17. **Check both viewports:** `1280×720` and `360×530`. No horizontal page scroll on mobile; every basic action reachable without hover.
