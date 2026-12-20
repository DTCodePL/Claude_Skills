---
name: figma-wskaznik-aktywnej-pozycji-jest-zapieczony
description: Wysokość Wskaznika w Layout/Logged/* jest zapieczona per wiersz — instancja ekranu nie może przenieść zaznaczenia na inną pozycję menu
metadata: 
  node_type: memory
  type: project
  originSessionId: 537de48d-6b9c-4716-951a-36e0ac74f560
  modified: 2026-08-18T19:04:28.825Z
---

W `Layout/Logged/Desktop` aktywna pozycja menu niesie **dwa** sygnały: właściwość `State=Selected` na instancji `Menuitem-Link` oraz prostokąt `Wskaznik` o wysokości **pełnego wiersza (40 px)**, podczas gdy pozycje spoczynkowe mają `Wskaznik` **20 px wyśrodkowany**.

**Tylko pierwsze da się nadpisać w instancji ekranu.** Geometria `Wskaznika` jest zapieczona w komponencie layoutu:
- `wsk.y = …` rzuca `Error: in set_y: This property cannot be overridden in an instance: relative-transform`;
- `wsk.resize(3, 40)` **nie rzuca błędem, tylko po cichu nie działa** — odczyt kontrolny zwraca dalej 20.

Skutek: w każdym ekranie zbudowanym na tym layoucie **pozycja `Programy` jest jedyną, która może wyglądać na w pełni zaznaczoną**, bo to jej wiersz dostał w komponencie `Wskaznik` 40 px. Ustawienie `State=Selected` na innej pozycji daje poprawne tło i wagę tekstu, ale pasek zostaje krótki. Zauważone 2026-08-18 przy budowie `Screen/Dashboard/Desktop/*`.

**Why:** Ekran wygląda na poprawny — zaznaczenie jest widoczne — więc rozbieżność paska łatwo przeoczyć, a `resize` nie daje żadnego sygnału, że został zignorowany. To ta sama klasa pułapki co [[figma-resize-nie-ustawia-fixed]] i [[figma-instancja-narzuca-geometrie]].

**How to apply:** Nie próbuj naprawiać tego w ekranie — napraw w komponencie layoutu, w **34 wariantach trzech zestawów** (`Layout/Logged/Desktop` 16, `Rail` 2, `Mobile/Drawer` 16), tak samo jak przy dokładaniu pozycji menu. Docelowo `Wskaznik` powinien być własnością wiersza sterowaną boolem albo częścią `Menuitem-Link`, a nie ręcznie ustawioną wysokością. Przy odbiorze ekranu sprawdzaj wysokość `Wskaznika`, a nie samo `State`. Powiązane: [[zebrani-figma-file-layout]].
