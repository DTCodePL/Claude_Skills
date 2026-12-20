---
name: feedback_user_runs_build
description: "User prefers to run `npm run build` (ng build) themselves, not have Claude run it"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e70dd1aa-c761-411b-89d0-949830960904
---

The user runs `npm run build` (Angular `ng build`) themselves and pastes the output back, rather than letting me run it. Twice in one session they interrupted/rejected my `npm run build` tool call, then ran it in their own terminal and shared the result.

**Why:** The full build is slow-ish and they keep a terminal open for it; they'd rather drive it than have me spend a tool turn on it.

**How to apply:** Don't invoke `npm run build` yourself. Do the implementation + `npm run lint:fix`/`npm run format` (scoped to changed files — see [[project_format_collapses_i18n_arrays]]), then ask the user to run the build (or just state the change is ready and rely on them building). Lint and prettier are fine to run; the full build is theirs.
