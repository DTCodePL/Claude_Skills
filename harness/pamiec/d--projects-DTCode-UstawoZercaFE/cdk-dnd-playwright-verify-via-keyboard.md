---
name: cdk-dnd-playwright-verify-via-keyboard
description: "CDK drag-drop reorder can't be driven by Playwright synthetic events; verify via the keyboard alternative"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e5b0b927-03cb-4431-a2d6-f3be4a0ed92b
---

`@angular/cdk` drag-drop reorder does NOT respond to Playwright's `dragTo` (single-step) nor to hand-dispatched synthetic `MouseEvent`/`PointerEvent` sequences — the list order stays unchanged even with many incremental `pointermove` events. This is a harness limitation, not an app bug.

**Why:** CDK's drag detection relies on trusted pointer input / internal listeners that synthetic events don't satisfy.

**How to apply:** when E2E-testing a CDK reorder list, (1) assert CDK is wired by checking `.cdk-drop-list` on the container and `.cdk-drag` on each item, then (2) exercise the reorder→persist pipeline through the **keyboard-accessible alternative** (focus the drag handle `<button>`, press Arrow keys) — this hits the same reorder emit → service → BE code path and is deterministic. In the ideas feature that path also updates an `aria-live` region ("Przeniesiono na pozycję N"). Every CDK reorder list here should ship that keyboard alternative anyway (WCAG). Confirm persistence by re-querying the DB after the keyboard move.
