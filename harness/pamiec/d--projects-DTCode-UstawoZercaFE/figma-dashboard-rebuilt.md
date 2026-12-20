---
name: figma-dashboard-rebuilt
description: Figma Pulpit frame rebuilt to match the real 7-KPI + 10-chart dashboard implementation
metadata: 
  node_type: memory
  type: project
  originSessionId: 97cdcd99-d21a-45c9-a008-9edf1f02510c
---

DONE: Figma dashboard rebuilt to match the implemented Pulpit. File UstawoŻerca (fileKey `NF2sMo5czLt2RCVpVHDDnb`), page "Logged/Dashboard" (56:182), frame **244:181** "Logged / Dashboard · Desktop / Pulpit" (now 1280×**2228** after adding the reviewers chart). Reuses the Layout/Logged shell instance (244:182) resized to full height (same pattern as tall Settings frame: shell instance resized, Content at x=232 y=48). Growing the frame = resize Column auto-layout (auto-grows) THEN manually resize Content (244:234, absolute), frame (244:181, absolute) and shell instance (244:182) — all three are layoutMode NONE so they don't auto-grow.

Content = **7-tile KPI strip** (sync / budget-meter / scan-error-meter / High / promising / projected / oldest) + **6 rows** in the Column vertical auto-layout: 5 rows of 2 chart cards (Lejek odkrywania, Poziomy trafień doughnut, Statusy skanów doughnut, Backlog recenzji, Akty wg kategorii, Dzienny wydatek AI line, Napływ i przerób multi-line, Koszt wg kroku, Tokeny, Obiecujące wg poziomu) + **Row F "Charts Row F" (461:2)** with a single left card **"Card · Recenzje wg recenzenta" (461:3)** — doughnut, representative 4-segment split (green/blue/orange/gray) cloned from the Statusy skanów doughnut card (keeps bound theme color vars). Backs the FE `buildReviewerCountsChart` (kto ile ukończył recenzji, LegalActs.ReviewCompletedByUserId, ReviewStatus=2). Titles/subtitles from the DASHBOARD.* i18n keys (REVIEWERS / REVIEWERS_HINT).

Charts are **custom Figma-primitive glyphs** (rect bars, arc-ellipse doughnuts via `arcData`+innerRadius, SVG polylines for lines) bound to theme color variables (Green/Orange/Blue/Yellow-500, BlueGray). Do NOT use the ChartJS community components (Bar/Doughnut/Line Chart-L, keys in library `lk-dbdcbece…`) — their native size is ~440×970 and they distort on non-uniform resize. Fonts: Urbanist (headings/values) + Inter (labels); card fill Base/White, border BlueGray-200, radius 12.

Old draft frame **235:2** ("Cześć Jan" version, 4 stat cards + 2 charts) moved to y=2050 and renamed "Pulpit — poprzedni szkic (nieaktualny · do usunięcia)" — safe to delete. Two chart cards (Koszt wg kroku, Tokeny) show populated glyphs in Figma though the live app currently renders "Brak danych" (no AI spend this month) — design shows the intended state.

See [[ux-changes-update-figma]] [[figma-reuse-layout-component]] [[figma-idea-dialogs-frames]].
