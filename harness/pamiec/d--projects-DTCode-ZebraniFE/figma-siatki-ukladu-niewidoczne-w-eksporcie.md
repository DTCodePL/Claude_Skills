---
name: figma-siatki-ukladu-niewidoczne-w-eksporcie
description: Layout grids z cudzych komponentów rysują się na kanwie, ale nie w zrzucie z API — zielony render nie dowodzi, że ekran jest czysty
metadata:
  type: feedback
---

Komponenty z obcych bibliotek potrafią nieść własne `layoutGrids`. Material 3 `Device frame` ma siatkę `COLUMNS`, 4 kolumny, turkus `#018786` przy 12 % krycia — po sklonowaniu ramki przyjeżdża razem z nią i maluje cztery pionowe pasy przez cały ekran.

**Why:** Figma renderuje siatki układu wyłącznie na kanwie. Nie trafiają ani do eksportu, ani do `node.screenshot()`, ani do `get_screenshot`. Zrobiłem kilkanaście zrzutów kontrolnych i wszystkie były czyste — defekt zobaczył dopiero właściciel, patrząc na plik. To ta sama rodzina błędu co [[figma-render-nie-jest-dowodem]] i [[figma-odcisk-musi-czytac-wagi-obrysu]]: audyt sprawdza tylko to, co potrafi zobaczyć.

**How to apply:** Po wstawieniu instancji z cudzej biblioteki przejdź poddrzewo i sprawdź `'layoutGrids' in n && n.layoutGrids.some(g => g.visible)`. Gaś przez `visible: false` na instancji (nadpisanie, odwracalne), nie przez kasowanie definicji. Wpisz ten test do stałego odcisku strukturalnego obok wag obrysu i kolizji — nie licz, że zobaczysz go na zrzucie.
