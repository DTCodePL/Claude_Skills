---
name: figma-journallist-recenzje-tile
description: "JournalList stats-bar \"Skany\" tile replaced with a \"Recenzje\" progress tile across all Figma variants"
metadata: 
  node_type: memory
  type: project
  originSessionId: d150f200-b247-4d19-850e-faa2f197594f
---

DONE: In Figma file UstawoŻerca (fileKey `NF2sMo5czLt2RCVpVHDDnb`), page **Logged/JournalList (62:263)**, the top stats-bar "SKANY" tile (value X/Y + "N błędy") was replaced by a **"RECENZJE"** progress tile mirroring the code change (acts-stats: reviews `Completed`+`Rejected` / all acts, with a filling meter). Big-number example used in the mock: **"20 000 / 25 123" · "Ukończono: 80%"** + green pill progress bar at 80%.

Tile structure: the "Stat" card was switched HORIZONTAL→VERTICAL (value / "m" label+hint / Progress track+fill). Track = raw slate-200 rgb(226,232,240), fill bound to variable **brand/green `VariableID:61:177`** (#58a830). Sibling hit-cards set to `layoutSizingVertical=FILL` so the row height matches (mirrors code `.stat-card{height:100%}`). Desktop value stays Inter Bold 23 (fits 213px inner); **mobile value must be Bold 18** (Bold 20 = 156px overflows the 168px card / 144px inner).

Applied to all 14 SKANY cards: 4 desktop + 6 mobile populated → "20 000 / 25 123" @80%; 2 "Brak danych" → "0 / 0" @0% (empty grey track, no green); 2 "Błąd ładowania" → label relabel only, value stays "–", no bar. Mobile stats is a 2×2 grid (row "r" of 2 cards), desktop is one "Stats" row of 4.

See [[ux-changes-update-figma]] [[figma-reuse-layout-component]] [[brand-green-axe-contrast]].
