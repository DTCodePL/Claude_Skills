---
name: ptextarea-signal-forms-incompatible
description: "PrimeNG pTextarea (and p-input controls) crash with Signal Forms [formField] — use a plain styled control"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f6560ab3-5ad3-4b2e-acfb-01854b928737
---

PrimeNG `pTextarea` (from `primeng/textarea`) throws at runtime when bound with Signal Forms `[formField]`: `TypeError: Cannot read properties of undefined (reading 'subscribe')` in `Textarea.onInit` — the directive expects an Angular `NgControl` (ngModel/formControl) to subscribe to, which `@angular/forms/signals` does not register. Build passes; the error only appears at runtime.

**Why:** PrimeNG form-control directives hook into `NgControl`/`NgModel` for filled/valid state. Signal Forms provides no NgControl, so the subscribe target is undefined.

**How to apply:** For Signal Forms fields, use a plain `<textarea>`/`<input>` styled with the repo's own token classes (border/focus/bg via `var(--p-*)`), not `pTextarea`/`pInputText`. This also matches the repo convention (custom `.uz-field`/`.ai-prompt__area` controls, never overriding `.p-*`). Reference impl: `logged/settings/components/ai-prompts-card/` (PBI #1159). Related: [[signal-forms-no-native-constraint-attrs]].
