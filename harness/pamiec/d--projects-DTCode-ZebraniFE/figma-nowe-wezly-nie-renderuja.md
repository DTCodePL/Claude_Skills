---
name: figma-nowe-wezly-nie-renderuja
description: Świeżo utworzone węzły w odległym obszarze kanwy dają absoluteRenderBounds null i zrzut 1×1 — dowód rób na tymczasowej instancji
metadata: 
  node_type: memory
  type: reference
  originSessionId: 22af4805-674a-49a5-9548-2f983251fd6e
  modified: 2026-08-18T16:52:42.207Z
---

Węzeł utworzony skryptem w obszarze kanwy, którego edytor nie rysował, potrafi zwracać **`absoluteRenderBounds === null`**, a `get_screenshot` oddaje **PNG `1×1`** przy poprawnych `original_width`/`original_height`. Zmierzone 2026-08-18: z 93 nowych wariantów `Button` (`y` od 13160 do 16644) **87 miało `null`**, a wszystkie 303 wcześniejsze warianty miały granice poprawne. Ponowienia z innym `maxDimension`, `contentsOnly`, zaznaczeniem węzła i przesunięciem pozycji nic nie dały.

**To artefakt leniwego rysowania, nie defekt komponentu.** Rozstrzygnięte tak: utworzono tymczasową ramkę w obszarze renderującym się poprawnie i wstawiono do niej `createInstance()` pięciu podejrzanych wariantów — **wszystkie instancje miały poprawne `absoluteRenderBounds` i wyrenderowały się bez zarzutu**. Instancja jest przy tym lepszym dowodem niż zrzut samego wariantu, bo to dokładnie to, co dostanie odbiorca biblioteki.

**Why:** brak granic renderowania łatwo wziąć za dowód, że komponent jest pusty albo zepsuty — i odwrotnie: wykonawca może tym uzasadnić pominięcie dowodu wzrokowego. Ani jedno, ani drugie nie jest prawdą, a rozstrzygnięcie kosztuje jedno wywołanie.

**How to apply:** gdy zrzut wraca `1×1`, nie ponawiaj go i nie uznawaj węzła za zepsuty. Zbuduj sondę: ramka w wolnym miejscu blisko istniejącej treści, `createInstance()` badanych komponentów, zrzut ramki, potem **skasuj sondę i sprawdź, że nic po niej nie zostało** (kasuj po `id` z kontrolą typu i nazwy — patrz [[figma-nie-kasuj-wezla-po-samej-nazwie]]). Dowód główny i tak bierz z odcisku strukturalnego, nie ze zrzutu ([[figma-render-nie-jest-dowodem]]). Powiązane: [[figma-rozszerzenie-zestawu-przez-appendchild]].
