---
name: figma-przenoszenie-ramki-w-slocie-psuje-id
description: Przeniesienie ramki do innego rodzica wewnątrz slotu instancji psuje w API identyfikatory jej dzieci (wskazują cały ekran); wstawiaj świeżą kopię zrobioną na stronie
metadata:
  node_type: memory
  type: reference
  originSessionId: 0f5fee1f-ac22-47ff-bfae-8294f2ccf72c
  modified: 2026-12-23T11:59:16.456Z
---

`insertChild` na ramce, która już leży w slocie instancji (ID `I<ekran>;…`), do innego rodzica w tym samym slocie daje poprawny render, ale jej dzieci mają potem w API `id`, nazwę i rozmiar **całego ekranu** (`2565:16`), a teksty mają puste `characters`. Zmierzone 2026-12-23 na 5 ekranach `/kup`. Poza slotem (plansze stanów) to samo przeniesienie działa poprawnie.

**Why:** następny skrypt, który zawoła `remove()` na takim dziecku, może skasować cały ekran. Zrzut tego nie pokaże.

**How to apply:** w slocie nie przenoś, tylko: `c = blok.clone()` → `page.appendChild(c)` → sprawdź dzieci → `rodzic.insertChild(i, c)` → usuń oryginał. To samo przy odpinaniu instancji (`detachInstance`): odpinaj kopię na stronie i wstaw gotową ramkę. Usuwanie ze slotu: najpierw samo `wezel.remove()` (2026-12-23 działało na 4 ekranach `/kup`); po `page.appendChild(wezel)` stary uchwyt i `page.children` rzucają „The node with id … does not exist”, więc obejście z [[figma-instancja-narzuca-geometrie]] stosuj tylko, gdy `remove()` odmówi. Audyt po zmianie: dla każdego węzła `child.parent.id === node.id`. Po skróceniu jednej kolumny sprawdź też, która jest teraz krótsza, bo kolumna z FILL ucina treść bez błędu. Powiązane: [[figma-instancja-narzuca-geometrie]], [[figma-nie-kasuj-wezla-po-samej-nazwie]], [[figma-render-nie-jest-dowodem]].
