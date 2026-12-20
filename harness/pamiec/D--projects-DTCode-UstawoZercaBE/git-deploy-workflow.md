---
name: git-deploy-workflow
description: How Damian wants git + deploy handled for UstawoŻerca changes
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e3147420-a24b-4cb5-94c1-1e7d1916f2f8
---

Per feature: create a feature branch, make ONE commit per step ("commit per krok"), then stop. Merge to `main` + push only when he explicitly says so — he says "merguj do main" / "pushuj" per batch; do NOT treat one approval as standing. He deploys to prod himself ("ja potem wystawię") — never deploy for him. For a cross-repo feature (BE + FE), branch/commit/merge/push each repo separately and remind him to deploy BE+FE together.

**Why:** he wants review control at the merge/push (outward) boundary and clean per-step history.
**How to apply:** branch → commit each step → build/lint/verify → present a short summary → ask before merge/push. Commit messages: conventional (`feat(scope):`…), end with the `Co-Authored-By: Claude Opus 4.8` line. Related: [[prod-only-verification]], [[ustawozerca-repos]].
