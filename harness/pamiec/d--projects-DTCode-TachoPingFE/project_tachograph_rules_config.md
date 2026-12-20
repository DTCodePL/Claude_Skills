---
name: project-tachograph-rules-config
description: "Centralized single-source-of-truth for tachograph day thresholds/intervals across DB, BE, FE"
metadata: 
  node_type: memory
  type: project
  originSessionId: 1a5a6de0-5eb0-4e04-9541-51a006398aec
---

Day thresholds ("requires attention"/"critical") and read intervals are centralized in ONE source of truth, added 2026-06-06.

**DB:** table `dbo.TachographRules` (single row, `Id = 1`, enforced by `CK_TachographRules_SingleRow`) with columns `DangerThresholdDays` (5), `UpcomingThresholdDays` (14), `DriverCardIntervalDays` (28), `VehicleTachoIntervalDays` (90). Created by `Script00020`.

**BE:** served to FE via `GET /config/tachograph-rules` (`ConfigController` → `ITachographRulesRepository.GetRulesAsync`, embedded `GetRulesAsync.sql`). All read-write SQL (`ConfirmDriverCardRead*`, `ConfirmCarTachographRead`, `ConfirmDriverTachographRead`, `AddDriver`, `AddCar`) compute `NextTachographReadAt` via `DATEADD(DAY, (SELECT ...IntervalDays FROM TachographRules WHERE Id=1), ...)` — no hardcoded 28/90.

**FE:** `TachographRulesService` (`providedIn: 'root'`) fetches ONCE in `provideAppInitializer` (app.config.ts), caches via `shareReplay(1)` + a signal, and exposes computed signals `dangerDays`/`upcomingDays`/`driverCardIntervalDays`/`vehicleTachoIntervalDays`. `TachographStatusService` getters (`DANGER_DAYS` etc.) proxy it; `stats-grid` uses the same thresholds (the old standalone `21` was removed). Labels use `{{days}}`/`{{interval}}` interpolation fed from the service (dashboard-summary, hero, how-it-works, demo-phone, demo-owner-panel). Fallback lives in `environment.tachographRules`.

**To change behaviour:** update the single DB row — logic, dates, and all labels follow automatically. Never reintroduce a hardcoded day literal; see [[feedback_db_migrations]]. Historical `Script00004` keeps its literal 28/90 (already-applied one-time fix — do not edit).
