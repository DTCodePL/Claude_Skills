---
name: figma-filters-min-trafienia
description: JournalList filter panel MIN. TRAFIENIA in Figma — mobile sheet 119:558 synced to 5 fields; desktop filter frame + TYP AKTU still drift from app
metadata: 
  node_type: memory
  type: project
  originSessionId: c84b4c33-3364-4019-9198-b9511ac8ccc0
---

Code added a `minRejected` filter end-to-end (FE `ActFilters`/DTO/service + BE ListLegalActs Query/Validator/SQL; `CountLegalActsAsync` PromiseAgg→DecisionAgg). App MIN. TRAFIENIA now has 5 number fields in order **Wysokie · Średnie · Niskie · Odrz. · Obiec.** (Odrz. inserted before Obiec., reusing i18n `USTAWY.COLUMN.REJECTED`/`PROMISING`; MIN group made full-width `col-12` + `.min-row` flex-wrap).

Figma (file `NF2sMo5czLt2RCVpVHDDnb`, page JournalList **62:263**): only the **Mobile / Filtry (bottom sheet)** frame **119:558** (sheet 119:705) actually contains this panel. Synced its MIN. TRAFIENIA row `mr` (119:751) from 3→5 `nf` fields — cloned the "Niskie" nf (119:760) twice, relabelled Odrz./Obiec., kept all 5 FILL in the NO_WRAP row (~60px each). New nf ids 424:516 / 424:520.

**Known drift NOT yet fixed (pre-existing, beyond this change):**
- Desktop **Filtry rozwinięte** frame **121:571** still shows the OLD quick-filter-chips + small status dropdown design, NOT the current full filter panel (RECENZJA/STATUS SKANU/TYP AKTU/DATA/MIN. TRAFIENIA). No desktop full-panel frame exists in Figma.
- Mobile sheet 119:558 is also **missing the TYP AKTU (act category)** section the app has.

See [[ux-changes-update-figma]] [[figma-obiecujace-column]] [[figma-reuse-layout-component]].
