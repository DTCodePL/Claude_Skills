---
name: figma-pusta-ramka-hug-ma-widmowa-wysokosc
description: "Pusta ramka auto-layout ustawiona na HUG nie zapada sie do zera — trzyma widmowe 100 px, dopoki nie zrobisz resize(w,0) i nie powtorzysz HUG"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-11T15:32:42.663Z
---

Ramka na auto-layoucie **bez dzieci**, z `layoutSizingVertical = 'HUG'`, nie ma wysokości 0. Trzyma domyślne ~100 px z `createFrame`/`createAutoLayout` i raportuje je jako swoją wysokość.

Naprawa: `node.resize(width, 0)`, a **potem** ponownie `layoutSizingVertical = 'HUG'`. Samo ustawienie HUG nie wystarcza.

Zmierzone dwukrotnie przy budowie Owner Onboarding v2, 2026-08-11: raz na slocie treści w ramce-szablonie, raz na czterech slotach panelu kroku.

**Why:** Slot na treść to najczęstszy element rusztowania makiety. Widmowe 100 px wchodzi do sumy wysokości rodzica, więc **karta, panel i cały ekran raportują wysokość większą niż realna** — a każdy audyt porównujący „suma dzieci + padding ≤ wysokość" przechodzi na zielono, bo arytmetyka się zgadza. Błąd wychodzi dopiero, gdy ktoś wypełni slot i całość nagle zmienia rozmiar.

**How to apply:** Po zbudowaniu rusztowania odczytaj wysokość każdej pustej ramki-slotu i sprawdź, czy wynosi 0. Jeśli szablon ma być miarodajny dla wysokości ekranu, zeruj sloty przed pomiarem. Powiązane: [[figma-hidden-frames-dont-reflow]], [[figma-resize-nie-ustawia-fixed]].
