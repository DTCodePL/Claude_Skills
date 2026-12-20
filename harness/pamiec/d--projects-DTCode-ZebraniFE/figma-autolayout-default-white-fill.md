---
name: figma-autolayout-default-white-fill
description: "createAutoLayout i createFrame tworzą węzły z domyślnym białym wypełnieniem — trzeba je jawnie wyczyścić, inaczej psują tryb ciemny"
metadata: 
  node_type: memory
  type: reference
  originSessionId: b3d00754-daff-496a-9afc-2a22018d9f66
  modified: 2026-08-04T12:45:36.229Z
---

Węzły tworzone przez `figma.createAutoLayout()`, `figma.createFrame()` dostają **domyślne białe `fills`**. Jeżeli budujesz zawartość, która ma reagować na tryb kolekcji, każdy taki kontener trzeba jawnie wyczyścić (`node.fills = []`) albo związać ze stylem/zmienną powierzchni.

**`createSlot()` był przed Korektą API 2026-08-05 (API już nie istnieje) najgroźniejszy z tej trójki**, bo slot siedzi w komponencie i jego białe tło **zasłaniało poprawnie związane tło wariantu** — wariant wyglądał w inspektorze na prawidłowy, a ekran i tak był biały. 2026-08-04 kosztowało to regresję w 32 wariantach `Layout/Public/*` naraz: wariant miał tło związane z `content/background`, slot miał twarde `255,255,255` bez wiązania, i cały obszar treści w trybie ciemnym był biały.

**Why:** 2026-08-02 przy budowie strony `Typography — próbki skali` kontener wierszy i dziewięć wierszy zostały z białym tłem. Tło strony poprawnie przeszło na Ink w trybie ciemnym, ale blok tabeli został biały, a jasny tekst na nim był nieczytelny. Wyszło to dopiero przy realnym przełączeniu trybu i obejrzeniu zrzutu — sam fakt, że tło ramki nadrzędnej jest związane z tokenem, niczego nie gwarantuje.

**How to apply:** Przy każdej nowej ramce w tym pliku: albo `fills = []`, albo wiązanie z `Light/Surfaces/Content`. Zanim uznasz stronę za gotową, ustaw na niej jawnie tryb `Dark` (`setExplicitVariableModeForCollection`), zrób zrzut, **obejrzyj go**, a potem **wyczyść** jawny tryb przez `clearExplicitVariableModeForCollection` — nie ustawiaj jawnego `Light`, bo jawny tryb przypina cały podgraf i element przestaje reagować na motyw. Powiązane: [[figma-description-entity-escaping]], [[zebrani-figma-file-layout]].
