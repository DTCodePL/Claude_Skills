---
name: zebrani-biblioteka-ikon-jest-przycietym-podzbiorem
description: "Primeng Design system (Zebrani) to starszy, niepełny podzbiór PrimeIcons — nie bierz z niego ikon do nowej pracy; ikony ekranów wyłącznie z PrimeIcons (Community)"
metadata: 
  node_type: memory
  type: project
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-21T11:42:39.719Z
---

W pliku Figma Zebrani.pl są **dwie** biblioteki ikon: `Primeng Design system (Zebrani)` — ta, z której pochodzą wszystkie ikony w istniejących ekranach — oraz `PrimeIcons (Community)`. Pierwsza jest **przyciętym, starszym podzbiorem** drugiej.

Ustalone 2026-08-21: `file-edit` **nie istnieje** w bibliotece Zebrani, choć są w niej `file-pdf` i `file-excel`. Istnieją za to `filter`, `send`, `users`, `pencil`, `phone`, `envelope`, `times`, `check`, `circle`, `chevron-*`, `sliders-h`.

**Why:** specyfikacja, która wymienia glif z pamięci, generuje albo zatrzymanie wykonawcy, albo cichą podmianę na coś innego. Pochodzenie ikony nie jest widoczne na zrzucie, tylko w kluczu komponentu głównego.

**How to apply:** ikony ekranów pochodzą wyłącznie z PrimeIcons (Community), bez komponentów-opakowań — TWARDE [[zebrani-ikony-tylko-z-primeicons-community]] (2026-08-23). Brak glifu w bibliotece Zebrani nie jest więc powodem do zatrzymania ani do zapasowej ścieżki w briefie; stara biblioteka zostaje tylko tam, gdzie ikony siedzą w zdalnych komponentach. Pytanie systemowe z 2026-08-21 (odświeżyć bibliotekę Zebrani czy sankcjonować Community) jest rozstrzygnięte na korzyść Community.

Znane defekty tej samej biblioteki, wykryte przy okazji: komponent `Button` rodzi etykietę w `Primary/Filled` z wagą `Regular`, a w `Secondary/Outline` z wagą `Medium` — dwa przyciski obok siebie mają różną wagę, dopóki się jej nie nadpisze. Powiązane: [[figma-primeng-library-defaults]], [[figma-ikona-maluje-wlasne-tlo]], [[primeng-first-in-figma]].
