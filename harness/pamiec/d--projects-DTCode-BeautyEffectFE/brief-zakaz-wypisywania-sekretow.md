---
name: brief-zakaz-wypisywania-sekretow
description: Worker briefs must forbid printing .env.local / secret-derived generated files; mutation runs need a timeout and no leftover processes
metadata:
  node_type: memory
  type: feedback
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-11T11:43:44.614Z
---

Every implementation brief (Claude agents and external workers) states explicitly: never print, cat or quote `.env.local` or files generated from secrets (e.g. `src/environments/primeui-license.generated.ts`), and never leave a background process running — mutation/regression runs get a timeout and are stopped before the report.

**Why:** on 2026-10-11 (BeautyEffect stage 6, BE-109) the `wykonawca-opus` agent printed the generated dev PrimeUI licence key into its own transcript while investigating, and its deliberately broken mutation copy left a hung Vitest process (≈ 700 s CPU) that the architect had to kill. The licence rule exists in AGENTS.md but workers did not apply it to reading/debugging.

**How to apply:** add both bans to the shared "wspólne" section of each wave's briefs; when a worker reports a leftover PID, verify its command line before stopping it. Related: [[primeui-klucz-z-innych-projektow]].
