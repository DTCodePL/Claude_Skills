---
name: figma-obrot-auto-layoutu-psuje-trzy-rzeczy
description: Zmiana layoutMode z HORIZONTAL na VERTICAL przenosi trzy ustawienia na nową oś i psuje je po cichu
metadata: 
  node_type: memory
  type: reference
  originSessionId: a7266b0a-d580-4e59-8234-75b77c6c4fca
  modified: 2026-08-09T12:03:08.673Z
---

Przy adaptacji desktopu na mobile najczęstszą operacją jest obrócenie kontenera: `layoutMode = 'VERTICAL'`. **Trzy ustawienia zostają z poprzedniej osi i psują układ bez żadnego błędu.** Potwierdzone 2026-08-09 przy budowie `Zebrani/Customers/DialogHistoryMobile` — każde z nich wymagało osobnego podejścia.

1. **`primaryAxisAlignItems: 'SPACE_BETWEEN'` unieważnia `itemSpacing`.** Przy rozkładzie równomiernym Figma ignoruje odstęp i rozpycha dzieci po wolnej przestrzeni. Gdy wysokość jest hugująca, wolnej przestrzeni nie ma, więc **odstęp wychodzi zerowy mimo `itemSpacing = 12`**. Pasek poziomy z nazwą po lewej i licznikiem po prawej ma SPACE_BETWEEN prawie zawsze — po obróceniu wiersze się sklejają. Ustaw `'MIN'`.
2. **`layoutGrow = 1` zaczyna rozciągać w pionie.** Dziecko, które wypełniało szerokość, po obrocie wypełnia wysokość i **zapada się do 1 px**, jeśli rodzic hugowuje. Ustaw `layoutGrow = 0` oraz jawnie `layoutSizingVertical = 'HUG'`.
3. **`primaryAxisSizingMode = 'AUTO'` nie wystarcza na dziecku auto-layoutu.** Rozstrzyga `layoutSizingVertical` i to jego trzeba ustawić; sam `primaryAxisSizingMode` bywa nadpisany i ramka zostaje przy starej wysokości, a treść z niej wypływa.

**Why:** Wszystkie trzy przechodzą przez skrypt bez wyjątku i bez ostrzeżenia, a `use_figma` zwraca sukces. Widać je dopiero na zrzucie albo przez porównanie `height` z sumą dzieci. W tej sesji objawy były mylące: raz treść nachodziła na siebie, raz wiersz miał 1 px, raz odstęp znikał — trzy różne obrazy tej samej klasy błędu.

**How to apply:** Po każdej zmianie `layoutMode` ustaw jawnie komplet: `primaryAxisAlignItems`, `itemSpacing`, `layoutGrow` na dzieciach oraz `layoutSizing{Horizontal,Vertical}` na dzieciach i na samej ramce. Potem **zweryfikuj liczbą, nie okiem**: policz `padding + suma wysokości dzieci + gapy` i porównaj z `height` ramki, a pozycje dzieci sprawdź przez `child.y`. Do przepełnienia w poziomie używaj tylko kontenerów o `layoutMode !== 'NONE'` i pomijaj rodziców typu GROUP, INSTANCE i BOOLEAN_OPERATION — dzieci grupy mają współrzędne w przestrzeni rodzica grupy, więc dają fałszywe trafienia (u mnie 18 sztuk, wszystkie z wektorów w ikonach). Powiązane: [[figma-resize-nie-ustawia-fixed]], [[figma-hidden-frames-dont-reflow]], [[figma-green-audit-false-positives]].
