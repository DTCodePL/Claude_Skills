---
name: figma-obiecujace-column
description: Acts table „TRAFIENIA/DECYZJA" group header + decisions as icon+number (⊗/★); earlier yellow-pill design superseded
metadata: 
  node_type: memory
  type: project
  originSessionId: 3551305c-f64a-471f-b6d1-c688c7e1ed90
---

## UPDATE (2026-07-05, makieta „2a") — SUPERSEDES the pill design below

Redesign of the acts (Ustawy) table, code + Figma (page 62-263):
1. **Group super-header (nadkategoria):** two-row `<thead>` — a group row with `colspan` cells: blank(5) + **TRAFIENIA**(3, over High/Med/Low) + **DECYZJA**(2, over Odrz./Obiec.) + blank(1). Sub-headers relabelled to PL shorts **WYS./ŚR./NIS./ODRZ./OBIEC.** New i18n `USTAWY.GROUP.HITS`/`DECISION` (pl+en); `USTAWY.COLUMN.HIGH/MEDIUM/LOW/PROMISING` values shortened. Group tint: pink (hits) / blue (decision) via `color-mix(... var(--p-red-400)/blue-400 12% ...)`; vertical separators via `.col-group-start`/`.col-group-end` border-left/right on boundary cells (High/Odrz. start, Obiec. end).
2. **Decisions = icon + number** (no more pill): new presentational `ActDecisionTally` (`components/act-decision-tally/`, selector `uz-act-decision-tally`, inputs `count` + `decision: IdeaDecision`). Renders `<i pi pi-star-fill>`+count for Promising (gold `var(--p-amber-500)`, number `--p-text-color`) and `<i pi pi-times-circle>`+count for Rejected (grey `--p-text-muted-color`), else „—". Wired into both decision `<td>`s (desktop `acts-table.html`) AND mobile `acts-cards.html` (same component). Hits (High/Med/Low) stay `uz-act-hit-badge` squares.
3. **Cleanup:** `act-hit-badge` lost `variant='decision'` + `'promising'` severity (+ pill/yellow SCSS); `promisingSeverity` removed from acts-table/acts-cards. `ng build` + lint + stylelint green. Verified via isolated HTML replica (real Inter + PrimeIcons fonts) — matches makieta 2a.
4. **Figma sync:** desktop tables **105:321** (105:239), **111:777** (111:741), **121:607** (121:571) got a `group-row` auto-layout (segments 662/138/148/52, pink/blue tint, side strokes) at Table index 0 + sub-header relabel; decision `hit`/`mp` badges replaced by `decision-tally` frame = PrimeIcons raw SVG (`createNodeFromSvg(star-fill/times-circle)`, `rescale(15/24)` desktop / `13/24` mobile, fills gold `{0.961,0.62,0.043}` / grey `{0.392,0.455,0.545}`) + Inter Bold number. Mobile cards **116:516**, **122:572** decisions swapped too. Full-height body separators NOT drawn in Figma (header tint conveys grouping). Icons: PrimeIcons raw SVGs live in `node_modules/primeicons/raw-svg/`.

--- (historical — pill design, now replaced by the above) ---

DONE (2026-07-05): Figma UstawoŻerca (fileKey `NF2sMo5czLt2RCVpVHDDnb`), page **62-263** (Logged/JournalList) synced to the code change making „Obiecujące" yellow + decision-shaped.

Before: the acts table in Figma only had HIGH/MED/LOW/ODRZ columns — the **OBIECUJĄCE column was entirely missing** (predated the feature in code). Sync added it.

Per desktop table (`Table` auto-layout: `thead` HORIZONTAL + `row`s; each hit badge is a plain frame named `hit`, ~24×20, was radius 6):
- Added a new **OBIECUJĄCE** header cell (width 96, centered) before AKCJE; cloned from the ODRZ header cell.
- **TYTUŁ** column converted to `layoutSizingHorizontal='FILL'` (flex) so the fixed 96px column fits without overflowing the 1000px Table.
- Per row: added an OBIECUJĄCE cell = **yellow pill** badge (fill `--p-yellow-400` {0.980,0.800,0.082}, text `--p-yellow-950` {0.259,0.125,0.024}, cornerRadius **10** = pill) when the row has a HIGH badge, else „–" dash (Inter Medium 13, slate {0.58,0.639,0.722}).
- Existing **ODRZ.** grey badges changed to pill (cornerRadius 6→10) so decisions differ in shape from AI hits.

Frames updated: desktop **105:239** (Lista, table 105:321), **111:741** (Po filtrowaniu, 111:777), **121:571** (Filtry rozwinięte, 121:607). Mobile cards (`hits` row, badges named `mp` radius 5): **116:516** (Lista) + **122:572** (Po filtrowaniu). Left **untouched**: mobile detail sheets 117:533/117:731 (separate „TRAFIENIA AI" component listing idea decisions — code `ideaDecisionLabels` deliberately NOT changed, promising idea Tag stays green).

Decision badge = **pastylka (pill), NOT a circle**: a single digit with only a pill radius + min-width==height renders a perfect circle. Make it clearly wider than tall — App CSS `.hit-badge[data-variant='decision']`: `min-width: 2rem` (> height 1.5rem) `+ padding-inline: .55rem` `+ border-radius: 999px`. Figma decision badges (radius≥9): set auto-layout `minWidth ≈ round(height*1.4)` (desktop h20→28, mobile h17→24) while staying HUG. Hits stay square (radius 6, min-width==height).

**Mobile = SAME LOGIC as desktop, only compact visuals** (user rule: mobile/desktop share logic, differ only in visual detail). Both show high/med/low (square hits) + odrzucone (grey pill) + obiecujące (yellow pill). Difference: desktop table renders every column incl. „–" dashes; mobile card strip is compact — a `mp` badge only when that metric > 0 (level encoded by color, no headers). Decision `mp` pills use cornerRadius 9; promising yellow (bg yellow-400/tx yellow-950), rejected grey (`{0.58,0.639,0.722}`, white tx). Order high→med→low→rejected→promising.

Badge number centering (same bug in BOTH Figma & the app): Inter's line-box leaves descender space so a no-descender digit floats optically HIGH in a fixed-height badge.
- **Figma** — all 67 badge texts (`hit`/`mp`): set frame `layoutSizingVertical='FIXED'` (lock height first) then text `leadingTrim='CAP_HEIGHT'`. Do FIXED before the trim or the HUG frame collapses to ~13px.
- **App CSS** — `act-hit-badge.scss` `.hit-badge` got `text-box-trim: trim-both; text-box-edge: cap alphabetic;` (CSS equivalent of leadingTrim=CAP_HEIGHT; works on `inline-flex`; Firefox lacks support → graceful fallback to the old slightly-high render). Verified in Chromium on an isolated replica (exact CSS + real Inter woff2) with a red center-line — digit sits centered after, high before. stylelint/build green.

Code side: FE `ActHitBadge` got `variant: 'hit'|'decision'` (decision = pill radius) + severity `'promising'` (yellow); acts-table passes decision variant for ODRZ+OBIECUJĄCE. `acts-cards.html` now renders each badge under its own `@if (act.xCount)` (compact) and INCLUDES rejected (`hitLevelLabels[HitLevel.Rejected]`, variant decision) — previously mobile omitted odrzucone entirely. `ng build` green. Rule: [[ux-changes-update-figma]]. Related: [[figma-rescan-frames]] [[figma-dashboard-rebuilt]].
