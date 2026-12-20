---
name: project_dev_proxy_route_prefixes
description: dev requests 404 / return index.html unless their backend route prefix is whitelisted in proxy.conf.js
metadata: 
  node_type: memory
  type: project
  originSessionId: a6071154-67e5-493e-8634-f1d07a0e6eb0
---

`proxy.conf.js` (root of TachoPingFE) is the Angular dev-server proxy. `environment.ts` sets `apiUrl: '/'`, so every API call is same-origin (`/company/nip/...`, `/owner/...`, etc.) and ONLY reaches the backend (`https://localhost:7233`) if its route prefix has an explicit `'/<prefix>/**'` entry in `PROXY_CONFIG`. A missing prefix means the request hits the dev server instead — XHR/JSON calls 404, and `text/html` navigations get rewritten to `/index.html` by `bypassHtmlRequests`.

**Why this keeps biting:** whenever a NEW backend controller / top-level route prefix is added on the FE (e.g. `BuyService` calling `/company/nip/{nip}`), it is easy to forget that `proxy.conf.js` needs a matching block — the call silently fails locally even though the BE endpoint works.

**How to apply:** when adding any FE call to a new top-level path segment, add a block to `proxy.conf.js` copying an existing one (target `https://localhost:7233`, `secure:false`, `changeOrigin:true`, `bypass: bypassHtmlRequests`). Existing prefixes: `/auth /owner /drivers /cars /vehicle-dictionary /version /callback /config /company`. The dev server must be restarted to pick up proxy changes. Related: [[project_nip_lookup_whitelist]], [[project_tacho_ping]].
