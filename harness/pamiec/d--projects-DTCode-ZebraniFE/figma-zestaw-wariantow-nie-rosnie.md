---
name: figma-zestaw-wariantow-nie-rosnie
description: "COMPONENT_SET nie przelicza swojej ramy, gdy wariant urośnie — przycina go, a węzeł nadal raportuje poprawną wysokość"
metadata: 
  node_type: memory
  type: project
  originSessionId: da44708b-fb7f-4603-91dc-63daefd50881
  modified: 2026-08-10T18:45:05.192Z
---

Kiedy wariant wewnątrz `COMPONENT_SET` urośnie, rama zestawu **nie rośnie za nim**. Zestaw ma `clipsContent = true`, więc obcina wariant, ale sam węzeł wariantu dalej zwraca poprawną, nową wysokość — odczyt właściwości mówi „wszystko dobrze", a render pokazuje uciętą stopkę.

Przykład z 2026-08-10: `Zebrani/Sellers/Dialog` miał ramę 1383 px, wariant `Krok=Dodaj, Theme=Dark` stał na `y=800` i po przebudowie mierzył 605 → potrzebne 1405. Wariant Light (`y=0`) mieścił się i wyglądał poprawnie, więc wada dotknęła tylko jednego motywu i wyglądała jak błąd renderu.

**Why:** zwykły audyt porównuje wysokości węzłów i przechodzi na zielono, bo wysokość jest poprawna. Wada jest wyłącznie w ramie rodzica.

**How to apply:** po każdej zmianie wysokości wariantu policz `max(child.x + child.width)` i `max(child.y + child.height)` po dzieciach zestawu i wywołaj `set.resize(...)`, jeżeli zestaw jest mniejszy. Nie ufaj temu, że jeden wariant renderuje się dobrze — warianty stojące niżej na osi Y padają pierwsze. Powiązane: [[figma-render-nie-jest-dowodem]], [[figma-hidden-frames-dont-reflow]].
