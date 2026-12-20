---
name: fe-mandatory-three-file-split
description: "Every Angular component must be split into separate .ts + .html + .scss files — no inline templates/styles, even for tiny components"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4dbde1d6-ea14-4703-a6be-93152edc738c
---

Every FE (Angular) component MUST be authored as **three separate files**: `.ts` (with `templateUrl`
+ `styleUrl`), `.html`, and `.scss`. **No inline `template:` / `styles:`**, even for small/trivial
components.

**Why:** The user enforces this explicitly. It overrides the literal CLAUDE.md line "Prefer inline
templates for small components" — that guidance does NOT apply here.

**How to apply:** When creating or refactoring any component, always emit the trio of files with
relative paths from the component TS. Never collapse a small presentational component into an inline
template. Applies to page components and presentational sub-components alike.
