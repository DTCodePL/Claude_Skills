---
name: figma-widocznosc-propaguje-sie-miedzy-wariantami
description: "Zmiana visible na warstwie jednego wariantu przenosi się na rodzeństwo w tym samym COMPONENT_SET — przywracaj stan po wartości oczekiwanej, nie po liście własnych zmian"
metadata: 
  node_type: memory
  type: reference
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-21T12:59:48.389Z
---

Ustawienie `visible` na warstwie **wewnątrz jednego wariantu** przenosi się na **wszystkie warianty rodzeństwa** w tym samym `COMPONENT_SET`. Zmierzone 2026-08-21: odsłonięcie ukrytego panelu filtrów w `Zebrani/Kontakty/Table` `Theme=Light` odsłoniło **także** `Theme=Dark`, który urósł `643 → 795` bez żadnego wywołania na nim.

Zwykłe `FRAME` poza zestawem wariantów tego nie robią — ramki `Stany` w tym samym pliku zachowały się niezależnie.

**Why:** ukryte ramki nie przeliczają auto-layoutu, więc żeby zmierzyć wysokość ukrytego panelu, trzeba go odsłonić, zmierzyć i schować — patrz [[figma-hidden-frames-dont-reflow]]. Skrypt, który cofa widoczność **po liście węzłów, które jawnie odsłonił**, zostawi rodzeństwo odsłonięte i rozdęte, a audyt sprawdzający tylko te węzły zaraportuje sukces. Wariant ciemny zostałby z panelem na wierzchu i +152 px, i nikt by tego nie zobaczył aż do zrzutu.

**How to apply:** przywracaj widoczność **po wartości oczekiwanej dla każdego węzła z osobna**, nigdy po liście zmian. Do odcisku wpisuj `visible` **przed i po dla wszystkich** miejsc w zestawie, nie tylko dla tych, które ruszałeś — razem z wysokością wariantu, bo to ona zdradza propagację. Ta sama ostrożność dotyczy każdej właściwości ustawianej na warstwie wariantu, nie tylko `visible`. Powiązane: [[figma-zestaw-wariantow-nie-rosnie]], [[figma-instancja-narzuca-geometrie]], [[figma-odcisk-musi-testowac-kolizje]].
