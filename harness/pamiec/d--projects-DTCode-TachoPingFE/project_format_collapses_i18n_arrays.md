---
name: project_format_collapses_i18n_arrays
description: npm run format (prettier) reformats the i18n JSON files (collapses arrays) — unrelated churn; keep i18n commits scoped
metadata: 
  node_type: memory
  type: project
  originSessionId: b2edf9c1-6daa-4ed2-a459-c1e199150364
---

The committed `src/assets/i18n/{pl,en,uk,ru}.json` files are NOT prettier-formatted (arrays like `COMMON.MONTHS`, `MONTHS_SHORT`, `WEEKDAYS_SHORT` are hand-expanded one-element-per-line). So **every `npm run format` collapses those arrays to single lines**, producing large diffs unrelated to your task.

**Why:** CLAUDE.md mandates `npm run lint:fix` + `npm run format` after every implementation, but nobody runs format on the i18n files, so they drift from prettier's style.

**How to apply:** After running format, `git diff src/assets/i18n/` and re-expand any collapsed arrays back to multi-line (or `git checkout --` the i18n files if you made no i18n key changes). When you DID change i18n keys, edit/remove keys with context-anchored Edits (line-based), validate each file with `node -e "JSON.parse(...)"`, and confirm the diff is scoped to only your key lines (the lone `+    },` is the close of an added block). Hit twice: PBI #617-adjacent #628 fix and PBI #627. Related: [[feedback_partial_commit_pathspec]].
