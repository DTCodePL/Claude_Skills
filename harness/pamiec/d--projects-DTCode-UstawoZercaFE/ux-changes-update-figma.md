---
name: ux-changes-update-figma
description: Any UX/UI change made in code must be mirrored back into the Figma design
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 06cd8a33-c102-4fb5-9f9d-b6e80e14c34c
---

When you change UX/UI in code (new buttons, colors, hover states, layout, copy affordances, etc.), you MUST update the corresponding Figma design so Figma stays the source of truth. Figma and code must not diverge.

**Why:** User said "Pamiętaj, zmiany UX = aktualizacja w Figma." Figma is the agreed source of truth; drift makes it unreliable for QA/design review.

**How to apply:** After implementing a UX change, use the Figma MCP (`use_figma`, load `figma:figma-use` skill first) to update the relevant frame(s) in the project file (`NF2sMo5czLt2RCVpVHDDnb`). For the acts-details feature the frames live under node `62-265`. The PBI usually has a dedicated Figma task (e.g. #1137) — do this as part of finishing the work, not as an afterthought. See [[fe-enums-over-union-types]] for other FE conventions.
