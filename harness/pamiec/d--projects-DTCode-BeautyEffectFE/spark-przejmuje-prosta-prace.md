---
name: spark-przejmuje-prosta-prace
description: "User wants Spark's pool used for simple briefs instead of Codex, to make use of Spark's limits and spare Codex's small Plus pool"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-07T15:59:50.431Z
---

When Spark is available, prefer Spark over Codex for simple briefs: components, styles, data or i18n, small corrections — no Figma and no high-stakes invariant. Keep Codex's pool for:

- cross-family reviews of Spark and Gemini work, batched per wave;
- the final gate;
- Figma briefs;
- briefs where Codex's local results are clearly better.

**Why:** the user said on 2026-10-07: "zastanawiam się czy prostej pracy z codexa nie możemy przerzucić na sparka, tak zeby wykorzystywać limity". Local data supports this:

- Spark on Muse Code High: 547 runs, never stopped by a usage limit;
- Codex on ChatGPT Plus: hit its limit on 2026-10-07 after about 48 runs;
- Gemini hit its quota the same day.

The user is weighing an upgrade from High to Power (PLN189). Upgrade only once High starts returning limit messages.

**How to apply:** this is still per-brief qualification, not a fixed lane. Record when Spark limit messages appear: that is the evidence for or against the Power upgrade. Related: [[spark-playwright-rownolegle]].
