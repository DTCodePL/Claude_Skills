---
name: figma-rejected-ideas-page
description: Figma mock for the new Odrzucone pomysły (rejected ideas) page + Layout/Logged variant
metadata: 
  node_type: memory
  type: project
  originSessionId: 4dbde1d6-ea14-4703-a6be-93152edc738c
---

DONE (2026-07-08): Figma mock for the new **Odrzucone pomysły** (rejected ideas) page.

- **Layout/Logged component set (node 56:189)**: added a `Item / Odrzucone` nav entry (PrimeIcons
  `times-circle` ⊗, imported from the subscribed "Primeng Design system (Community)" library) to ALL
  variants, between „Obiecujące pomysły" and „Ustawienia". Added new **desktop variant `Page=Odrzucone`**
  (set 65:291) and **mobile `Page=Odrzucone, Drawer=Closed`** (set 67:629). Active-state styling: frame
  fill var 61:177 (green), text white Semi Bold, icon vectors white; inactive: text var 61:180 Medium,
  icon vectors var 61:179. Gotcha hit: cloning the active `Item / Dashboard` in the Dashboard variant
  produced a wrongly-green Odrzucone item — fix by cloning an inactive item or resetting state.
- **Page `Logged/RejectedIdeas` (node 425:434)**: 4 frames, cloned+adapted from `Logged/PromisingIdeas`
  (90:991): Desktop/Lista, Desktop/Szczegóły(panel), Mobile/Lista, Mobile/Szczegóły. Adaptations vs
  promising: toolbar segmented→search+„Sortuj: Data odrzucenia"; rows lost drag-handle/priority;
  details drawer gained „Odrzucono przez… X temu" line, analysis chips (OPUS / external MD), and a
  re-review footer with **„Cofnij odrzucenie" (secondary) + „Przenieś do obiecujących" (green)**.
  Comments reuse the promising panel's Notatki + composer. Per user feedback the drawer also renders a
  **read-only preview of the saved external-analysis Markdown** (section „ANALIZA ZEWNĘTRZNA [MD]"), not
  just a status chip — FE must reuse `idea-external-analysis` in preview mode. Also required (per user):
  a **„Pełny ekran" button + full-screen dialog** rendering the saved MD (separate frame „Modal / Analiza
  zewnętrzna (pełny ekran)" on page 425:434), and an **empty-state frame** („…Szczegóły — brak analizy
  zewnętrznej") showing the „Brak zapisanej analizy zewnętrznej" placeholder when none exists.
- Mobile promising/rejected frames do NOT use the Layout/Logged mobile component (plain Topbar+Content).

Related: [[figma-reuse-layout-component]], [[ux-changes-update-figma]]. Implementation plan (FE+BE):
C:\Users\Damian\.claude\plans\nale-y-zaprojektowa-prac-nad-snoopy-willow.md
