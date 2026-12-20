---
name: gemini-mcp-wymaga-write
description: Gemini (agy) in -Access read auto-denies every MCP tool call (e.g. Playwright) — browser checks need -Access write with a no-changes brief
metadata:
  node_type: memory
  type: feedback
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-07T12:49:45.719Z
---

Gemini run through `worker-run.ps1 -Access read` cannot call MCP tools: agy headless mode auto-denies them
(`permission check failed for mcp "playwright/browser_resize"`, exit 3, "gemini zakonczyl ture bez odpowiedzi").
Observed 2026-10-07 on a Playwright drawer check for BeautyEffect.

**Why:** read mode adds a permission profile that has no allow-rule for `mcp(...)`; headless agy cannot prompt.

**How to apply:** for a Playwright-MCP (or any MCP) worker on Gemini, use `-Access write`, keep the brief's
"no file changes, no shell" ban, and run `git status` afterwards to confirm the tree is untouched. Pure code reviews
stay on `-Access read`. Related: [[spark-playwright-rownolegle]], [[gemini-blokada-katalogu]].
