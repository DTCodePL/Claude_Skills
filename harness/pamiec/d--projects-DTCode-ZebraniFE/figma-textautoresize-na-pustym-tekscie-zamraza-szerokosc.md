---
name: figma-textautoresize-na-pustym-tekscie-zamraza-szerokosc
description: Ustawienie textAutoResize HEIGHT na swiezo utworzonym pustym wezle tekstowym zamraza jego szerokosc przy zerze — tekst lamie sie po jednej literze na linie
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-11T15:36:40.989Z
---

`figma.createText()` daje węzeł o szerokości bliskiej zeru. Ustawienie na nim `textAutoResize = 'HEIGHT'` **zanim** wpiszesz treść zamraża tę szerokość: późniejsze przypisanie `.characters` jej nie odbudowuje, więc tekst łamie się po jednej literze na linię. Wysokość rośnie do setek pikseli i rozsadza układ.

Poprawna kolejność: **`.characters` najpierw** (węzeł jest wtedy w trybie `WIDTH_AND_HEIGHT` i dobiera naturalną szerokość), **potem** `textAutoResize = 'HEIGHT'`, **na końcu** `layoutSizingHorizontal = 'FILL'`.

Zmierzone niezależnie przez dwóch wykonawców tego samego dnia (2026-08-11, Owner Onboarding v2): raz na panelu informacyjnym, raz na nazwie poziomu w czterech wariantach. Objaw jest identyczny w obu przypadkach, więc to nie przypadek brzegowy.

**Why:** Wygląda to na problem z `FILL` w auto-layoucie i prowadzi na manowce — pierwszy wykonawca „naprawił" to, rezygnując z `FILL` na rzecz sztywnej szerokości, co działa, ale psuje responsywność komponentu. Przyczyną jest kolejność operacji, nie tryb rozmiaru.

**How to apply:** Nigdy nie ustawiaj `textAutoResize` na pustym węźle. Jeśli układ ma jedno dziecko o absurdalnej wysokości — sprawdź, czy to nie ten wzorzec, zanim zaczniesz ruszać `layoutSizing`. Powiązane: [[figma-resize-nie-ustawia-fixed]], [[figma-pusta-ramka-hug-ma-widmowa-wysokosc]].
