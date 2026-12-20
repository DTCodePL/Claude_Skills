# DTCode Design System

A production-oriented design system for **DTCode** — a Polish software house building modern web
applications, business platforms and custom digital products. The brand pairs deep-navy /
electric-blue **tech confidence** with a friendly beaver mascot ("robimy robotę" — we get the job
done). This package is the source of truth for the brand skin applied to a **PrimeNG (Aura base)**
component library, with **Bootstrap grid only** for layout. **Tailwind is not used.**

> Brand line: *"Software, który robi robotę."* — Software that gets the job done.

## Delivery conventions (always)

- **Two resolutions.** Every artifact (mock, screen, slide, marketing frame, UI-kit view) is
  designed at **both 1280×720px** (full / desktop) and **530×360px** (compact / small). Check both.
- **Two color versions.** Every artifact ships in **both light** (default) **and dark** (add the
  `dt-dark` class on a wrapper / `<html>`). Never deliver a single theme only.

## What this is

This package is the **DTCode brand layer** — design tokens, a concrete DTCode skin (CSS), brand
assets and specimen cards — meant to be **applied on top of the PrimeNG Community component
library**. The components come from PrimeNG (in Figma: the *"Primeng Design system (Community)"*
library you've added to the file; in code: PrimeNG themed with a DTCode Aura preset). This system
supplies the DTCode *look*: colors, type, radii, focus/glow, spacing, voice.

- **PrimeNG provides the components**; DTCode provides the look (colors, radii, focus, glow).
- **Bootstrap provides the grid only** (`.container`, `.row`, `.col-*`, breakpoints, gutters). No
  Bootstrap buttons/cards/forms/modals.
- **Design with tokens, not raw hex.** Everything resolves from semantic roles (`--dt-primary`,
  `--dt-surface`, `--dt-text-secondary`) that flip per theme.

## Skinning PrimeNG with DTCode (Figma workflow)

> **Hard rule — use PrimeNG as-is, recolor only.** Build every UI element from the corresponding
> component in the *"Primeng Design system (Community)"* library (the asset added to the Figma file /
> PrimeNG in code). **Do not restyle, reshape, redraw, fork or override these components** — keep
> their anatomy, geometry, spacing, sizing and states exactly as PrimeNG ships them. The **only**
> permitted customization is applying **DTCode brand colors** (the DTCode color theme). Never invent
> custom/alternative components or hand-tweak individual instances beyond color.

In Figma:

1. **Base component** = the PrimeNG library instance, used **as-is** (button, input, table row, …).
2. **Recolor** with DTCode colors (palette below / the *Colors* cards): primary action = electric
   blue `#006AE9` (hover `#0289F8`); surfaces per theme; text = navy `#061126` (light) / near-white
   (dark). Never leave stock Aura BlueGray.
3. **Theme-level only** (not per-component restyling): DTCode's fonts (Manrope / Inter / JetBrains
   Mono) and the blue focus ring come from the theme/preset — set them once at the theme level, never
   by reshaping components one by one.
4. **Imagery / mascot** — drop in the raster assets from `assets/`; mascot sparingly.

Exact per-part values live in `skin/*.css` (the DTCode-on-PrimeNG recipe as code) and are visualized
in the `guidelines/` cards. Copy values verbatim — do not round to a 4/8px grid.

## Sources (the reader may not have access — recorded for provenance)

1. **`Primeng Design system (Community).fig`** — mounted Figma file. This is a *generic community
   PrimeNG kit* (Urbanist + Inter type, Aura/Tailwind BlueGray token palette). It is the **source of
   truth for component STRUCTURE**: 56 component families, their variant axes, states and the
   PrimeIcons glyph set. It is **not** DTCode-branded — its colors/fonts are the stock Aura defaults,
   which DTCode replaces with the brand tokens in `tokens/`.
2. **`DTCode_Digital_Brand_Guidelines_v2.0.pdf`** (uploads) — the authoritative **brand skin**:
   palette (navy/blue/beaver/cream), semantic roles, type scale, spacing, radii, focus, motion,
   voice, page patterns. Where the .fig and the PDF disagree on color/type, **the PDF wins** (it
   defines DTCode; the .fig defines PrimeNG's structure).
3. **Brand assets** (uploads → `assets/`): full logo (dark/light + alpha variants), wordmark,
   mascot ("maskotka") + transparent avatar, favicons / app icons, `site.webmanifest`.
4. **`uploads/fonts.css`, `google-fonts-links.md`** — recommended web type: Inter, Manrope,
   JetBrains Mono.

## Brand DNA (from the guidelines)

Four pillars — the brand should read *technical but alive*:
- **Tech confidence** — dark navy, electric-blue glow, decisive contrast.
- **Friendly mascot** — the beaver is the "host": greets, helps, guides, aids recall. Never infantile.
- **Clean systems** — PrimeNG components, consistent tokens, no class chaos.
- **Polish craft** — solid, gets-it-done, without corporate sterility.

## Logo & wordmark

The official mark is a **wide banner**: beaver-with-laptop mascot + "DTCode" wordmark (DT electric
blue, "Code" white/navy). The final logo **has no "Software House" tagline**. Files in `assets/`:

| File | Use |
| --- | --- |
| `logo_full_dark.png` | Primary — dark theme, hero, headers, social cover |
| `logo_full_light.png` | Primary — light theme, documents |
| `logo_alpha_dark.png` | Alpha blue frame — controlled page backgrounds (dark) |
| `logo_alpha_light.png` | Alpha navy frame — lower-intensity light layouts |
| `dtcode_wordmark_light.png` | Wordmark only |

**Rules:** keep mascot↔wordmark visual weight balanced; protection zone ≥ the height of the "T"
around the frame; web header ≥ 240px wide, social cover ≥ 1200px; **use the mascot alone as
icon/avatar**; never re-color the frame, add out-of-system glow, or randomly alter the beaver's face.
Do not use the checkerboard-preview variant as a production asset. **These raster PNGs are the
creative direction; production needs vector (SVG/AI/EPS) exports** — flagged as a caveat below.

## Mascot usage

The beaver = practical engineering, persistence, craft, problem-solving. Use **intentionally and
sparingly**: hero sections, onboarding, welcome/empty/success states, selected error pages, employer
branding, marketing, doc covers. In hero: **max ~35% width**. **Never** place the full mascot inside
dense data tables, small form controls, or repetitive app components; never turn it into generic
cartoon decoration. Avatar = mascot only (no wordmark). See `assets/mascot_full.png`,
`assets/mascot_avatar.png`.

---

## CONTENT FUNDAMENTALS (voice & microcopy)

**Voice:** direct, competent, friendly, concise, practical — *"konkretnie, bez nadęcia, z
eksperckością, po ludzku."* (To the point, without pomp, with expertise, human.) Confident and
technical; humor only when it does not lower trust — never meme-branding in core UI.

- **Person:** speak to the user as **"you" / "we"** ("we build", "let's talk"). Warm but professional.
- **Casing:** sentence case for UI, headings and buttons (not Title Case, not ALL CAPS). Small
  all-caps allowed only for tiny eyebrow labels / tags with letter-spacing.
- **Active verbs, imperative CTAs.** Lead with the verb.
- **No emoji in product UI.** The mascot carries personality instead. (Marketing may use the mascot;
  emoji still avoided.)
- **Bilingual:** the brand is Polish-first for its market; this system ships English-labelled
  primitives for design work. Keep copy short so it survives PL⇄EN length shifts.

**CTA examples (approved):** Start a project · Let's talk (*Porozmawiajmy*) · See our work
(*Zobacz projekty*) · Request a consultation · Explore the solution · Get a quote (*Wyceń projekt*).

**Avoid:** generic "innovation", empty promises, over-corporate language, meme branding in core UI.

**Error messages** clearly explain three things: (1) what happened, (2) what the user can do next,
(3) whether any data was saved. Status is never conveyed by color alone — always icon + text.

---

## VISUAL FOUNDATIONS

**Color vibe.** Cool, high-contrast, technical. Dark-first heritage (deep navy backgrounds with
electric-blue accents) but the system ships balanced **light + dark** themes. Navy + blue are the UI
system; **beaver-brown + cream belong to the mascot / illustration only** — never core UI. Body text
is dark navy (`#061126`), **never pure black**. Signature accent: electric blue `#006AE9` (primary),
brightening to `#0289F8` (hover/CTA) and `#23A7FF` (focus/glow).

**Type.** Display/marketing = **Manrope** (600–800), UI/product/body = **Inter** (400–700),
code/data = **JetBrains Mono**. Strong concise headings, highly readable body. Avoid very tight
tracking and tiny gray text. (The PDF names *Sora* as an alternate display face — see caveats.)

**Backgrounds.** Flat brand surfaces, not busy. Light: cool off-white paper `#F8FAFF` + white cards.
Dark: layered navy (`#01091A` page → `#061126` cards → `#0B1B33` panels) — surfaces must differ, never
one flat black. **Restrained gradients** only (e.g. blue CTA gradient, a soft radial blue glow behind
a hero/mascot). No random gradients, no full-page neon.

**Glow.** A blue halo is a *deliberate* device — focus rings, a selected hero element, brand
highlights, limited promo. Not ambient everywhere. Focus = 2px ring + 4px soft halo
(`--dt-focus-halo`), visible on both themes.

**Borders.** Hairline, cool. Light `#D8E4F5`; dark `#1B3055`. Prefer **border + surface contrast over
heavy shadow**. Decorative borders are *not* placed on every element.

**Shadows / elevation.** Restrained scale (`--dt-shadow-xs…xl`). Soft, low-spread, navy-tinted. Dark
theme shadows stay subtle and lean on borders. No dramatic drop shadows.

**Radii.** Moderately rounded, controlled. Buttons + tags/status are **pills** (`999px`); inputs
`12px`; panels `16px`; cards `20px`; dialogs `24px`. **Not everything is a pill.**

**Cards** = surface fill + hairline border + `20px` radius + `xs/sm` shadow (elevate to `md` on
hover only when interactive). No colored-left-border accent cards; no glassmorphism-everywhere.

**Motion.** Purposeful, quick. fast 140ms / standard 200ms / emphasized 300ms; natural easing
(`--dt-ease-standard` = `cubic-bezier(.2,0,0,1)`). Fades + small slides/scales for overlays; no
bounce. Respects `prefers-reduced-motion` (durations collapse to 0).

**Hover / press.** Hover: primary brightens (`#006AE9`→`#0289F8`), neutral surfaces lift one step
(`--dt-surface-hover`). Press/active: darkens (`--dt-primary-active`) with a subtle inset feel; no
large shrink. Transitions use `--dt-duration-fast`.

**Transparency & blur.** Used sparingly — scrim behind dialogs/drawers, faint blue tints for status
surfaces in dark mode. Not a glassmorphism aesthetic.

**Imagery.** Cool-toned, crisp, technical (product screens, code, device mockups). The mascot is the
warm counterweight. Avoid warm stocky corporate photography.

**Layout.** Bootstrap 12-col grid; mobile-first. Compact mobile side padding → more on tablet →
controlled desktop max-width (`1320px`), with a narrow `720px` container for articles/forms and fluid
layouts for dashboards. Marketing sections breathe vertically (64–96px).

---

## ICONOGRAPHY

DTCode uses **PrimeIcons** — the icon set that ships with PrimeNG and is exactly the set embedded in
the source .fig ("Icons-Prime", ~242 glyphs). It is delivered here from the canonical **CDN**
(`primeicons@7`), which gives clean semantic class names (`pi pi-check`, `pi pi-arrow-right`,
`pi pi-user`, …) rather than the file's generically-named `Vector-*` exports. Icons are a **regular
weight, filled/solid line style**, sized to the type they sit beside (14–20px in UI, matching label
height), and colored via `currentColor` so they inherit text/brand color.

- **Delivery:** one stylesheet link — `<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/primeicons@7.0.0/primeicons.css">`, then `<i class="pi pi-check"></i>`. In Figma use the library's **Icons-Prime** set.
- **Emoji / Unicode:** not used as UI icons. The one exception is the checklist marker (`✓`) in the
  global list system. Personality comes from the mascot, not emoji.
- **Brand marks & mascot** are raster PNG assets in `assets/` (see logo table) — referenced verbatim,
  never redrawn as SVG.

*Substitution note:* PrimeIcons is used as-is (it is the source set, CDN-available). No third-party
icon library was substituted.

---

## PrimeNG token map (what to override in the preset / Figma)

When building the DTCode preset from Aura, these are the key **theme/preset token overrides** —
applied globally through the preset, not by restyling components one by one. Full values live in
`tokens/` and `skin/`.

| PrimeNG part | DTCode value |
| --- | --- |
| `primary` color scale | brand blue — `--dt-blue-*` (500 = `#006AE9`) |
| Button (filled / primary) | blue gradient `--dt-blue-500→600`, pill radius, `xs` shadow |
| Button (outlined / text) | `--dt-primary` on transparent, `--dt-primary-soft` hover |
| InputText / Textarea / Select | surface fill, `--dt-border-default`, 12px radius, focus halo |
| Checkbox / Radio / Switch | `--dt-primary` when checked/on; 2px focus halo |
| Card / Panel | `--dt-surface` + hairline border + 20px radius |
| Dialog / Drawer | 24px radius, `--dt-shadow-lg`, navy scrim |
| DataTable | `--dt-surface` rows, `--dt-border-subtle` lines, `--dt-surface-hover` row hover |
| Tag / Badge | pill, semantic soft backgrounds (`--dt-*-surface`) |
| Message / Toast | semantic surface + border + icon; never color-only |
| Focus ring (global) | `--dt-focus-halo` (2px blue + 4px soft) |
| Dark mode | scope under `.dt-dark`; layered navy surfaces, not flat black |

The community kit uses ad-hoc / typo'd family names (`Dropdown`, `Muti-Select`, `Overlay-Panel`,
`Placeholder`, `Calendar`, `Toggle-Button`, …). Use the correct PrimeNG vocabulary (`Select`,
`MultiSelect`, `Popover`, `Skeleton`, `DatePicker`, `ToggleButton`/`SelectButton`) — same components,
cleaner names.

## Caveats & open questions

- **Display font — Manrope vs Sora.** The uploaded `fonts.css` + `google-fonts-links.md` and the
  project brief specify **Manrope**; the brand PDF's typography page names **Sora**. This system uses
  **Manrope** (matching the ready-made font package). Swapping to Sora is a one-line change in
  `tokens/fonts.css` + `tokens/typography.css` — **tell me which you want.**
- The .fig's own type is **Urbanist** (community kit default) — deliberately *not* used; DTCode type
  comes from the brand package.
- **Vector logo/mascot:** only raster PNGs were provided. Production needs SVG/AI/EPS exports of the
  logo, wordmark and mascot. Please share vectors when available.

## Index / manifest

**Root**
- `styles.css` — global entry (import this). Only `@import` lines.
- `readme.md` — this guide. `SKILL.md` — Agent-Skills front-matter. `thumbnail.html` — homepage tile.
- `tokens/` — `colors.css`, `theme.css` (light+dark roles), `typography.css`, `spacing.css`, `radius.css`, `elevation.css`, `motion.css`, `fonts.css`, `base.css` (resets, links, list system, Bootstrap-compatible grid).
- `assets/` — logos (`logo_full_dark/light`, `logo_alpha_dark/light`, `dtcode_wordmark_light`), mascot (`mascot_full`, `mascot_avatar`), favicons/app icons.
- `skin/` — the concrete **DTCode-on-PrimeNG skin** as CSS (`forms`, `data`, `panel`, `overlay`, `navigation`, `foundations`): PrimeNG-shaped class names carrying DTCode's exact colors/radii/focus — the reference for what each component should look like.
- `guidelines/` — foundation specimen cards (Colors, Type, Spacing, Brand) shown on the Design System tab.

**PrimeNG components in scope.** Button · InputText · Textarea · Select · MultiSelect · Checkbox · RadioButton · ToggleSwitch · DatePicker · InputNumber · InputMask · Password · AutoComplete · FileUpload · Card · Panel · Accordion · Tabs · Dialog · Drawer · Tooltip · Popover · Toast · Message · ConfirmDialog · Menu · Menubar · PanelMenu · Breadcrumb · Steps · DataTable · TreeTable · Paginator · Tag · Badge · Avatar · ProgressBar · ProgressSpinner · Skeleton — all from PrimeNG, skinned with the DTCode preset. Map each to its `p-*` (`Select`→`p-select`, `Tabs`→`p-tabview`, `PanelMenu`→`p-panelmenu`, …).

**Developer / production notes.**
- UI stack = **Angular + PrimeNG**, layout on the **Bootstrap grid only**. **No Tailwind.**
- Build the theme with `definePreset(Aura, …)` overriding the tokens above; toggle dark via `darkModeSelector: '.dt-dark'`.
- Consume tokens as CSS custom properties (`var(--dt-*)`); never hard-code hex.
- Icons via PrimeIcons CDN (`pi pi-*`); in Figma use the library's Icons-Prime set.
- `skin/*.css` mirrors PrimeNG parts with DTCode's exact values — keep the preset in sync with it.

