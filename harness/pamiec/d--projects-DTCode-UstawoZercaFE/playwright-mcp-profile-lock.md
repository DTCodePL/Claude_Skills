---
name: playwright-mcp-profile-lock
description: "Fix \"Browser is already in use ... mcp-chrome\" errors when driving the app via Playwright MCP"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 2b690849-6259-4769-8a09-a60a3db2f1ce
---

Playwright MCP sometimes fails every call with `Error: Browser is already in use for ...\ms-playwright-mcp\mcp-chrome-<id>, use --isolated` — a stale Chrome holds the profile lock (often left over after an interrupted turn). `browser_close`/`browser_navigate` all error until it's cleared.

Fix: kill the MCP-launched Chromes (NOT the user's own browser), then re-navigate:

```powershell
Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
  Where-Object { $_.CommandLine -like '*ms-playwright-mcp*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
```

Related: local logged-in flows need in-app navigation after login — a hard `browser_navigate` to a deep `/dashboard/*` URL can drop the session / serve a stale module graph; reload `/dashboard` (bootstrap `me()` restores the session) then click the sidebar link. See [[dev-proxy-https-redirect-cookies]] and [[local-dev-login]].
