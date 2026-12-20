---
name: figma-rozszerzenie-zestawu-przez-appendchild
description: "Rozszerzanie zestawu wariantów: appendChild zachowuje ID zestawu, ale clone() gubi powiązania właściwości i style obrysu, a istniejące instancje nie widzą nowych wariantów bez swapComponent"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 22af4805-674a-49a5-9548-2f983251fd6e
  modified: 2026-08-18T17:16:50.605Z
---

Cały przepis na dołożenie wariantów do istniejącego `COMPONENT_SET`, zmierzony 2026-08-18 na `Button` (303 → 396) i `Input-group` (24 → 36) w bibliotece `ngiTFSOqqH6zqnAGKZT3pd`. **Trzy z pięciu punktów to ciche straty — żadna nie rzuca błędem.**

**1. Dołożenie wariantu NIE zrywa instancji.** ID zestawów pozostały niezmienione, oś `State` sama przyjęła nową wartość. Zrywa je **przebudowa** przez `combineAsVariants` (nowe ID — [[figma-combineasvariants-gubi-tryby-i-nazwy]]), nie dołożenie dziecka. Obawa zapisana w `KO-BRAKI-W-BIBLIOTECE-FIGMA` dotyczyła innej operacji.

**2. `clone()` odkłada kopię na STRONĘ, nie do zestawu.** Bez `set.appendChild(clone)` powstaje luźny komponent, `clone.variantProperties` zwraca `null`, a `set.children.length` się nie zmienia — bez błędu. Nazwę ustawiaj przez `src.name.replace("State=Default", "State=Error")`, nigdy od zera, bo kolejność właściwości w nazwie musi zostać.

**3. `clone()` GUBI `componentPropertyReferences`.** Najdroższa pułapka. Dzieci klonu mają `{}` zamiast `{visible: "Pre-Icon#809:0", mainComponent: "Pre-Icon Swap#3735:0"}`. Skutek: instancja **ignoruje właściwości logiczne i INSTANCE_SWAP** — ustawiasz `Pre-Icon = false`, wartość się zapisuje, a ikona zostaje widoczna. Naprawa: przejdź poddrzewo klonu równolegle z bliźniakiem i przypisz `b[i].componentPropertyReferences = a[i].componentPropertyReferences`.

**4. Przypisanie `strokes`/`fills` odczepia STYL.** `setBoundVariableForPaint` + przypisanie tablicy zeruje `strokeStyleId`. W tej bibliotece kolory idą przez **style paintów** (`Input` w stanie błędu ma styl `Danger-Border`, nie samo wiązanie zmiennej), więc trzeba domknąć `await node.setStrokeStyleIdAsync(styleIdWzorca)`. Wzorzec czytaj z komponentu, który ten stan już ma.

**5. Plik konsumujący nie dostaje nowych wariantów wraz z aktualizacją biblioteki.** Po publikacji i przyjęciu aktualizacji istniejące instancje **nadal wskazują starą migawkę zestawu** — ten sam `key`, inny węzeł, stara liczba wariantów (`650:35384` z 303 obok `2673:2431` z 396). `setProperties({State: "Disabled"})` rzuca wtedy `Unable to find a variant with those property values`. Zmiany **wewnątrz** istniejących wariantów docierają normalnie (naprawa przełącznika zadziałała) — nie docierają tylko warianty **nowe**. Rozwiązanie: `importComponentSetByKeyAsync(key)`, znajdź wariant w świeżym zestawie i `instance.swapComponent(variant)`. Po swapie sprawdź rozmiar (przywróć nadpisania geometrii) i **wyzeruj domyślne ikony** — swap i `createInstance()` przywracają wartości domyślne komponentu ([[figma-primeng-library-defaults]]).

**Why:** punkty 3 i 4 przeszły przez odcisk strukturalny porównujący typy, nazwy, rozmiary, wiązania zmiennych kolorów i treść tekstu — **bo żaden z nich nie jest żadną z tych rzeczy**. Wyszły dopiero na zrzucie ekranu z pliku produktowego, gdzie w wygaszonym przycisku pojawiła się ikona kalendarza.

**How to apply:** odcisk kontrolny przy klonowaniu komponentów MUSI zawierać `componentPropertyReferences`, `strokeStyleId`, `fillStyleId`, `textStyleId` i `effectStyleId` — nie tylko geometrię i kolory. Po naprawie porównaj każdy nowy wariant z bliźniakiem `State=Default` polami: `nodeCount`, refs, style, `boundVariables`, `explicitVariableModes`, właściwości tekstu. Powiązane: [[figma-nowe-wezly-nie-renderuja]], [[figma-zestaw-wariantow-nie-rosnie]].
