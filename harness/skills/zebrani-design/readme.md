# Zebrani.pl — Design System

Reusable design system for **Zebrani.pl**, a B2B-first SaaS for building and running digital loyalty programmes based on **stamps** or **levels**. A business owner should be able to buy access, create an account, configure a programme and start using it in **about five minutes**; the configuration has to stay simple, friendly and understandable for people with no technical knowledge.

This project is a **design system only**. It deliberately does **not** contain a landing page, a dashboard or any finished application screen — see [Scope and boundaries](#scope-and-boundaries).

The public brand name is always written **`Zebrani.pl`**, with the `.pl`.

---

## Sources

Everything here traces to a source. Nothing was invented to fill a gap; unconfirmed items are flagged `PROPOSAL`, `MISSING SPEC`, `NEEDS VERIFY`, `LIBRARY GAP` or `BLOCKED`.

| Source | What it gave us | Access |
| --- | --- | --- |
| **`zebrani-aura-preset.ts`** (provided upload, since superseded and deleted) | The original colour source: four brand families with full `50–950` scales plus all 102 Aura semantic colour tokens. **It was never re-synced and was deleted from the docs repo on 2026-08-02** as a stale second source of truth. The live preset lives in `ZebraniFE/src/app/theme/`, and `assets/primeng/zebrani-aura-preset.ts.txt` is a generated verbatim copy of *that*. See [Relationship to the product code](#relationship-to-the-product-code). | no longer available |
| **`aura-3.0.0-color-tokens.json`** (provided upload) | Machine inventory of all **1718** Aura 3.0.0 colour tokens (242 primitive, 102 semantic, 1374 component), `sha256 dacb61274aa467e759f0ba4dd8854df5852ad3e2d014060e6f27bf9e3b6f96b8`. `tokens/primitive-aura.css` is generated from it. | provided |
| **The A1 logo package** (provided uploads) | 7 production SVGs, 54 PNG exports, multi-size favicon, machine manifest. The 7 SVGs, the two Cream-backed app icons, `favicon.ico` and the manifest are in `assets/logo/`; the remaining PNG exports were dropped to keep the folder inside the 200-file skill-upload limit — the SVGs scale to any size, and `logo-assets.json` lists every export the original package contains. | provided |
| **GitHub — [`DTCodePL/Dokumentacja`](https://github.com/DTCodePL/Dokumentacja)**, subtree `Zebrani/` | **The product spec, and the reason this system can be honest.** Vision, participants, programme models, visual-identity direction, the full UI-colour-system document, every interface document, cross-cutting requirements and the open-questions register. | private |
| **GitHub — [`DTCodePL/ZebraniFE`](https://github.com/DTCodePL/ZebraniFE)** | **The source of truth for token values**, in `src/app/theme/`, **and the place where components are actually looked at**, at `/design/komponenty`. It was empty when this package was first built, so the component inventory below was derived from PrimeNG + the interface documents; the tokens were re-synced from the code on 2026-08-02, and the React component layer was deleted the same day in favour of the live gallery. The remaining `.prompt.md` usage rules have **not** been re-verified line by line against shipped feature screens — there are none yet. | private |
| **GitHub — [`DTCodePL/ZebraniBE`](https://github.com/DTCodePL/ZebraniBE)** | Also empty. | private, empty |
| [Figma — Zebrani.pl](https://www.figma.com/design/ZvXQhQILd9smr1Q1Gnzn5F/Zebrani.pl?node-id=0-1) | Referenced by `PROD-IDENTYFIKACJA-WIZUALNA` as the working design file. **Not read while building this system** — no Figma access was available in this run. If you have access, read it before extending anything here. | not accessed |
| Azure DevOps — [Zebrani.pl](https://dev.azure.com/DTCode/Zebrani.pl) · QASphere — [ZEB](https://dtcode.eu1.qasphere.com/project/ZEB/overview) | Named in `Zebrani/README.md`. Not read. | not accessed |

> **Read the repositories yourself.** `DTCodePL/Dokumentacja` under `Zebrani/` is the normative source of truth for this product — statuses (`szkic`, `do-weryfikacji`, `zatwierdzony`, `wycofany`), business rules, processes and interface responsibilities all live there, and they change. Before you design anything against Zebrani.pl, read `Zebrani/README.md`, `Zebrani/SLOWNIK.md`, the parent `README.md` chain for whatever you are touching, and `Zebrani/kwestie-otwarte/` for what is still undecided. This design system captures the visual and component layer; it is not a substitute for that repository.

### Technical base

PrimeNG **22** with the **Aura** theme and `@primeuix/themes` **3.1.1** (its Aura file is identical to 3.0.0), at base font size `16px` (standard Aura, not `aura-compat`). Active Figma libraries for design work: `Primeng Design system (Zebrani)`, `PrimeIcons (Community)`, `ChartJS (…) (Community)`.

Registration in the Angular app:

```ts
providePrimeNG({
  theme: { preset: ZebraniAuraPreset, options: { darkModeSelector: ".app-dark", cssVariables: true } },
});
```

Change component colour **through design tokens**. No global `.p-*` overrides, no `::ng-deep`, no raw HEX scattered across components.

---

## Relationship to the product code

**The values shipping to users live in `ZebraniFE/src/app/theme/`. This package is a mirror of them, not their source.** When the two disagree, the code is right and this package is stale — fix the package, never the other way round. Seven files hold everything:

| File in `ZebraniFE/src/app/theme/` | What it owns |
| --- | --- |
| `palette.ts` | The four brand families, `50–950`. The only raw colour values in the product. |
| `semantic-colors.ts` | Brand primitives → Aura's semantic layer. Mirrored here as `tokens/semantic.css`. |
| `component-tokens.ts` | PrimeNG component-token overrides: button severities and label weight, Tag, Badge, Chip, Message, Toast, Tooltip and ProgressBar metrics. Mirrored in `styles/primeng-aura.css`. |
| `extended-tokens.ts` | Zebrani's own tokens added through `extend`, emitted as `--p-zebrani-*`. |
| `foundations.scss` | The `--zeb-*` aliases: typography scale, weights, tracking, motion, spacing, radius, button widths. |
| `panel-shell.scss` | The `--zeb-panel-*` colours of the logged-in panel menu and header. Not mirrored here; the values are in `AT-SYSTEM-KOLOROW-UI`, „Rewizja 2026-12-31”. |
| `overlay-motion.scss` | The `--zeb-overlay-*` durations and curves of dialogs and the bottom sheet. Not mirrored here; the timings are in `WP-NAKLADKI-MOBILE`, „Ruch”. |

The whole preset is also kept here verbatim as [`assets/primeng/zebrani-aura-preset.ts.txt`](assets/primeng/zebrani-aura-preset.ts.txt).

### Two prefixes, one set of values

This package predates the Angular app and has its own namespace, **`--z-*`**. The product uses **`--zeb-*`**. Neither is being renamed: the package is a standalone artefact shipped as a ZIP and an Agent Skill, and the product is production code with its own lint rules. Treat them as two names for the same value, and translate at the boundary.

Both prefixes sit *on top of* PrimeNG's `--p-*` layer, which is identical on both sides — inside a component, prefer `--p-*` and you need no translation at all.

| Family in this package | Equivalent in the product | Note |
| --- | --- | --- |
| `--z-font-sans` | `--zeb-font-ui` | Same Figtree stack. The product also aliases `--zeb-font-display` to it; there is no separate display face. |
| `--z-font-mono` | `--zeb-font-mono` | Code, token names, technical examples only. |
| `--z-font-size-base`, `--z-line-height-base` | — | Package-only; the product sets the `16px` base in `html`/`body`. |
| `--z-text-{xs…5xl}` | `--zeb-text-{xs…5xl}` | Same nine steps, same rem values. |
| `--z-leading-{xs…5xl}` | `--zeb-text-{xs…5xl}-lh` | Same nine line heights. Note the shape: the product suffixes `-lh` onto the size token instead of using a separate `leading` family. |
| `--z-weight-{regular,medium,semibold,bold}` | `--zeb-weight-{regular,medium,semibold,bold}` | Identical names after the prefix. |
| `--z-tracking-{tight,normal}` | `--zeb-tracking-{tight,normal}` | Identical names after the prefix. |
| `--z-ink`, `--z-cream`, `--z-wasabi`, `--z-jade` | — | Package-only named anchors over the `--p-zebrani-*` scales. The product reads the scale token or the semantic token directly. |
| `--z-icon-{sm,md,lg,xl}` | — | Package-only. The product takes icon sizing from PrimeNG. |
| — | `--zeb-surface`, `--zeb-surface-alt`, `--zeb-border`, `--zeb-text`, `--zeb-text-muted` | Product-only aliases over `--p-content-*` / `--p-text-*`. In this package use the `--p-*` tokens they point at. |
| — | `--zeb-primary`, `--zeb-primary-contrast` | Aliases of `--p-primary-color` / `--p-primary-contrast-color`. Wasabi as a **background**, Ink as its label. |
| — | `--zeb-accent-text` | Alias of `--p-zebrani-accent-text-color` (Jade). Links, focus accents, secondary actions **as text**. |
| — | `--zeb-primary-readable` | Alias of `--p-zebrani-readable-primary-color` (Wasabi 800 / 300). Wasabi in a text/outline role. Worst measured surface: 5.13:1 on `chrome` (light), 7.76:1 on a highlighted `raised` (dark). |
| — | `--zeb-scan-plate`, `--zeb-scan-plate-ink`, `--zeb-chart-share-fill` | Product-only aliases of `--p-zebrani-scan-plate-color` / `--p-zebrani-scan-plate-ink-color` and `--p-zebrani-chart-share-fill-color` (the QR scan plate and the owner dashboard bars). In this package use the `--p-*` tokens they point at. |
| — | `--zeb-duration-*`, `--zeb-ease-*`, `--zeb-space-*`, `--zeb-radius` | Product-only. This package uses Aura's `--p-transition-duration` and the Aura radius tokens in `tokens/aura-base.css`. |
| `--zeb-button-width-{search,value,default,main}` | `--zeb-button-width-{search,value,default,main}` | Button widths 80, 120, 144 and 200px. Declared under the product names in `styles/primeng-aura.css`, for mocks. |

**Last synchronised with `ZebraniFE/src/app/theme/`: 2026-12-31.** Anything added to the theme after that date is not reflected here until someone re-runs the comparison.

---

## Product context

| Participant | Identity | Surface |
| --- | --- | --- |
| **Klient końcowy** | Account (e-mail + password). Every account is a client by default. | Group **„Moje karty"** — Karty |
| **Właściciel** | Account; the owner role is added *by buying a subscription* — either with a new registration or on top of an existing client account. | Group **„Mój biznes"** — Dashboard, Ustawienia, Sprzedawcy |
| **Sprzedawca** | **No account, no registration.** A staff record granted by an owner; signs in with phone number + a system-generated 4-digit PIN. The seller does not set or change it. The same person can be a client *and* a seller, on the same phone number, in several programmes. | A **completely separate** operational interface |
| **Administrator systemu** | Account created through ordinary client registration; the admin role is granted only at database level, never through the UI. | Group **„Administracja"** — Dashboard, Użytkownicy |

One account can hold several roles at once. Sign-in is **one shared screen**: an e-mail in the first field leads to the account password, a phone number leads to the staff PIN. The user never picks a role or a shop.

Two programme models, one per programme: **stamps** (collect toward a reward) and **levels** (card level determines benefits). Cards may additionally live in Apple Wallet / Google Wallet — an optional fast-access channel, never a replacement for the app. Price depends **only** on the billing period (monthly or annual); there is no per-seat or per-volume metric.

---

## Scope and boundaries

**In scope:** colour primitives and semantic aliases, the Figtree typography contract, Light/Dark from one token source, accessibility rules, the PrimeNG/PrimeIcons/Chart.js library map, responsive control frames, layout usage contracts, and an audit of every exception.

**Deliberately out of scope — do not add it here:**

- Landing page, dashboard or any complete application screen.
- Layout components. They will be delivered later; until then a screen that needs one is `BLOCKED — MISSING LAYOUT COMPONENT`.
- Zebra drawings. Where the zebra stands is decided (see [Imagery](#imagery)), but the files live in the product and this package ships none. The drawings of the empty panel pages are product files too. New poses, further illustrations and decorative "zebra stripes" stay out: the mascot system is open. The functional stripes of the page-loading state are not decoration (see [Motion](#motion)).
- Prices, marketing copy, FAQ answers, company details. All open questions.
- New PrimeNG-like base components. Target: **0**.

### The five system pages

| Page | What it is |
| --- | --- |
| [`guidelines/00-foundations.html`](guidelines/00-foundations.html) | Primitive + semantic colour, Light/Dark with a live toggle, mandatory rules, contrast reference |
| [`guidelines/01-library-map.html`](guidelines/01-library-map.html) | Every element mapped to its **source library** — 32 PrimeNG components, PrimeIcons, Chart.js. (32 components, 31 rule files: `Avatar` and `AvatarGroup` share one.) |
| [`guidelines/02-responsive-playground.html`](guidelines/02-responsive-playground.html) | Control frames `1280×720` and `360×530` — the same composition at both widths, no product screens |
| [`guidelines/03-layout-contracts.html`](guidelines/03-layout-contracts.html) | Usage rules for the future layout components, without recreating them |
| [`guidelines/99-audit.html`](guidelines/99-audit.html) | Counts, the one medium-level exception, library gaps, all `PROPOSAL` and `MISSING SPEC` items, final checklist |

---

## CONTENT FUNDAMENTALS

**Language is Polish.** Product and UI copy is Polish; multilingual support is planned but the list of languages is undecided. Language names in the chooser are **autonyms** — `Polski`, `English`, `Deutsch` — independent of the active page language. (Those three are examples in the spec, not an approved list.)

**Sentence case, never Title Case, never ALL CAPS.** Approved strings: `Moje karty`, `Mój biznes`, `Administracja`, `Zacznij teraz`, `Zaloguj`, `Strona główna`, `Cennik`, `Ustawienia cookies`, `Umów rozmowę`, `Regulamin`, `Polityka prywatności`, `Polityka cookies`, `O nas`, `Kontakt`. Only `FAQ` is uppercase, because it is an abbreviation. A menu group heading is sentence case too. Small caps / uppercase is reserved for micro-labels in specimens — never for body copy, button labels or menu headings.

**Address the user in second person, implicitly.** The observable UI strings are imperative or nominal, not first person and not chatty: `Zacznij teraz`, `Zaloguj`, `Akceptuję regulamin` (the user's own voice on a consent), `Umów rozmowę`. There is no "we" in the interface. DTCode appears once, as the copyright line in the public footer: `© {rok} DTCode · Wszelkie prawa zastrzeżone`.

**No emoji. Ever.** Not in UI, not in marketing copy, not as an icon substitute. Icons come from PrimeIcons.

**Nouns for objects, verbs for actions.** A menu entry is a noun (`Karty`, `Sprzedawcy`, `Ustawienia`). A button is a verb (`Dodaj sprzedawcę`, `Wyślij prośbę`, `Odbierz dostęp`). The header shows the name of the currently open sub-page — a noun.

**Describe consequences, not mechanisms.** The spec is explicit about this for one flow and it generalises: revoking a seller's access is stated *by its effect* — "the seller loses access on all of their devices in this shop, and their existing statistics remain" — not as "record deactivated". Prefer `Sprzedawca straci dostęp na wszystkich swoich urządzeniach w tym sklepie.` over `Dezaktywacja rekordu personelu.`

**Error copy is specific but never leaks.** Two hard rules from the spec:

- The staff sign-in failure message **must not** distinguish an unknown phone number from a wrong PIN. One message for both.
- The lockout after repeated failures gets its **own separate message, stating how long it lasts**. The thresholds and durations are owned by the PIN policy, `WP-FORMAT-PINU-PERSONELU` — do not restate them in copy or in a design.

The system generates PINs and silently rejects a candidate that would collide with another active record for the same phone number. There is no seller-facing PIN-setting form and no collision message to design.

**Say the number, don't just draw it.** A progress bar is never the value on its own: write `7 z 10 pieczątek` next to it. A chart always repeats its key figures as text.

**Never invent a value.** Company details, NIP, REGON, address, phone and e-mail come from one shared source — the spec explicitly refuses to write unknown values in. Prices are undecided; the only fixed statement is that the annual subscription is cheaper than twelve monthly payments. If you need a number you do not have, write `MISSING SPEC`, not a plausible figure.

**Tone.** Plain, calm, concrete, non-technical. The promise is five minutes to a working loyalty programme, so the copy should never make the reader feel they need to understand a system. Avoid SaaS puffery ("revolutionise", "AI-powered", "seamless"), avoid exclamation marks, avoid explaining the software's internals. Domain words are fixed by `SLOWNIK.md` — `pieczątka`, `karta programu`, `poziom karty`, `nagroda`, `korzyść`, `sprzedawca`, `właściciel`, `klient końcowy`, `abonament miesięczny` / `roczny` — use them exactly; do not coin synonyms.

---

## VISUAL FOUNDATIONS

### The four colours

The brand runs on four families — **Ink**, **Cream**, **Wasabi**, **Jade** — each with a full `50–950` scale. In one line each: Ink is text and the dark surface, Cream is the light surface, Wasabi is the CTA accent, Jade is secondary actions and links. Functional state colours (`success`, `info`, `warn`, `danger`, `help`) stay on Aura's own palettes and are independent of the brand, so a status never changes meaning with marketing context.

**The normative role table, the approved HEX values and the contrast rules live in `AT-SYSTEM-KOLOROW-UI`** (`Zebrani/architektura-techniczna/system-kolorow-ui.md`). **The values actually shipping are in `ZebraniFE/src/app/theme/palette.ts` + `semantic-colors.ts`.** This package mirrors both into `tokens/primitive-zebrani.css` and `tokens/semantic.css` — read those for the numbers, and see [Relationship to the product code](#relationship-to-the-product-code) for how the two prefixes line up.

Four rules that constrain layouts and are easy to break by accident, so they are repeated here as guardrails rather than as the rule of record:

- Wasabi is a **background** colour with **Ink** text on it. White on Wasabi is forbidden, and Wasabi as *text* on a light surface is unreadable — the text/outline accent is Jade, or the readable Wasabi step, never `primary.color`.
- Wasabi is an accent occupying a small part of the screen, marking the single most important action. Flooding it destroys hierarchy.
- **Jade is not `success`.** It is brand hierarchy.
- Colour is never the only carrier of an error, a success or a selection. Text, an icon or another signal comes with it.

### Colours of the new screens

Besides the four families, `palette.ts` holds `zebraniTint`: single shades outside the scales, mirrored as `--p-zebrani-tint-*`. The `extend` layer in `tokens/semantic.css` names them by role, each with a light and a dark value:

| Role | Tokens (`--p-zebrani-*`) |
| --- | --- |
| Surfaces | `surface-divider-color`, `surface-muted-color` |
| Ticket | `ticket-background-color`, `ticket-wave-near-color`, `ticket-wave-far-color`, `ticket-perforation-color`, `ticket-empty-stamp-color`, `ticket-secondary-text-color`, `ticket-accent-color`, `ticket-danger-text-color`, `ticket-past-background-color` |
| Avatars | `avatar-lime-color`, `avatar-sand-color`, `avatar-honey-color` |
| Customer card | `customer-card-background-color`, `customer-card-wave-low-color`, `level-track-color`, `program-mark-border-color` |
| Charts | `chart-strong-color`, `chart-weak-color`, `chart-peak-color` |
| Shadow colours | `shadow-card-near-color`, `shadow-card-far-color`, `shadow-ticket-color`, `shadow-dialog-near-color`, `shadow-dialog-far-color` |

The customer card colours, `level-track-color` and `program-mark-border-color` are not used by any product screen yet; the owner's lists and the owner dashboard use the rest. `/design/kolory` shows them all. They have no `--zeb-*` alias.

### Type

**Figtree is the approved and only text family**, self-hosted from the supplied normal and italic variable WOFF2 files. Components inherit it through `--z-font-sans` in this package (`--zeb-font-ui` in the product); never override the family locally and never load it from an external CDN. There is no second display family, and the logo's letters are **outlines** in the SVG files — never re-typeset `Zebrani.pl` from a font.

**The scale, the line heights, the weights and the tracking rule are normative in `PROD-TYPOGRAFIA`** (`Zebrani/produkt/typografia.md`), decided in `DEC-TYPOGRAFIA-FIGTREE`. The token mirror of that scale is [`tokens/typography.css`](tokens/typography.css); the specimen is [`guidelines/type-scale.card.html`](guidelines/type-scale.card.html). Do not add an intermediate size here — change `PROD-TYPOGRAFIA` first.

The smallest text in the app is **14/20px**, so `xs` and `sm` carry the same value; this covers the error under a field, hints, small captions, status tags, badges, tooltips and the version number. The only exceptions are the lettering on the loyalty-card artwork and on the printed QR codes. Button labels and field labels are **600**; 500 stays for standalone links and emphasis.

Polish is a release requirement. Both styles must render `ĄĆĘŁŃÓŚŹŻ ąćęłńóśźż` and the reference sentence `Zażółć gęślą jaźń. Właściciel konfiguruje program, a sprzedawca nalicza 7 z 10 pieczątek.` without falling back to another font.

### Surfaces, borders, radii, cards

Radii are Aura's scale, mirrored in [`tokens/aura-base.css`](tokens/aura-base.css). Buttons and fields have **12px** corners (`xl`, set by the preset), the same step as cards and the modal; panels, messages, toasts, tooltips and dropdown overlays stay at `md` (6px); the sheet that slides up from the bottom has **24px** top corners; the logged-in panel uses 24px for menu items and phone drawers, 20px for header popovers and 16px for „Skanuj kod” in the menu; pills are for `rounded` buttons, rounded Tags, Chips and Badges. Read the values from the token file rather than from prose.

**Button sizes.** Four widths: 80px (search), 120px (with a value), 144px (ordinary) and 200px (main), as `--zeb-button-width-*`. A button with only an icon is at least **48×48px** (class `zeb-icon-button`) and shows its name in a tooltip.

A **card** is: `--p-content-background`, a **1px** `--p-content-border-color` border, the card radius, and one very soft shadow. That is all. No coloured left border, no gradient fill, no heavy drop shadow, no double border. A **panel** is the flatter, squarer sibling: content radius (`md`), no shadow, a header rule.

### Shadows

Every shadow is tinted with **Ink** — never neutral black. This is one of the preset's deliberate departures from stock Aura. Four shadows exist, one per elevation: `formField`, `overlay.select`, `overlay.popover`, `overlay.modal`, rising in blur and opacity in that order. Take the exact values from `--p-form-field-shadow` and `--p-overlay-*-shadow` in [`tokens/semantic.css`](tokens/semantic.css); do not hand-write a fifth shadow. The `--p-zebrani-shadow-*-color` tokens are shadow colours for the screens to come, not extra elevations.

### Transparency and blur

Used sparingly and only where Aura uses it. The modal **mask** is Ink at 45% (light) / 72% (dark). `highlight` in dark mode is `color-mix(in srgb, {zebraniWasabi.300}, transparent 82%)`. Soft tag/message tints are `color-mix(… transparent 84–92%)` over the surface. Toast is opaque: no backdrop blur and a solid fill (step 50 of its family in light, 16% of step 500 mixed into Ink 800 in dark). There is **no** frosted-glass panel, no translucent sidebar, no blurred hero.

### Backgrounds

Flat Cream. **No** background images, no full-bleed photography, no repeating patterns, no textures, no gradients, no noise. Depth comes from a 1px border and a soft Ink shadow, not from a gradient. If a background must carry a logo, use a variant with readable contrast or a controlled surface beneath it. The one exception to "no repeating patterns" is the page-loading state (see [Motion](#motion)).

### Motion

One duration for everything: `--p-transition-duration: 0.2s`, with the browser default `ease`. Aura defines no custom curve, so this system does not invent one. Transitions apply to `background`, `color`, `border-color`, `box-shadow` and `outline-color`. **No** bounce, no spring, no scroll-triggered reveals, no animated content entrances. The only continuous animations are Aura's own: the button spinner, the indeterminate progress sweep, the skeleton pulse.

**Exception — the stamp.** A stamp may bounce wherever a stamp appears: on the customer card when a new stamp is pressed (`--zeb-ease-stamp`, a slight overshoot to about 1.08, plus a short ink ring), and when a phone number is confirmed with the SMS code. The confirmation also follows [DEC-PIECZATKA-PRZY-POTWIERDZENIU-NUMERU](../decyzje/2026-12-27-pieczatka-przy-potwierdzeniu-numeru.md): the digits gather to the centre, the stamp drops and bounces once, all within one second of the server response; a wrong code shakes the cells once. With reduced motion the end state appears without movement. No confetti, glass or screen shake.

**Exception — the new owner screens.** Lists, tickets and the owner dashboard follow the "Ruch" section of their own screen document: an entrance of rows, stamps pressed the first time they come into view, rolling numbers. With reduced motion the end state appears at once.

**Exception — the logged-in panel menu and header.** The side menu, the header, the drawers on a phone and the entrance of a newly opened page have their own motion and timing: for example the selection pill travels to the new item, labels unfold from under their icons, cards unroll one after another, and an item gives slightly when pressed. The rules and the current motion version live only in the section „Oddzielenie i ruch” of [UI-LAYOUT-ZALOGOWANY](../interfejsy/layout/zalogowany/README.md). In every version nothing shows through, nothing loops, a click during motion works at once, and with reduced motion the end state appears at once. The page-loading state below is not part of this menu motion.

**Exception — page loading.** A slow page change shows moving zebra stripes across the window and a ticket with the page name on a striped background that lets the previous page show through. The stripes loop only while waiting; with reduced motion the stripes and the ticket stand still. The rules live only in [WP-WCZYTYWANIE-STRONY](../wymagania-przekrojowe/wczytywanie-strony.md).

**Exception — dialogs and the bottom sheet.** Dialogs, the bottom sheet and confirmation questions have their own motion across the app: on a wide screen a window grows from the clicked row or button (or from the centre when there is none) and folds back into that place, on a narrow screen the sheet slides up from the bottom edge and back down. The rules and timings live only in the section „Ruch” of [WP-NAKLADKI-MOBILE](../wymagania-przekrojowe/nakladki-na-waskim-ekranie.md). The menu and account drawers and the owner's first-steps wizard are not covered.

### Interaction states

Behaviour, not values — the values are tokens, and the tokens are in `tokens/semantic.css`.

| State | Behaviour |
| --- | --- |
| **hover** | A step *further from* the page background, never opacity. Outlined and text buttons gain a `color-mix(… transparent 92%)` wash of their own colour. A field's border turns **Jade**. |
| **active / press** | One step further again. **No** scale, no translate, no shrink. The logged-in panel menu and header, with the account menu, are the exception, see Motion. |
| **focus** | `outline` + `box-shadow` from the `focusRing` tokens, always visible; `outline:none` without a replacement is forbidden. The ring is **Jade**, not Wasabi — it has to clear 3:1 against the surface and Wasabi does not. A focused field also switches its border to Jade. |
| **selected** | Soft Wasabi `highlight.background` **plus** a check icon. |
| **disabled** | `--p-disabled-opacity`, pointer events off. Fields instead take `--p-form-field-disabled-background` at full opacity. |
| **invalid** | Red border **plus** a `<Message severity="error">`. Never the border alone. |

### Layout

Content sits in the **body slot of a layout component** — nothing else. Layouts are not yet delivered, so no fixed header, sidebar or footer geometry is defined here. What *is* fixed: the authenticated layout has **no footer**; roles change which left-menu groups are visible and whether the header shows „Skanuj kod” and „Dokończ konfigurację”. The sizes of the menu and the header are in [UI-LAYOUT-ZALOGOWANY](../interfejsy/layout/zalogowany/README.md).

Target viewports `1280×720` and `360×530`. One component with described responsive behaviour, never two independent designs. Below 640px multi-column compositions become single-column, the toolbar stacks, the menubar collapses behind a hamburger, and a fixed-width element (table, chart, QR code) gets its own scrolling container so the page itself never scrolls horizontally.

### Imagery

This package ships the logo package and the official palette board (`assets/brand/paleta-zebrani.svg`). No stock photography, no illustration style. Where a product screen would show a photo, leave the slot empty and flag it.

**The zebra** stands on empty and end screens ([DEC-WSPOLNY-WYGLAD](../decyzje/2026-12-29-wspolny-wyglad.md)), using the drawings that already exist in the product (`ZebraniFE/public/brand/`): one zebra pointing right on a ticket, next to a drawing of what the page will hold, on an empty panel page (`zeb-empty-state`), one pointing zebra next to the success badge on an end screen (`zeb-completion-mark`). It is decoration — screen readers skip it — never appears next to an error, and on a phone it must not push the main button below the first screen. The style of the mascot and new poses are still open: do not draw them.

---

## ICONOGRAPHY

**One set: PrimeIcons.** It is the icon font that ships with PrimeNG, loaded at version `8.0.0` from its published package via `tokens/icons.css` — it is a *font*, so it is loaded as a font rather than copied glyph by glyph. This is the same set the Angular app uses (`primeicons@^8.0.0`); bumping the app's dependency must bump `tokens/icons.css` in the same change. Icons are the only asset this package still fetches from a CDN — an open decision recorded in the header of `tokens/icons.css`, not a settled rule.

```html
<!-- decorative -->
<i class="pi pi-check" aria-hidden="true"></i>

<!-- meaningful: needs its own accessible name -->
<i class="pi pi-qrcode" role="img" aria-label="Kod QR"></i>
```

- **No emoji**, in any context.
- **No unicode characters as icons** (no `→`, `✓`, `★`).
- **No second icon set**, no Lucide, no Heroicons, no Material.
- **Never redraw a PrimeIcon** as inline SVG, and never trace one.
- **No custom SVG icons at all.** A glyph PrimeIcons does not have is a `LIBRARY GAP` recorded in `guidelines/99-audit.html`, not a licence to draw.
- Sizes come from tokens: `--z-icon-sm .875rem`, `md 1rem`, `lg 1.25rem`, `xl 1.5rem`. Aura's own icon size is `1rem`.
- Decorative icons are `aria-hidden`. An icon that carries meaning on its own gets an accessible name.
- Icons inside fields are Jade (`--p-form-field-icon-color`); icons in menus follow `--p-navigation-item-icon-color`, except the logged-in panel menu and header, where they are Jade and the icon of the open page takes the text colour.

The **logo** is not iconography: it is a fixed set of seven production SVGs in `assets/logo/`, used in the product through the `BrandLogo` component (`zeb-brand-logo`). `zebrani-symbol-*` is the small-UI variant, minimum `16×16`; the full lock-up has a `24px` minimum. Only the app icons and the favicon carry a fixed Cream background — every other PNG is transparent.

The reference glyph set this system uses: `home · id-card · qrcode · gift · users · user-edit · cog · sliders-h · chart-bar · gauge · key · mobile · wallet · credit-card · check-circle · times-circle · exclamation-triangle · info-circle · clock · ban · globe · sign-out · plus · search · chevron-down · chevron-up · ellipsis-h · eye · eye-slash · phone · envelope · spinner · times · bars · check · arrow-right`.

---

## Index

### Root

| Path | What it is |
| --- | --- |
| `styles.css` | The one file consumers link. `@import` lines only. |
| `thumbnail.html` | Project tile. |
| `readme.md` | This file. |
| `SKILL.md` | Agent-Skill front matter, for use in Claude Code. |
| `github.md` | Source-repository association and sync receipt. |

### `tokens/`

`primitive-aura.css` (242 Aura colour tokens, generated) · `primitive-zebrani.css` (44 brand-scale tokens, 27 single `--p-zebrani-tint-*` shades + named anchors) · `semantic.css` (all 106 semantic aliases — Aura's 102 colour tokens, the product's `content.raisedBackground` and `content.chromeBackground`, and the form-field radius and small-field text size — and the 42 `--p-zebrani-*` extend tokens, as counted in the generated file's header, `:root` + `.app-dark`) · `aura-base.css` (radii, motion, form metrics — `NEEDS VERIFY`) · `typography.css` (local Figtree, base 16px, the nine size/line-height steps, weights, tracking) · `icons.css` (PrimeIcons)

### `styles/`

`primeng-aura.css` — the PrimeNG **class mirror**: `.p-button`, `.p-inputtext`, `.p-select`, `.p-datatable` and the rest, with Aura metrics and Zebrani tokens. This is how a plain static HTML mock looks like the real app without pulling in a framework — it is the whole component offer of this package, and it replaced the former React layer. Read the header comment before touching it.

### `components/` — 34 usage rules, no implementation

**To look at a component, open `/design/komponenty` in the running app.** That gallery renders real PrimeNG 22 against the real Zebrani preset, in both themes — it is the only honest preview, and it is what catches a token regression. This package does not ship a second implementation.

What lives here is one `<Name>.prompt.md` per component: what the component is for in Zebrani, the approved Angular usage, and the brand rules that constrain it.

| Directory | Rules |
| --- | --- |
| `forms/` | `Button` `InputText` `Password` `Textarea` `InputNumber` `Select` `Checkbox` `RadioButton` `ToggleSwitch` `InputOtp` `IconField` `FloatLabel` `Message` |
| `data/` | `DataTable` `Tag` `Badge` `Chip` `Avatar` `ProgressBar` `Skeleton` |
| `panel/` | `Card` `Panel` `Divider` `Toolbar` `Accordion` `Tabs` `Dialog` |
| `menu/` | `Menu` `Menubar` |
| `feedback/` | `Toast` `Tooltip` |
| `brand/` | `Logo` `Icon` |
| `chart/` | `Chart` |

Thirty-one of these name a PrimeNG component directly. Three are not PrimeNG components at all and are documented as rules for using something else:

- `Logo` — the brand mark. In the product it is the `BrandLogo` component (`zeb-brand-logo`); PrimeNG cannot have an equivalent.
- `Icon` — PrimeIcons. There is nothing to import: it is a font, used as `<i class="pi pi-*">`. The rule exists to force one icon source and to keep the decorative/meaningful distinction explicit.
- `Chart` — Chart.js 4.6 behind one thin project component (PrimeNG `p-chart` is deprecated in PrimeNG 22), plus the rule that axis/grid/legend colours are read from live tokens so charts follow Light/Dark.

The target of **`0` own base components** is unchanged, and now it is structurally true: there is no component code in this package to drift.

### `guidelines/`

The five system pages listed above, plus 28 specimen cards covering Colors, Type, Spacing, Brand and Accessibility. They are plain HTML over `styles.css` — no framework, no CDN script.

### `assets/`

`logo/` — 7 production SVGs, the two Cream-backed app icons, `favicon.ico`, `zebrani-logo-warianty.svg` comparison board, `logo-assets.json` manifest, and the original logo-package README · `brand/` — `paleta-zebrani.svg` / `.png`, the official palette board from the docs repo · `primeng/` — `zebrani-aura-preset.ts.txt` (verbatim; rename to `.ts` to drop into an Angular app) and the full Aura colour inventory in `.json` + `.md` · `fonts/` — self-hosted Figtree normal/italic variable WOFF2 files, licence and Polish release test.

---

## Packaging as an Agent Skill

The skill upload accepts at most **200 files**. This tree currently holds **103** outside the ZIP, with plenty of headroom: the redundant `uploads/` mirror, the raster logo exports (the SVGs scale) and the human-readable duplicate of the Aura colour inventory were removed early, and the React component layer was removed on 2026-08-02. If you add files, keep an eye on the count — `SKILL.md` plus this tree must stay under 200.

## Status of the sources themselves

Two things this system is built on are **`do-weryfikacji`** — a complete proposal awaiting a human decision, not yet binding:

- the **UI colour system** (`AT-SYSTEM-KOLOROW-UI`), and
- the **A1 logo production package** (final curves and exports).

Values were taken 1:1 from both, but the business owner has not signed either off. If they change, `tokens/primitive-zebrani.css`, `tokens/semantic.css` and `assets/logo/` change with them — and contrast must be re-checked in both modes.
