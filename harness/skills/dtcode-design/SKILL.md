---
name: dtcode-design
description: Use this skill to generate well-branded interfaces and assets for DTCode (a Polish software house — navy + electric-blue, PrimeNG Aura base, beaver mascot). Contains the DTCode brand layer — colors, type, fonts, assets and the DTCode-on-PrimeNG skin — for skinning the PrimeNG Community library in Figma or code, and for prototypes/mocks.
user-invocable: true
---

Read the `readme.md` file within this skill, and explore the other available files.

If creating visual artifacts (slides, mocks, throwaway prototypes, etc), copy assets out and create
static HTML files for the user to view. If working on production code, you can copy assets and read
the rules here to become an expert in designing with this brand.

If the user invokes this skill without any other guidance, ask them what they want to build or
design, ask some questions, and act as an expert designer who outputs HTML artifacts _or_ production
code, depending on the need.

## Quick map
- `readme.md` — full brand guide: voice, visual foundations, iconography, PrimeNG mapping, caveats.
- `styles.css` — single entry point; `@import` it to get every token, font-face and the grid.
- `tokens/` — color/theme/type/spacing/radius/elevation/motion CSS custom properties.
- `skin/` — the concrete DTCode-on-PrimeNG skin as CSS: PrimeNG-shaped classes carrying DTCode's
  exact colors/radii/focus — the reference for what each PrimeNG component should look like.
- `assets/` — logos (dark/light/alpha), wordmark, mascot (full + avatar), favicons.
- `guidelines/` — foundation specimen cards (Colors, Type, Spacing, Brand).

## Non-negotiables
- **Use PrimeNG components as-is.** Build every element from the *Primeng Design system (Community)*
  library (PrimeNG in code). **Never restyle, reshape, redraw or fork them** — keep PrimeNG's
  anatomy/geometry/spacing/states. The only permitted change is applying **DTCode colors** (the
  DTCode theme). No custom or alternative components.
- **Always design at two resolutions:** **1280×720px** (full) and **530×360px** (compact). Produce
  and check both, never just one.
- **Always design in two color versions:** **light** (default) and **dark** (add `dt-dark`). Never
  deliver a single theme only.
- Design with **tokens/roles** (`var(--dt-*)`), never raw hex.
- **Dark mode** = add class `dt-dark` on a wrapper/`<html>`.
- Icons = **PrimeIcons** (`pi pi-*`) via CDN; in Figma use the library's **Icons-Prime** set.
- Layout = **Bootstrap grid only** (`.container/.row/.col-*`). **No Tailwind. No Bootstrap components.**
- **Mascot** used sparingly (hero, onboarding, empty/success/error, marketing) — never in dense tables
  or small controls. Never redraw the logo or mascot; use the raster assets in `assets/`.
- Buttons + tags are pills; inputs 12px; cards 20px; dialogs 24px. Keep motion + shadows restrained.
- Voice: direct, competent, friendly, concise. Sentence case. No emoji in UI.
