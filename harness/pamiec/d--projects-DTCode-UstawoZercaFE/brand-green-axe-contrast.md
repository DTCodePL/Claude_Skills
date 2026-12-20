---
name: brand-green-axe-contrast
description: Brand green
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e221c095-3321-4b22-a996-1e0b0d356173
---

The app's primary brand color is green **#58a830** (`theme/palette.ts` primary.600; CTA buttons + links). White button text on it and green link text on white are ~2.97:1 — they **fail WCAG AA** and AXE flags `color-contrast` (serious) on those elements.

When this conflict surfaced during PBI #983 (register page), the user explicitly chose **"keep exactly #58a830"** over darkening it for AA. So AXE `color-contrast` on the brand CTA/links is a **known, accepted deviation**.

**Why:** brand fidelity to the Figma green wins over the AXE acceptance criterion here (product owner's call).

**How to apply:** On future auth/marketing pages reusing the green CTA/links, don't darken the green or re-raise the contrast question. The rest of the a11y audit should still pass; in automated AXE tests, scope out only the `color-contrast` rule for those brand elements (document why). Neutrals are slate (surface = Tailwind slate); error text uses red-600/700 which *does* meet AA. Related: [[primeng21-version-deviations]].
