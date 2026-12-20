## FE · Responsive (mobile-first)

- **Build all page/section responsiveness on the Bootstrap grid** (`.container`/`.container-fluid`, `.row`, `.col-*`, `.col-{sm,md,lg,xl,xxl}-*`, `.g-*` gutters, offsets); do **not** hand-roll CSS Grid/media-query column layouts.
- **Only the Bootstrap _grid_ is allowed:** single vendored file `src/vendor/bootstrap-grid.min.css` (grid + flex/spacing utilities only) wired via `angular.json` `styles`. **Never** install `bootstrap` npm package or import Bootstrap components/reboot/JS/other CSS. Match Bootstrap breakpoints (`sm 576 / md 768 / lg 992 / xl 1200 / xxl 1400`) in component SCSS variables.
- Data-heavy views use **desktop table ↔ mobile cards** fed by **one** signal/computed stream (no duplicated logic; switched via grid/container queries), with touch-friendly targets.
  - **Exception — card list on every width:** allowed only for data sets the domain bounds to a handful of records (no table/pagination), explicitly declared in the view's product docs with the expected record count. Unbounded views must not use cards on desktop.
- **Below `sm`, a modal overlay is a bottom sheet — never a centred dialog or full-screen**: bottom-anchored modal sheet, rounded top corners, square bottom, visible, centred top **grabber**, and **dimmed strip of underlying view visible above**. Sole exception: content genuinely needing the full surface (e.g. code-scanner camera preview), with its own decision.
  - Long content scrolls **inside** the sheet; header and actions stay pinned.
  - Declare supported detents (`large` ≈ almost full height, `medium` ≈ half) and initial detent (one detent allowed).
  - Dismissible **three ways** (dragging grabber down, tapping scrim, close control) with full dialog semantics (modality, focus trap, accessible name, focus returned to opener).
  - Desktop and mobile share copy and behaviour; only presentation switches at the breakpoint.
