---
name: reference_sentry_mcp
description: "Sentry MCP skonfigurowany w FE .mcp.json (stdio @sentry/mcp-server, host EU de.sentry.io, org ddsoftware/projekt tachoping); jak odpytać bez MCP przez API"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 581eaeba-cb0b-4ee7-8ddc-dc16d90c664e
---

Sentry MCP dodany do `d:\projects\DTCode\TachoPingFE\.mcp.json` (gitignored, więc token bezpiecznie na sztywno):
serwer `sentry` = `npx -y @sentry/mcp-server@latest`, env `SENTRY_ACCESS_TOKEN` (user token `sntryu_…`) + `SENTRY_HOST=de.sentry.io`.

**GOTCHA region:** org jest w regionie **EU/DE** — host API to `de.sentry.io` (NIE domyślny `sentry.io`; `us.sentry.io`→404). Org slug `ddsoftware`, projekt `tachoping` (ID 4511551841239120, org ID 4511551838945280).

Narzędzia `mcp__sentry__*` aktywują się dopiero po reloadzie okna Claude Code. Bez czekania można odpytać REST API bezpośrednio:
`curl -H "Authorization: Bearer $TOKEN" https://de.sentry.io/api/0/organizations/ddsoftware/issues/{id}/`
oraz `.../issues/{id}/events/latest/` (stack trace, tagi: environment, runtime, handled, mechanism; message). Powiązane: [[project_sentry_integration]] (architektura BE, correlationId triangle FE↔DB↔Sentry).
