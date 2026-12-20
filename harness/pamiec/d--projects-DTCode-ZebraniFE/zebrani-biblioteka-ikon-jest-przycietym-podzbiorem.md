---
name: zebrani-biblioteka-ikon-jest-przycietym-podzbiorem
description: "Primeng Design system (Zebrani) to starszy, niepełny podzbiór PrimeIcons — sprawdź obecność glifu, zanim wpiszesz go do specyfikacji"
metadata: 
  node_type: memory
  type: project
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-21T11:42:39.719Z
---

W pliku Figma Zebrani.pl są **dwie** biblioteki ikon: `Primeng Design system (Zebrani)` — ta, z której pochodzą wszystkie ikony w istniejących ekranach — oraz `PrimeIcons (Community)`. Pierwsza jest **przyciętym, starszym podzbiorem** drugiej.

Ustalone 2026-08-21: `file-edit` **nie istnieje** w bibliotece Zebrani, choć są w niej `file-pdf` i `file-excel`. Istnieją za to `filter`, `send`, `users`, `pencil`, `phone`, `envelope`, `times`, `check`, `circle`, `chevron-*`, `sliders-h`.

**Why:** specyfikacja, która wymienia glif z pamięci, generuje albo zatrzymanie wykonawcy, albo cichą podmianę na coś innego. Sięgnięcie po brakujący glif do biblioteki Community rozjeżdża źródło ikon wewnątrz jednego ekranu — a tego nie widać na zrzucie, tylko w kluczu komponentu głównego.

**How to apply:** zanim wpiszesz nazwę ikony do briefu, sprawdź ją przez `search_design_system` i podaj **zapasową ścieżkę decyzyjną**: „jeśli glif nie istnieje w bibliotece Zebrani, zatrzymaj się i zgłoś, nie bierz go z Community i nie rysuj". Do rozstrzygnięcia zostaje pytanie systemowe: odświeżyć bibliotekę Zebrani wobec aktualnych PrimeIcons, czy jawnie usankcjonować Community jako drugie źródło.

Znane defekty tej samej biblioteki, wykryte przy okazji: komponent `Button` rodzi etykietę w `Primary/Filled` z wagą `Regular`, a w `Secondary/Outline` z wagą `Medium` — dwa przyciski obok siebie mają różną wagę, dopóki się jej nie nadpisze. Powiązane: [[figma-primeng-library-defaults]], [[figma-ikona-maluje-wlasne-tlo]], [[primeng-first-in-figma]].
