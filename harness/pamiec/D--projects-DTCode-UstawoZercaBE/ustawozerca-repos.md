---
name: ustawozerca-repos
description: UstawoŻerca BE + FE repo locations and the FE architecture-model rule
metadata: 
  node_type: memory
  type: reference
  originSessionId: e3147420-a24b-4cb5-94c1-1e7d1916f2f8
---

Two repos (GitHub org DTCodePL):
- **BE** `D:\projects\DTCode\UstawoZercaBE` — .NET 10, ASP.NET Core, CQRS + MediatR, Dapper (SQL in `.sql` files via `SqlHelper.GetSql`), DbUp migrations `Scripts/Script{NNNNN}`. Local DB `localhost\SQLEXPRESS / UstawoZercaBE` (Integrated Security) holds prod-like AI-pipeline data.
- **FE** `D:\projects\DTCode\UstawoZercaFE` — Angular 22 (standalone, signals, `rxResource`), PrimeNG, ngx-translate (i18n in `src/assets/i18n/pl.json` + `en.json`, both must stay in sync). NOT in the default working set — add it explicitly when FE work is needed.

FE `AGENTS.md` rule: before finishing any FE task, assess architecture impact and run `npm run architecture:validate` (LikeC4 model at `architecture/likec4/system.c4`); refresh its module/API descriptions when endpoints or FE↔BE contracts change. Related: [[git-deploy-workflow]].
