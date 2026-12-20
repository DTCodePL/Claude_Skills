---
name: ado-attachment-pat-format
description: "PERSONAL_ACCESS_TOKEN in claude_desktop_config.json is base64 of \"user:pat\", not a bare PAT — build the Basic header from the decoded string directly"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 5a8bb9a1-07e9-464e-a491-de68c8ef2a85
---

When uploading images as Azure DevOps attachments (e.g. Figma screenshots for a PBI, per the `azure-devops-ustawozerca` skill), the `PERSONAL_ACCESS_TOKEN` value in
`C:\Users\Damian\AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Roaming\Claude\claude_desktop_config.json`
is base64 that decodes to a full **`username:pat`** credential (starts with `x:`), **not** a bare PAT.

So the Authorization header must be `Basic base64(decoded)` — do NOT prepend another colon.

```powershell
$b64  = [regex]::Match((Get-Content $cfg -Raw), '"PERSONAL_ACCESS_TOKEN"\s*:\s*"([^"]+)"').Groups[1].Value
$cred = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64))   # already "user:pat"
$AUTH = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($cred))     # NOT ":$cred"
```

The skill's documented snippet uses `":$PAT"`, which is wrong for this stored format — it yields a `:x:pat` payload and the API returns an HTML sign-in page (ConvertFrom-Json then fails on `<`). Upload endpoint that works: `POST https://dev.azure.com/DTCode/Ustawo%C5%BBerca/_apis/wit/attachments?fileName=...&api-version=7.1` with `Content-Type: application/octet-stream` and raw bytes; response `.url` is the clean attachment URL to embed in the PBI HTML. Related: [[avoid-double-loader-skip-loading]].
