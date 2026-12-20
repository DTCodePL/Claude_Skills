---
name: prod-only-verification
description: "LLM-spending / DB-mutating pipeline ops are prod-meaningful — don't run them locally"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e3147420-a24b-4cb5-94c1-1e7d1916f2f8
---

Operations that spend LLM credits or mutate data (relevel, force-scan, golden run, re-scan) are only meaningful on the deployed prod app — running them against the local dev DB is pointless (real cost + mutates a throwaway copy). Verify such features LOCALLY only to the code level: `dotnet build` (SonarAnalyzer rules are error-level and block the build), tests, and SQL validated in a rolled-back transaction (`BEGIN TRAN … ROLLBACK`). Behavioral proof comes from prod telemetry after deploy.

**Why:** Damian corrected me — "relevel ma sens tylko na wystawionej apce na prod, lokalnie robisz to na lokalnej bazie co jest bez sensu."
**How to apply:** never auto-run relevel/scan/golden locally to "verify"; stop at build + tests + SQL-shape and state that the behavioral check is prod-side. Related: [[git-deploy-workflow]].
