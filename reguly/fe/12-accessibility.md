## FE · Accessibility

- Semantic HTML first. Use **`@angular/aria`** for complex patterns instead of hand-rolled ARIA. Manage focus / focus-trap in overlays; visible focus ring; keyboard navigation.
- Meet **WCAG AA** (contrast enforced at the semantic-token level, light + dark).
- **AXE runs in the unit tests** (`axe-core` + Vitest in jsdom), through the single helper `core/testing/expect-no-axe-violations.ts`. Every layout shell and every new page-level component has a spec that renders it via `TestBed` and audits it — that is the standard, not an extra.
  - **What the audit does NOT cover.** jsdom computes no layout and cannot rasterise colour, so some axe rules are **not executed at all** — axe delivers no verdict for them: they appear **neither under `passes` nor under `violations`**. Today that is **`color-contrast`** and **`aria-hidden-focus`**; a project whose AXE helper lists more such rules names them, with its replacement assertion, in its own exceptions. A green AXE test is therefore **not** proof of WCAG AA contrast.
    - **Do not rely on HOW this manifests — it differs per OS.** On Windows the rule lands under `incomplete`, on Linux (CI) under `inapplicable` — assert the effect, never the route.
  - **Contrast is measured elsewhere.** Contrast is measured in a real browser from resolved token values against the WCAG thresholds, per theme (e.g. on the project's design-system preview page). That check is the contrast gate; the unit test is the structural gate.
  - The helper **asserts the list of unexecuted rules** instead of silently ignoring it: a rule that jsdom stops executing fires the test and forces a decision. It also separates axe's genuine "needs human review" results from environment failures — those must be declared per spec, with justification.
  - **Browser-level a11y (Playwright + axe) is deliberately not built yet.** Overlays (dialog, popover, tooltip, toast, confirm) and every interaction-dependent state are outside today's coverage.
