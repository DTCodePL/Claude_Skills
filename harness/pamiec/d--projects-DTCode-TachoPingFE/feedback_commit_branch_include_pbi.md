---
name: feedback-commit-branch-include-pbi
description: Każdy commit i branch musi zawierać numer powiązanego PBI
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ad7bb315-158e-4b62-a27f-0d0993371880
---

Tworząc commit lub branch ZAWSZE umieść w nim numer powiązanego PBI (np. `#923`).

**Why:** Powiązanie zmian z konkretnym work itemem w Azure DevOps — łatwiejsze śledzenie i traceability.

**How to apply:**
- Branch: prefiks/sufiks z numerem PBI, np. `feature/923-sms-cost-protection` lub `feature/sms-cost-protection-923`.
- Commit: numer PBI w treści, np. `feat(sms): add item limit (#923)`.
- Jeśli nie znam numeru PBI, zapytaj użytkownika zanim utworzę branch/commit.

Patrz [[feedback_partial_commit_pathspec]].
