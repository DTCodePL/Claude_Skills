---
name: project-component-style-budget
description: angular.json enforces a 6kB warn / 8kB error anyComponentStyle budget; heavy landing-page components are split into child components rather than raising the budget
metadata: 
  node_type: memory
  type: project
  originSessionId: 8484d66c-a5c0-4624-adc4-8bc6414301cd
---

`angular.json` sets `anyComponentStyle` budget: `maximumWarning: 6kB`, `maximumError: 8kB` (1024-based kB). Component SCSS that exceeds 8kB **fails the build**.

When a landing-page section's stylesheet grows past budget, the established fix (confirmed by the user 2026-06-04) is to **extract cohesive sub-components**, not raise the budget. The `pricing/` section is the reference pattern: `pricing` (header + IntersectionObserver visibility only) → `promo-banner`, `pricing-calculator`, `pricing-risk-bars` children, each with its own `.scss` counted against a separate budget.

**Why:** keeps each component single-responsibility and under budget without masking future bloat in other components (raising the global warn budget would).

**How to apply:** measure compressed SCSS with `npx sass --load-path=src/scss --style=compressed <file>` (matches Angular's reported budget size almost to the byte). Other size tricks used: declare `font-family: $font-sans` once on `:host`/root (buttons inherit it via global Bootstrap Reboot `button { font-family: inherit }`) instead of per-element; drop redundant `font-weight: 400`; remove unused keyframes. Related: [[project_tacho_ping]].
