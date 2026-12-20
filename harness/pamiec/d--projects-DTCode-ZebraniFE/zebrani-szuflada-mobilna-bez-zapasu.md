---
name: zebrani-szuflada-mobilna-bez-zapasu
description: Szuflada nawigacyjna 360x640 mieści komplet ról z zapasem 1 px — kolejna pozycja menu ją przepełni
metadata: 
  node_type: memory
  type: project
  originSessionId: 0b28d00d-44ed-4d4e-9495-a84cbfd4467f
  modified: 2026-08-18T18:01:06.561Z
---

Po dołożeniu „Kody QR" (2026-08-18) najcięższy wariant szuflady mobilnej — `Role=Wszystkie, Sklep=Dostepny` w `Layout/Logged/Mobile/Drawer` — ma **1 px zapasu**: `Nawigacja` ma 551 px wysokości, a jej treść 550 px (86 + 236 + 136 + 64, odstępy 4 px, padding 8/8). Desktop w tym samym układzie ma 84 px zapasu, rail 204 px.

Praktycznie: **kolejna pozycja w dowolnej grupie albo czwarta grupa przepełni szufladę na 360×640**. Desktop i rail tego nie pokażą — defekt wyjdzie wyłącznie na mobile i wyłącznie w wariancie „Wszystkie + Sklep dostępny", który przy pracy nad pojedynczą podstroną zwykle nie jest oglądany.

**Why:** Wysokość 640 px to najniższy obsługiwany ekran (`360×530` w macierzy testowej dotyczy okna przeglądarki, ramka makiety ma 640). Zapas jednego piksela nie jest marginesem projektowym, tylko przypadkiem.

**How to apply:** Zanim dołożysz pozycję menu, rolę albo grupę, zmierz `Nawigacja` w wariancie `Role=Wszystkie, Theme=*, Sklep=Dostepny` i porównaj sumę widocznych dzieci + odstępy + padding z wysokością ramki. Jeżeli wychodzi przepełnienie, to sygnał, że szuflada potrzebuje przewijania treści (nagłówek pozostaje przypięty) — a to jest decyzja produktowa do zgłoszenia, nie do wykonania po cichu. Powiązane: [[figma-hidden-frames-dont-reflow]], [[figma-mobilne-ramki-nie-reflowuja]].
