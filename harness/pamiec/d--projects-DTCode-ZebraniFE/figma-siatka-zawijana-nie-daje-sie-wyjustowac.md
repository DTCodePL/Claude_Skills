---
name: figma-siatka-zawijana-nie-daje-sie-wyjustowac
description: Zawijany auto-layout nie da się zmusić do równych rzędów - SPACE_BETWEEN i layoutGrow psują zawijanie; jedyne działające rozwiązanie to jawne rzędy z komórkami FILL
metadata: 
  node_type: memory
  type: reference
  originSessionId: 068bd087-010a-464a-8ac4-5494d00e34ea
  modified: 2026-08-14T09:11:02.398Z
---

Chcąc uzyskać siatkę „5 + 5, oba rzędy na pełną szerokość, te same marginesy" w zawijanym auto-layoucie, **dwa oczywiste podejścia zawodzą**:

- **`primaryAxisAlignItems = 'SPACE_BETWEEN'`** — zjada `itemSpacing` **także przy decyzji o zawijaniu**, nie tylko przy rysowaniu. Efekt: 10 pieczątek md wskoczyło do **jednego** rzędu, a wariant z nadmiarem dał 9+1. To rozszerzenie znanej pułapki „SPACE_BETWEEN zjada itemSpacing".
- **`layoutGrow = 1` na dzieciach** — odbiera im szerokość bazową, więc zawijanie liczy się od zera. Wszystkie 10 slotów weszło w jeden rząd, każdy po **4 px**.

**Działa wyłącznie jawna struktura:** kontener `VERTICAL` → `Rzad 1` i `Rzad 2` (`HORIZONTAL`, `FILL` szerokości, `itemSpacing 0`), a w każdym rzędzie komórki z `layoutSizingHorizontal = 'FILL'`. Komórki dzielą szerokość po równo (przy 328 px → 65,6; przy 248 px → 49,6), więc układ skaluje się do dowolnej szerokości instancji, a oba rzędy mają identyczne krawędzie.

**Nadpisania instancji przeżywają przebudowę, jeśli sloty się PRZENOSI (`appendChild`), a nie tworzy od nowa.** Zweryfikowane na 6 instancjach — wzory pieczątek i szerokości zostały nietknięte.

**Pusty slot: ukryj zawartość, nie komórkę.** Ukrycie slotu zabiera kolumnę i rozpycha resztę rzędu (4 komórki po 62 px obok rzędu 5 komórek po 49,6). Ukrycie samej pieczątki w środku zachowuje kolumnę. Stan `Ghost` komponentu `Zebrani/Pieczatka` **nie jest** do tego — renderuje ptaszka w przerywanym kółku, czyli wygląda jak pieczątka zebrana.

**Ukrytego dziecka instancji nie da się odzyskać programowo** — nie ma go w `.children`, a `getNodeByIdAsync` na identyfikatorze z `instance.overrides` zwraca `null`. Jedyne wyjście to `resetOverrides()` i ustawienie stanów od nowa.

**How to apply:** przy każdej siatce „n w rzędzie" w Figmie od razu buduj jawne rzędy z komórkami FILL; nie próbuj dostroić `itemSpacing`. Powiązane: [[figma-obrot-auto-layoutu-psuje-trzy-rzeczy]], [[figma-instancja-narzuca-geometrie]], [[figma-levelrow-nie-schodzi-ponizej-360]].
