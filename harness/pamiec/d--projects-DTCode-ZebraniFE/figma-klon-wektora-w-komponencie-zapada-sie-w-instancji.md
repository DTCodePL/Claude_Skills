---
name: figma-klon-wektora-w-komponencie-zapada-sie-w-instancji
description: clone() węzła leżącego wewnątrz komponentu daje w instancji wszystkie kopie zlane do jednego źródła; odbicie macierzą musi być ostatnią operacją
metadata: 
  node_type: memory
  type: reference
  originSessionId: 64fce6ad-c5bc-49d0-bcfe-1771ccff5351
  modified: 2026-08-24T16:51:32.684Z
---

Dwie pułapki wektorów, obie złapane 2026-08-24 przy makietach pulpitu administratora. Komponent wyglądał poprawnie, instancja nie.

**1. Klon z wnętrza komponentu traci własną tożsamość.** Zbudowałem pięć sparkline'ów przez `src.clone()`, gdzie `src` leżał **wewnątrz tego samego komponentu**. W komponencie każdy miał swoją nazwę i rozmiar (964×58, 216×19, 339×40). W instancji **wszystkie pięć zgłaszało nazwę i rozmiar źródła** — `Seria/Saldo` 339×40 — i renderowały się jako jedna czwarta należnej szerokości. Figma rozwiązuje nadpisania po tożsamości wywiedzionej ze źródła klonowania, więc kopie zlewają się w jedną. Naprawa: `figma.createVector()` + przepisanie `vectorPaths` ze źródła. Świeży węzeł ma własną tożsamość i instancja go respektuje.

**2. Odbicie lustrzane przez `relativeTransform` musi być OSTATNIĄ operacją.** Każdy `resize()` po zbakowaniu macierzy `[[-1,0,w],[0,1,0]]` zapada wektor do płaskiej kreski — cicho, bez błędu. Kolejność, która działa: ustaw transformację na jednostkową → `resize()` → odczytaj `vectorNetwork` (kotwice do prognoz i kropek licz **przed** odbiciem) → dopiero teraz odbij. Po odbiciu oś się odwraca: wierzchołek o **najmniejszym** `x` w sieci ląduje wizualnie po **prawej**.

**Why:** oba defekty przechodzą przez zrzut komponentu — widać je dopiero na instancji albo po pomiarze. Pierwszy kosztował pełną przebudowę wektorów w czterech wariantach.

**How to apply:** w komponencie nie klonuj węzłów z jego wnętrza — twórz nowe i kopiuj `vectorPaths`. Po każdej operacji na wektorze sprawdzaj `width`/`height` odczytem, nie zrzutem. Powiązane: [[figma-instancja-narzuca-geometrie]], [[figma-zamrozony-czarny-fallback]], [[figma-nowe-wezly-nie-renderuja]], [[figma-render-nie-jest-dowodem]].
