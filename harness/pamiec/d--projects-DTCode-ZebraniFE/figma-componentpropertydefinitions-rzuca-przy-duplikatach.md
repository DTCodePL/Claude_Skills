---
name: figma-componentpropertydefinitions-rzuca-przy-duplikatach
description: "Getter componentPropertyDefinitions rzuca wyjatek, gdy zestaw ma zduplikowane nazwy wariantow — a poniewaz use_figma jest atomowy, kasuje to caly skrypt razem z klonowaniem, ktore juz sie udalo"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-11T19:19:18.778Z
---

Rozszerzanie zestawu wariantów o nową oś idzie w trzech krokach: sklonuj warianty, ustaw treść, przemianuj. Między krokiem 1 a 3 zestaw ma **zduplikowane nazwy** i wchodzi w stan błędu. W tym stanie **sam odczyt `componentPropertyDefinitions` rzuca** `Component set has existing errors`.

Ponieważ nieudany skrypt `use_figma` jest **atomowy**, wyjątek cofa całe wywołanie — łącznie z klonowaniem i wpisaniem treści, które wykonały się poprawnie. Wygląda to jak awaria klonowania i prowadzi na manowce.

**Bezpieczna sekwencja:** sklonuj, ustaw treść i przemianuj **całą rodzinę w jednym skrypcie**, tak by zestaw ani przez chwilę nie stał w stanie błędu z zewnątrz, i nie czytaj definicji własności, dopóki nazwy nie są unikalne. Weryfikuj w osobnym, kolejnym wywołaniu.

Przy okazji, druga własność tego samego API: **własności komponentu da się definiować wyłącznie na `COMPONENT_SET`, nigdy na pojedynczym wariancie.** Boolean dodany dla dwóch wariantów pojawi się w `componentProperties` wszystkich instancji zestawu, także tych, których nie dotyczy. To nie usterka, tylko koszt — geometria zostaje nietknięta, ale „bez zmian" przestaje być prawdą dosłownie. Zmierzone 2026-08-11 przy własności `Strzalki` na `PreviewFrame`.

**Why:** `combineAsVariants` jest znaną pułapką i unika się go świadomie — ale droga zastępcza (klonuj plus przemianuj) ma własną, zupełnie inną minę, o której nikt nie ostrzega, bo wywala się na **odczycie**, nie na zapisie.

**How to apply:** W briefie na rozszerzenie osi wariantów pisz wprost: jedno wywołanie na klony plus nazwy, walidacja w następnym. Powiązane: [[figma-combineasvariants-gubi-tryby-i-nazwy]], [[figma-zestaw-wariantow-nie-rosnie]], [[figma-timeout-nie-znaczy-brak-zmian]].
