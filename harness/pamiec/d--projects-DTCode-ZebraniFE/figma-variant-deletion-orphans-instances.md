---
name: figma-variant-deletion-orphans-instances
description: "Usuniecie wariantu z zestawu zamienia go w samodzielny komponent, a instancje po cichu za nim ida - i traca wszystkie wlasciwosci"
metadata: 
  node_type: memory
  type: project
  originSessionId: 683fdd3c-0add-42f7-b7f7-219ac300e174
  modified: 2026-08-04T22:21:17.834Z
---

**Kasowanie wariantu z COMPONENT_SET nie osierocia instancji — Figma zamienia usuwany wariant w samodzielny komponent** o nazwie sklejonej ze ścieżki (`Layout/Logged/Desktop/Header/Light/Brak`), a instancje, które na niego wskazywały, dalej wskazują na ten komponent. Efekt: `instance.componentProperties` robi się **pustym obiektem**, a `setProperties` rzuca `Could not find a component property with name: '…'`. Nic nie sygnalizuje, że instancja wypadła z zestawu — trzeba przeczytać `await instance.getMainComponentAsync()` i porównać nazwę.

**Naprawa:** `instance.swapComponent(targetVariant)` na właściwy wariant zestawu, a dopiero potem `setProperties`.

**Drugi wniosek z tej samej pomyłki: nie rób z pokazywania/ukrywania osi wariantów.** Wariant różniący się wyłącznie `visible` dziecka **nie przełącza tej widoczności w instancji** — instancja została przy poprzedniej wartości, mimo że `componentProperties` pokazywało poprawny wariant. Właściwym narzędziem jest **BOOLEAN**: `set.addComponentProperty('Nazwa', 'BOOLEAN', true)`, a potem na węźle w KAŻDYM wariancie `node.componentPropertyReferences = { visible: key }`. Wtedy `false` powoduje, że węzeł **w ogóle nie jest instancjonowany** — `findOne` zwraca `null`, i to jest poprawny wynik, nie błąd. Nie pisz testu, który traktuje „brak węzła" jako niezgodność.

**Why:** Kosztowało to trzy nieudane przebiegi przy budowie `Layout/Logged/Desktop`. Objaw (nazwa firmy widoczna mimo `Firma=Brak`) wyglądał na problem z wariantami, a przyczyna była dwuwarstwowa: zła technika (oś wariantów zamiast boola) i cicha migracja instancji po skasowaniu wariantu.

**How to apply:** Zanim skasujesz wariant, sprawdź, czy coś go instancjonuje, i przepnij instancje **przed** usunięciem. Po każdej zmianie struktury zestawu przeczytaj `getMainComponentAsync()` na przykładowej instancji — pusty `componentProperties` to sygnał, że instancja wypadła z zestawu. Powiązane: [[zebrani-figma-file-layout]], [[figma-layout-public-real-slots]].
