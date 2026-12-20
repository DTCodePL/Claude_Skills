---
name: primeui-klucz-z-innych-projektow
description: "Where to get the PrimeUI license key for a DTCode FE project that lacks .env.local — copy it from a sibling project, never print it"
metadata:
  node_type: memory
  type: reference
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-07T08:15:41.994Z
---

The DTCode PrimeUI license key is shared across projects: `DTCodeFE`, `DomSztukiFE` and `ZebraniFE` each hold the same `PRIMEUI_LICENSE_KEY=` line in their untracked `.env.local` (identical by hash, checked 2026-10-07). When a project shows "PrimeUI license is not configured" / the "Invalid PrimeUI License" badge, the user wants the key copied from a sibling project ("weź klucz z innych projektów") — no need to ask.

How: copy the line file-to-file without echoing it (`grep '^PRIMEUI_LICENSE_KEY=' ../ZebraniFE/.env.local | tr -d '\r' > .env.local`), compare only a sha256 prefix, then run `node scripts/generate-primeui-license.mjs`; confirm `.env.local` and the generated file are git-ignored. Note `npx ng serve` skips the `prestart` hook, so regenerate manually.
