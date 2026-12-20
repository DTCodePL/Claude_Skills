---
name: spark-playwright-rownolegle
description: "Parallel browser runs collided on one shared Playwright MCP profile; fixed 2026-10-07 with --isolated in every line, so logins no longer persist between runs"
metadata:
  node_type: memory
  type: reference
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-07T16:08:37.263Z
---

**Problem.** Observed 2026-10-05 (BeautyEffect wave 1): three Spark runs needing Playwright MCP were launched in parallel. Only one got the browser. The others failed with `Browser is already in use … use --isolated`.

**Cause.** Every line used the default persistent profile of `@playwright/mcp`:

- Spark — `~/.config/muse/settings.json` in WSL;
- Gemini — `~/.gemini/config/mcp_config.json`;
- Codex — `~/.codex/config.toml`;
- Claude — `~/.claude.json`, user scope.

The server runs on the Windows side even for Spark (`cmd.exe /c npx`), so separate WSL instances would not help.

**Fix — 2026-10-07, with the user's consent.**

- All four configs carry `--isolated`. Backups of the old configs are in the session scratchpad.
- The shared rules section ("Browser checks", synced to all DTCode repos) says so.
- The `external-workers` skill says so.

**How to apply:**

- Parallel browser runs across workers are now fine.
- Each run starts with an empty profile: no cookies, no stored login. In a project with login, every brief that uses the browser must tell the worker to log in with the test account at the start of each browser session.
- One tab inside a single run is still shared: never run parallel actions on one tab, and check `location.href` before a screenshot.
