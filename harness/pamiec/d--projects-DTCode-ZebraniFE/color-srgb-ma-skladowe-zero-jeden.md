---
name: color-srgb-ma-skladowe-zero-jeden
description: "Przeglądarka zwraca color(srgb 0.23 0.33 0.07 / 0.42) ze składowymi 0–1, nie 0–255 — złe parsowanie zawyża kontrast i myli się w stronę bezpieczną"
metadata: 
  node_type: memory
  type: reference
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T19:33:42.493Z
---

Tokeny zbudowane na `color-mix()` rozwiązują się w przeglądarce do postaci **`color(srgb 0.231373 0.329412 0.0745098 / 0.42)`** — składowe są w zakresie **0–1**, nie 0–255, a na końcu stoi alfa.

Parsowanie ich jako 0–255 daje wynik **wiarygodnie wyglądający i zawyżony**: zmierzone 2026-08-23 na `highlight.background` w trybie ciemnym — **12,8:1 zamiast prawdziwych 7,76:1**.

**Why:** błąd myli się **w stronę bezpieczną**, więc nikt go nie zauważy. Para, która realnie ledwo przechodzi albo oblewa, raportuje komfortowy zapas i zostaje w produkcie. Do tego przezroczysty token trzeba **osobno spłaszczyć** nad rzeczywistą powierzchnią — pominięcie tego kroku daje drugi błąd w tę samą stronę.

**How to apply:** przy każdym pomiarze kontrastu w przeglądarce **najpierw znormalizuj jednostki, potem spłaszcz alfę, dopiero potem licz**. Dobrym testem poprawności parsera jest sprawdzenie pary, o której z góry wiadomo, że oblewa — jeśli wychodzi zielona, parser kłamie. Powiązane: [[zebrani-tokeny-transparent-sa-nieprzezroczyste]], [[figma-paint-opacity-silently-dropped]], [[wcag-threshold-scope-before-patch]].
