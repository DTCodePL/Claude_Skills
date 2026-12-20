---
name: figma-input-group-addon-bez-obrysu
description: Addon w Input-group nie ma własnego obrysu, a pole obok ma wyzerowaną lewą krawędź — złożona kontrolka nie ma ramki z lewej
metadata:
  type: project
---

W bibliotece `Primeng Design system (Zebrani)` wariant `Input-group`
`Position=Start, Group Type=Addon` składa się z dwóch części:

- **addon** — fill `Semantic/surfaces/band`, **`strokes: []`**;
- **pole** — fill `Semantic/forms/background`, obrys `Semantic/forms/border`
  o wagach `[góra 1, prawa 1, dół 1, **lewa 0**]`.

Pole celowo otwiera lewą krawędź, bo zakłada, że ramkę z tej strony niesie addon —
a addon jej nie ma. Efekt: złożona kontrolka nie ma obrysu z lewej, u góry po lewej
i u dołu po lewej, więc prefiks czyta się jak wklejony szary prostokąt, a nie jak
część pola. Zaobserwowane 2026-08-19 przy `Seller/Login`.

**Jak stosować:** po wstawieniu instancji nadaj addonowi
`strokes = [Semantic/forms/border]`, `strokeAlign = 'INSIDE'` i wagi
`góra/dół/lewa = 1`, `prawa = 0`. Docelowa naprawa należy do biblioteki —
tak jak przy , gdzie poprawka
zadziałała dopiero po publikacji.

**Przy okazji zmierzone wartości promienia biblioteki:** pole i przycisk mają
`radius/sm = 4`, karta `Zebrani/LoginCard` ma `radius/lg = 8`. Własne kontrolki
rysuj na tych wartościach — patrz [[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]]
i zasadę pierwszeństwa biblioteki nad dokumentacją.
