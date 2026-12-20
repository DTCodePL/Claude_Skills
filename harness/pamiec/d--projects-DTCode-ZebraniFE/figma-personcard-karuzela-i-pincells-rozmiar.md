---
name: figma-personcard-karuzela-i-pincells-rozmiar
description: "Figma Zebrani: PersonCard (1475:10611) ma od 2026-09-16 anatomię slajd+stopka z boolami Karuzela#3640:0 i Pokaz wiecej#3640:9; PinCells (1606:11505) ma oś Rozmiar=Standard|Kompakt; getMainComponentAsync rzuca po przebudowie — dopasowuj po componentProperties"
metadata:
  type: project
---

Stan makiet `Logged/Owner/Sellers` po DEC-KARTA-SPRZEDAWCY-KARUZELA-PRZYPISAN (2026-09-16):

- `Zebrani/Sellers/PersonCard` (`1475:10611`, 8 wariantów Theme×Mode×Stan): Naglowek → `Slajd` (Program + `Wiersz PIN` = `Strzalka wstecz` 24×40 / `Pin` Kompakt / `Strzalka dalej`) → `Stopka` 48 px (Metryka 12 px z elipsą, `Kropki`, `Pokaz wiecej`). Boole na zestawie: `Karuzela#3640:0` (ikony strzałek + kropki; ramki strzałek zostają jako dystansowniki) i `Pokaz wiecej#3640:9`. Dawne właściwości `Przypisanie 2–4`, `Dawne dostepy` skasowane. Na ekranach: Anna Kowalska = karuzela + Pokaż więcej, Marek Lis = tylko Pokaż więcej, Ewa Nowak (Byli) = oba; reszta bez.
- `Zebrani/Sellers/PinCells` (`1606:11505`): 16 wariantów, oś `Rozmiar` — Standard 252×44, Kompakt 228×40 (komórka 36×40, przełącznik 84×40, cyfra 18, kropka 6). Instancje w karcie: `setProperties({Rozmiar:'Kompakt'})`.
- Ikony strzałek: klucze biblioteczne `chevron-left a7728faa…`, `chevron-right 14515d04…`, `chevron-down f59d3a8f…` (import przez `importComponentByKeyAsync`; wektory malowane `Semantic/text/secondary-text`).

**Pułapka:** po przebudowie wariantów `instance.getMainComponentAsync()` rzucił `The node with id "3640:2778" does not exist` na jednej z instancji na stronie — pętla po wszystkich instancjach pada w całości. Dopasowuj instancje zestawu po obecności klucza własności w `componentProperties` (w `try`), nie po mainComponent.

**Why:** kolejna sesja dotykająca karty sprzedawcy (np. stan rozwinięty, Byli z jednym slajdem) musi wiedzieć, że liczba slajdów to bool na instancji, a nie ukrywane sloty wierszy.

**How to apply:** nowe ekrany z kartą ustawiaj przez `setProperties({'Karuzela#3640:0': …, 'Pokaz wiecej#3640:9': …})`; kropki są zawsze 3 (mock), stan rozwinięty nie ma osobnego wariantu. Powiązane: [[figma-rozszerzenie-zestawu-przez-appendchild]], [[figma-componentpropertydefinitions-rzuca-przy-duplikatach]], [[zebrani-figma-file-layout]].
