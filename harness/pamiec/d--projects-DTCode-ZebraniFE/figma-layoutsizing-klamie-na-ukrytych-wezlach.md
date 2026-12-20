---
name: figma-layoutsizing-klamie-na-ukrytych-wezlach
description: layoutSizingHorizontal zwraca FIXED dla kazdego niewidocznego dziecka auto-layoutu i setter tez nie zapisuje - audyt ukrytych wezlow przechodzi na zielono nie zmieniwszy nic
metadata: 
  node_type: memory
  type: reference
  originSessionId: 23cfd034-8f9f-456c-a9e9-f1400d6cc93f
  modified: 2026-09-06T18:59:01.968Z
---

`layoutSizingHorizontal` / `layoutSizingVertical` **kłamią o węzłach ukrytych**. Dla
każdego niewidocznego dziecka auto-layoutu getter zwraca `FIXED`, niezależnie od
faktycznego `layoutAlign: STRETCH`. Setter na takim węźle **też nie zapisuje** — bez
błędu, bez wyjątku.

Skutek praktyczny: pierwsza próba naprawy szerokości w zestawie wariantów „przechodzi"
na zielono, nie zmieniwszy niczego, bo połowa węzłów w wariantach niewidocznych była
ukryta. Zmierzone 2026-09-06 przy budowie `Zebrani/RejectAccountCard`.

**Why:** To druga strona tej samej pułapki co [[figma-hidden-frames-dont-reflow]] — tam
ukryta ramka nie przelicza auto-layoutu, tu ukryty węzeł nie przyjmuje i nie raportuje
trybu wymiarowania. Wymóg „audytuj `layoutSizing*`, a nie `width`"
([[figma-resize-nie-ustawia-fixed]]) sam w sobie staje się pułapką, kiedy audyt dotyka
ukrytych węzłów: zwraca zgodne `FIXED` dla wszystkiego i nie widzi problemu.

**How to apply:** Przy naprawie wymiarowania w zestawie wariantów: **odsłoń węzeł →
ustaw → odczytaj kontrolnie → przywróć widoczność do wartości oczekiwanej**, nie do
zapamiętanej (widoczność propaguje się między wariantami, patrz
[[figma-widocznosc-propaguje-sie-miedzy-wariantami]]). Audyt, który nie odsłania węzłów,
nie jest dowodem.
