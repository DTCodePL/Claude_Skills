---
name: chartjs-zrzut-w-trakcie-animacji
description: Zrzut browser-check wykresu Chart.js w ciągu ~1 s od wczytania pokazuje pusty/ściśnięty wykres — animacja wejścia, nie defekt danych
metadata:
  type: project
---

W #1726 (2026-12-13) browser-check bc1 pokazał wykresy Pulpitu puste (Light) i ściśnięte (Dark). Pomiar obalił hipotezy o danych i palecie (0 aktualizacji, paleta rgb poprawna): zrzut padał w trakcie animacji wejścia Chart.js (~1 s). Decyzja: `animation: false` w `AdminChart` (dokument nie wymaga animacji wykresów), po czym bc2 28/28 rysuje wszystko w obu motywach.

**Why:** pusty wykres na zrzucie wygląda jak defekt danych albo układu i prowokuje zbędne korekty.
**How to apply:** nowy wykres w FE domyślnie bez animacji wejścia; jeśli animacja jest wymagana, scenariusz browser-check czeka ≥ 1,5 s po wczytaniu przed zrzutem. Powiązane: [[primeng-22-p-chart-deprecated]], [[ng-serve-hmr-stary-styl-w-browser-check]].
