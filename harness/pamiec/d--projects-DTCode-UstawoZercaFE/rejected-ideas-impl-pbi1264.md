---
name: rejected-ideas-impl-pbi1264
description: Rejected-ideas page (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 4dbde1d6-ea14-4703-a6be-93152edc738c
---

**PBI #1264 „Odrzucone pomysły" (rejected ideas) — IMPLEMENTED, builds green, NOT yet committed.**
Branch `feature/1264-odrzucone-pomysly` in BOTH FE and BE repos (created off main).

- **BE:** new `RejectedIdeasController` (`rejected-ideas/`: list + `{hitId}` details + `{hitId}/notes`).
  Rejected idea = `ActScanHits.Decision = 1`. List/details via `ActScanHitRepository` (new
  `ListRejectedIdeasAsync`/`CountRejectedIdeasAsync`/`GetRejectedIdeaDetailAsync` + SQL). Details shape
  mirrors `ReviewedIdeaResponse` (reuses `MatchedCriteriaMapper`/`IdeaDeepAnalysisParser` + `ILevelRulesRepository`).
  Re-review reuses existing `acts/{id}/ideas/{ideaId}/review|undo|deep-analysis|external-analysis` — no new review code.
- **Notes generalized to `ActScanHitId`** (`Script00034 - generalize-idea-notes-to-hit.sql` — numbered 34
  because 32/33 were taken on main). Migration adds `ActScanHitId` to `PromisingIdeaNotes`, backfills from
  `PromisingIdeas.SourceActScanHitId`, makes `PromisingIdeaId` nullable, +FK +index. `IdeaNotesRepository`
  keys on hit. **Gotcha:** promising note path kept intact — `GetIdeaNotes`/`AddIdeaNote` handlers resolve
  `PromisingIdeaId → SourceActScanHitId` (new `GetSourceHitIdAsync`); `ListIdeasAsync`/`GetPromisingIdeaDetailAsync`
  OUTER APPLYs still key by `PromisingIdeaId` (retained) → promising preview unchanged.
- **FE:** feature `src/app/logged/rejected-ideas/` (smart parent + toolbar/list/state/details-panel, 3-file each),
  `RejectedIdeasService`, DTOs. Reuses `IdeaRichDetail` + `IdeaNotes` + `IdeaNoteResponse` via `@logged/ideas/…`.
  Route `dashboard/rejected-ideas`, nav item (pi-times-circle), i18n `REJECTED_IDEAS.*` pl+en, proxy + SSR prefix
  `/rejected-ideas`. Full-screen external-analysis preview added to SHARED `idea-external-analysis` (button+`p-dialog`,
  benefits promising/acts too); empty state is inherent (component shows editor when no MD).
- **Verified:** BE build green; DbUp applied Script00034 (backfill OK, 0 null hits); app boots; endpoints 401;
  list SQL returns 79 rejected ideas (some with external analysis). FE lint 0 / format / build green (rejected-ideas
  lazy chunk). Playwright logged-in flow NOT run — blocked by [[dev-proxy-https-redirect-cookies]]; leave for tester.

Related: [[figma-rejected-ideas-page]], [[fe-mandatory-three-file-split]], [[fe-proxy-per-api-prefix]], [[seed-scripts-90000-range]].
