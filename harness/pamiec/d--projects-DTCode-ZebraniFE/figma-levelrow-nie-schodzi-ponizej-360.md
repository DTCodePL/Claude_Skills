---
name: figma-levelrow-nie-schodzi-ponizej-360
description: "LevelRow ma sztywną PrawaGrupa 195 px, więc poniżej ~360 px nazwa poziomu zapada się do 21 px i zawija - na mobile trzeba ukryć KosztAwansu"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 068bd087-010a-464a-8ac4-5494d00e34ea
  modified: 2026-08-14T08:24:29.581Z
---

`LevelRow` (`1998:11818`, key `f0462ee2e984e8a9888884540751d7e4ff18bed3`) ma 478 px szerokości i **nie skaluje się w dół sensownie**. Podział dzieci: `CheckboxMark` 20 (FIXED) + `Kropka` 16 (FIXED) + `Nazwa` (FILL) + `PrawaGrupa` 195 (HUG, **nie ustępuje**).

Instancja **przyjmuje `layoutSizingHorizontal = 'FILL'` bez błędu** i raportuje poprawną szerokość — ale całą redukcję zjada `Nazwa`. Zmierzone w kolumnie 312 px: `Nazwa` spada do **21 px**, a przy `textAutoResize = 'HEIGHT'` zawija się zamiast skrócić. Cztery z sześciu poziomów kategorii „Metale" dawały wtedy tekst **12 px wyższy niż wiersz**, który go zawiera.

**Obejście na wąskim ekranie:** ukryj `KosztAwansu` w instancji (czysty override, bez zmiany komponentu). `PrawaGrupa` 195 → 114, `Nazwa` 21 → **102**, każdy wiersz dokładnie 48 px, zero przepełnienia. Etykietę podaj raz jako nagłówek kolumny nad listą — sześciokrotne powtórzenie tej samej etykiety było i tak zbędne.

**Why:** brief kazał rozciągnąć instancję i „zweryfikować odczytem", ale arytmetykę dało się zrobić na etapie projektu: 312 − 24 paddingu − 195 sztywnych − 36 znaczników − odstępy = 21 px. Wykonawca słusznie zatrzymał się zamiast rysować wiersz ręcznie.

**How to apply:** przed wstawieniem `LevelRow` w kolumnę węższą niż ~360 px policz `szerokość − 195 − 36 − padding − odstępy` i sprawdź, czy zostaje miejsce na najdłuższą nazwę (`Diament`, `Platyna`). Jeśli nie — ukryj `KosztAwansu`. Nie rozszerzaj zestawu wariantów komponentu bez osobnej decyzji: jest używany w Owner Onboardingu. Powiązane: [[figma-instancja-narzuca-geometrie]], [[figma-resize-nie-ustawia-fixed]], [[zebrani-slownik-poziomow-jest-zamkniety-i-zmierzony]].
