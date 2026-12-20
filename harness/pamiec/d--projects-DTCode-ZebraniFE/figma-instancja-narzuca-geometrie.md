---
name: figma-instancja-narzuca-geometrie
description: "Do instancji nie dodasz dzieci, a slot TD wymusza 40 px — jak obejść i kiedy odmówić"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7e6b6e11-c9f9-4c32-a901-a49c004c6a29
  modified: 2026-09-28T21:04:03.391Z
---

Do **instancji w Figmie nie da się dodać ani usunąć dzieci**. Można wyłącznie nadpisywać właściwości istniejących węzłów i **podmieniać zagnieżdżone instancje** (`swapComponent`). Konsekwencje, zmierzone na bibliotecznym `TD` w pliku Zebrani.pl (2026-08-09):

- `resize()` na dziecku instancji jest **po cichu ignorowane** — nie rzuca błędu, wartość się nie zmienia. Slot `Placeholder` ma sztywne 40 × 40, więc awatar wstawiony podmianą **ma 40 px, nie 32**; `HUG` zapada go do rozmiaru tekstu.
- `layoutMode` w instancji jest **po cichu nienadpisywalny**. Wewnętrzna ramka `TD` jest pozioma, więc dwie linie treści (licznik + rząd pieczątek) nie mogą być w niej rodzeństwem — trzeba je wnieść **jednym** podmienionym slotem, przez komponent-opakowanie.
- Nadpisania wariantów działają co najmniej **trzy poziomy w głąb** (`TD → Cell → Row → Atom`), więc `setProperties` na kilkudziesięciu zagnieżdżonych instancjach przechodzi.
- `remove()` na podwarstwie instancji jest niemożliwy — rzuca `in remove: Removing this node is not allowed`. „Usuń ręcznie narysowany badge" bywa niewykonalne, bo badge jest zagnieżdżoną instancją. Rozwiązanie to `swapComponent` na niej, nie kasowanie.
  - **Wyjątek — treść SLOTU instancji layoutu** (zmierzone 2026-09-28, ekran `Program-Poziomy/Light` `2391:3060` = instancja layoutu, sekcja w slocie): `remove()` też rzuca „Removing this node is not allowed”, ale węzeł z treści slotu da się usunąć, **przenosząc go najpierw na stronę** (`page.appendChild(node)`) i dopiero tam `remove()`. Po operacji zmierz wysokość bloku-rodzica — puste miejsce po węźle znika tylko w auto-layoucie. `get_screenshot` na węźle w slocie może zwrócić „invalid node selection” — rób zrzut całej ramki ekranu.
- **Ukryte dziecko instancji jest niewidoczne dla CAŁEGO API odczytu, nie tylko dla `children`.** Zmierzone 2026-08-09: warstwa ukryta w wariancie nie pojawia się ani w `instance.children`, ani w `findAll`, ani nawet przez `getNodeByIdAsync` na złożonym identyfikatorze `I<instancja>;<dziecko mastera>` — zwraca `null`. **Audyt liczący dzieci instancji zgłosi „warstwa skasowana", choć skasować jej się nie da.** To gotowy fałszywy alarm: recenzent zgłosił dokładnie taki, a rozstrzygnęła dopiero próba `remove()` na innym dziecku, która rzuciła wyjątkiem i udowodniła, że kasowanie jest niemożliwe z definicji.
- `resize()` na dziecku instancji jest po cichu ignorowane **w każdej konfiguracji** — prostokąt, ramka, zagnieżdżona instancja, w przepływie i bezwzględnie pozycjonowana. `x` i `layoutPositioning` rzucają `This property cannot be overridden in an instance`, a `swapComponent()` nie zmienia rozmiaru. Działają wyłącznie `fills`, `visible`, `characters`, `layoutGrow`, `layoutSizingHorizontal`/`Vertical` i przełączanie wariantu. **Wielkość zmienna per instancja musi więc być osią wariantu**, a nie rozmiarem warstwy.

Dwie pułapki właściwości komponentu, zmierzone 2026-08-09:

- **`setProperties()` nie usuwa ręcznego nadpisania — przenosi je** na następny węzeł pasujący nazwą. Przy podmienionym slocie 01 nadpisanie wskoczyło na slot 02 i zrobiło drugi taki element. Jedyne pewne czyszczenie to `removeOverrides()`, ale kasuje ono również `name`, `width` i `height`, więc trzeba je odtworzyć. Dla węzłów zagnieżdżonych w innym komponencie kolejność musi być odwrotna: `removeOverrides` **przed** `setProperties`.
- **Właściwość nie-wariantowa (`INSTANCE_SWAP`, `BOOLEAN`, `TEXT`) żyje na ZESTAWIE i ma jedną wartość domyślną**, nie po jednej na wariant. Związanie węzła taką właściwością sprawia, że wariant przestaje nieść własną wartość — ostatni zapis wygrywa globalnie. Jeżeli węzeł ma się różnić między wariantami, **musi to być oś wariantu**, nie właściwość. Podanie zestawu jako wartości domyślnej `INSTANCE_SWAP` kończy się `Default value for instance swap component property is invalid`.

**Kiedy odmówić obejścia:** gdy geometria slotu łamie wiążący wymóg. Znak lokalu musi mieć 24 px (`AT-ZNAK-LOKALU`), więc slot 40 px był dla niego nieużywalny — poprawnym wyjściem była zwykła ramka auto-layout zamiast instancji `TD`, a nie znak w złym rozmiarze.

Osobno: **Figma Plugin API nie potrafi włączyć cech OpenType.** `openTypeFeatures` jest polem tylko do odczytu, `setRangeOpenTypeFeatures` nie istnieje. Figtree niesie `tnum`, ale w makiecie cyfr tabelarycznych nie ustawimy — wymóg `font-variant-numeric: tabular-nums` należy do kodu.

**Why:** Trzy zadania z rzędu potknęły się o te ograniczenia, a każde odkrywało je od nowa, bo błędy są ciche — skrypt „przechodzi", tylko nic nie robi.

**How to apply:** Zanim zaplanujesz treść wewnątrz komórki tabeli, sprawdź, czy komórka jest instancją i jakie ma sloty instancyjne. Audytuj **efekt** (`width`, `layoutSizingHorizontal`), nigdy sam fakt, że przypisanie nie rzuciło wyjątku. Powiązane: [[figma-resize-nie-ustawia-fixed]], [[figma-green-audit-false-positives]], [[figma-primeng-library-defaults]].
