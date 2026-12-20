---
name: figma-settings-autoscan-toggles
description: Figma Settings AI card synced to the two-source auto-scan toggles (DU + EUR-Lex); note the still-missing intro list drift
metadata: 
  node_type: memory
  type: project
  originSessionId: 645da7e2-65e6-4e31-8853-714a1c0da56d
---

DONE: Figma UstawoŻerca (fileKey `NF2sMo5czLt2RCVpVHDDnb`), page **Logged/Settings (62:264)** — mirrored FE commit 97bf890 (PBI #1261, „osobne przełączniki auto-skanu dla DU i EUR").

Added a **two-row auto-scan toggle group** to the "Card / AI" (AI — rozpoznawanie trafień) on BOTH frames, placed between the Gemini balance block and the HIGH prompt:
- Desktop card **215:2** (VERTICAL auto-layout, itemSpacing 0 → gaps are empty spacer frames): inserted a 18px spacer + group after Gemini balance (215:7). New nodes: spacer 520:15, group 520:2 (rows 520:3 / 520:9). Card 606→708.
- Mobile card **218:2366** (VERTICAL auto-layout, itemSpacing 14, no spacer frames): inserted group after Gemini balance (218:2370). Group 521:2 (rows 521:3 / 521:9). Card 712→874.
- Each row = HORIZONTAL AL (counterAxis CENTER): left VERTICAL col (label + hint, itemSpacing 2) FILL + right toggle glyph FIXED. Labels: "Automatyczne skanowanie AI — Dziennik Ustaw" / "— EUR-Lex"; hints "Gdy wyłączone, akty z … skanujesz tylko ręcznie („Wymuś skan”).". Both toggles rendered **OFF** (default).
- Toggle glyph = PrimeNG toggleswitch off state sampled from FE: track 40×24 radius 12 fill #cbd5e1 (rgb 0.796/0.835/0.882) + white knob ellipse 16×16 inset x=4 y=4 with faint drop shadow.
- Text styles match the card's Gemini sub-block (raw colors, NOT bound variables): label **Urbanist Bold 14** #1e293b, hint **Inter Regular 12.5** #64748b.
- These cards/frames are auto-layout so children reflow, but the outer design frame + bg shell are `layoutMode:NONE` (fixed) and clip — had to manually grow: desktop frame **213:2** + bg **213:3** → h 1328; mobile frame **218:167** + bg **218:168** → h 1479 (frame h = Content.y + Content.height). Same tall-frame pattern as [[figma-dashboard-rebuilt]].

DRIFT CLOSED (same session, user asked „tak"): the **"ai-intro" green info box** was also added on both frames, between the toggle group and the HIGH prompt (desktop box 522:2, mobile box 523:2). It's a VERTICAL AL: green info-circle icon (PrimeIcons info-circle SVG, primary-500 #6fb03a) + lead text (Inter Regular 14, surface-700 #334155) then a 3-item bulleted list (Inter Regular 13, surface-600 #475569; each item's **strong label** = Inter Semi Bold, surface-800 #1e293b). Box: bg #f0f6f1 (primary-500 6% + surface-50), border #e2e8f0, radius 12, padding 14/18 (desktop) · 14/16 (mobile). After adding it, re-grew the fixed frames again: desktop 213:2 + bg 213:3 → h 1472; mobile 218:167 + bg 218:168 → h 1777. Settings AI card is now fully reconciled with the running FE.

(The single pre-split toggle was never in Figma either; it's moot now — replaced directly by the two toggles.)

See [[ux-changes-update-figma]] [[figma-reuse-layout-component]] [[eurlex-implementation-plan-pbi1261]].
