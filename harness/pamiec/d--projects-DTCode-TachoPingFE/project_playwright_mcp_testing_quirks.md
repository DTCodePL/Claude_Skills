---
name: project_playwright_mcp_testing_quirks
description: Playwright MCP on this machine crashes/locks mid-flow + Angular uses fetch HttpClient backend — how to test reliably
metadata: 
  node_type: memory
  type: project
  originSessionId: 44f912ec-81db-402a-ba27-926d2e369e75
---

Two recurring gotchas when verifying TachoPingFE with Playwright MCP (cost ~10 wasted turns on Bug #641):

1. **Chrome instability + profile lock.** The `ms-playwright-mcp` Chrome crashes after a couple of actions ("Target page, context or browser has been closed") and then refuses to relaunch ("Browser is already in use ... use --isolated"). Recovery: kill all chrome procs whose CommandLine matches `*ms-playwright-mcp*`, then delete `Singleton*` files in `C:\Users\Damian\AppData\Local\ms-playwright-mcp\mcp-chrome-531a083\`, then `browser_navigate` again (sometimes needs 2 tries). **Mitigation:** drive the *entire* repro (toggle, fill, clear, click Save, read result) in ONE `browser_evaluate` async function with small `sleep()`s — multi-call flows die mid-sequence. Screenshots/snapshots write artifacts into the project's `.playwright-mcp/` and seem to trigger dev-server churn; rely on deterministic `browser_evaluate` assertions instead.

2. **Angular HttpClient uses the fetch backend, not XHR.** Patching `XMLHttpRequest.prototype.send` catches nothing — outgoing PUT/POST go through `window.fetch`. To assert a request fired/didn't fire from inside `browser_evaluate`, monkeypatch `window.fetch`; or read the browser-level `browser_network_requests` (filter e.g. `marketing-consent`), which captures regardless of transport.

To programmatically set an `ngx-mask` input's value in evaluate: use the native value setter + dispatch `input` event (`setNativeValue` pattern) — the mask reformats and the Angular control updates. Local owner test account: see [[reference_test_owner_account]].
