---
name: project-ng-bootstrap-legacy-peer-deps
description: Why .npmrc legacy-peer-deps=true must STILL stay after ng-bootstrap@21 bump (4 other libs lag Angular 22); tracked in DevOps PBI #538
metadata: 
  node_type: memory
  type: project
  originSessionId: a6fccd6e-c00d-4d51-8a34-6aa85ba9e440
---

`.npmrc` has `legacy-peer-deps=true` and it **must STILL stay**. On 2026-06-28 (branch `chore/538-deps-bump-ng-bootstrap-21`) `@ng-bootstrap/ng-bootstrap` was bumped `^20.0.0` → `^21.0.0` (v21.0.0 shipped, peer `@angular ^22`), and everything else updated to latest (Angular 22.0.4, @types/node 26.0.1, eslint 10.6.0, prettier 3.9.1, typescript-eslint 8.62.0, fontawesome 7.3.0, qs 6.15.3). BUT removing the flag is still impossible.

**Key correction:** ng-bootstrap was only ONE of FIVE blockers. **Update 2026-07-15:** ONE of the four (`ngx-mask`) shipped Angular-22 (latest 22.0.1, peer `@angular ^22`) — no longer a blocker. THREE still declare peer `@angular/* ^21.0.0` and have NO Angular-22 release (verified `npm view ... peerDependencies` + dist-tags, 2026-07-15; only `latest` tag, no `next`/`beta` on Angular 22):
- `angularx-qrcode` (latest 21.0.5, peer ^21) — STILL BLOCKS
- `ngx-toastr` (latest 20.0.5, peer ^21) — STILL BLOCKS
- `ngx-webstorage` (latest 21.0.1, peer ^21) — STILL BLOCKS
- ~~`ngx-mask`~~ (now 22.0.1, peer ^22) — RESOLVED, but package.json still pins `^21.0.1`; bump to `^22.0.1` when removing flag

Definitive test 2026-07-15: `npm install --dry-run --legacy-peer-deps=false` → ERESOLVE on `angularx-qrcode@21.0.5` (peer `@angular/common ^21.0.0` vs installed 22.0.4). Flag still required.

**Upstream Angular-22 plans researched 2026-07-15 (GitHub API + issues):**
- `angularx-qrcode` — PLANNED. Milestone `22.x` + tracking issue [#318](https://github.com/Cordobo/angularx-qrcode/issues/318) (opened 2026-04-08). Placeholder, no PR/date. Repo active. Will self-resolve eventually.
- `ngx-webstorage` (repo [PillowPillow/ng2-webstorage](https://github.com/PillowPillow/ng2-webstorage)) — LIKELY. Repo active (last push 2026-02-19, NOT archived), latest 21.0.1 (2025-11-24, peer ^21). No announced date but maintained. Will self-resolve eventually.
- `ngx-toastr` — **DEAD END. Repo `scttcper/ngx-toastr` is ARCHIVED (GitHub API `"archived": true`, last push 2026-02-06), read-only.** Latest 20.0.5, peer `@angular ^21` — will NEVER be bumped by upstream. PhilippStein fork is stale since 2017. This is now the PERMANENT blocker, not a temporary lag.

**Revised how-to-apply:** Waiting alone resolves 2 of 3 (qrcode + webstorage). For `ngx-toastr` choose one: (a) keep the flag permanently (runtime almost certainly works on Angular 22 — peer is just a declaration); (b) RECOMMENDED — once qrcode+webstorage ship v22, remove `legacy-peer-deps=true` and add a targeted npm `overrides` forcing only `ngx-toastr`'s @angular peers, documented inline; (c) migrate off ngx-toastr (big refactor — CLAUDE.md mandates ngx-toastr for all toasts; needs its own PBI).

`npm ls` reports these 4 as `invalid: "^21.0.0"` against `@angular/core@22` — that is the EXPECTED state masked by the flag (install still succeeds). `@fortawesome/angular-fontawesome@5` (peer `^22`) and `@ngx-translate@18` (peer `>=18`) are already fine.

**How to apply:** The flag stays until ALL FOUR of those libs publish an Angular-22 release (peer `^22`). Only then bump them, remove `legacy-peer-deps=true`, regenerate the lockfile, and verify strict `npm ci` passes locally + in Docker (Dockerfile copies `.npmrc` in stages `deps` and `runner`). Do NOT remove the flag before that. Note: the flag lives in `.npmrc`, so the commands are already plain `npm ci`/`npm i` (npm reads `.npmrc` automatically). Tracked in DevOps PBI #538 (Feature "Utrzymanie / dług techniczny" #537 under Epic "Podstawy" #10); FE task #539. Related: [[project-tacho-ping]].
