---
name: zebrani-messages-nie-uniesie-paska
description: Messages z biblioteki ma jedną linię tekstu i nieusuwalny krzyżyk — nie nadaje się na pas z nagłówkiem i działaniem
metadata: 
  node_type: memory
  type: reference
  originSessionId: e878aa18-03f4-4bc8-a217-8e1f45676f3d
  modified: 2026-09-07T08:14:40.604Z
---

Komponent `Messages` z `Primeng Design system (Zebrani)` (setKey `facfd69ceea67fed37b0265747e85fbbfc2e8204`)
ma **dokładnie troje dzieci**: ikonę severity, **jedną linię tekstu** i instancję `times`.
Osie zestawu to wyłącznie `Severities` (Info/Success/Warning/Error) i `Type` (Message/Toast/Inline)
— **żadnej właściwości logicznej**, więc **krzyżyka nie da się wyłączyć w komponencie**
(na instancji można ukryć dziecko, ale to nadpisanie, nie rozwiązanie).

Skutek: `Messages` **nie uniesie** komunikatu z nagłówkiem, treścią i przyciskiem akcji,
ani komunikatu, którego z założenia nie wolno zamknąć. W kodzie `p-message` przyjmuje treść
przez projekcję i takie rzeczy unosi — makieta biblioteczna jest uproszczona i tego nie odwzorowuje.

**Sprawdzone wartości do odtworzenia wyglądu `Messages`** (2026-09-07): padding 24, odstęp 16,
promień 8, `counterAxisAlignItems = MIN`, bez obrysu; tło `Semantic/utility/warning-transparent`
(key `22feab3368455d9990df6754734b68ccb1bbf875`) i `danger-transparent`
(key `9747be8337da49ac8758830a73f3a17ccd7f8f34`); tekst `Semantic/text/default-text`
(key `0616f37707cc6721b1e5bbac995aa6a235be69f0`) 16/24; ikony `exclamation-triangle`
(`4373d74dc60005c40871b1e39dee084b000b4420`) i `times-circle` (`6bfc16459650fa29c6817663d6398d3d6f88d05d`).

**Pułapka przy dowodzie trybu ciemnego.** `warning-transparent` w Light jest aliasem do
`Orange/Orange-50` (nieprzezroczysty), a w Dark to pomarańcz z **alfą 16%**. Zrzut ciemnego wariantu
stojącego samotnie na płótnie strony pokazuje biały tekst na jasnym tle i **wygląda jak defekt
kontrastu, którym nie jest** — przezroczyste tło przejmuje kolor płótna. Dowód rób dopiero po
osadzeniu na ciemnej powierzchni powłoki. Powiązane: [[zebrani-tokeny-transparent-sa-nieprzezroczyste]],
[[figma-render-nie-jest-dowodem]].

**Why:** Reguła „najpierw PrimeNG" każe sięgnąć po `Messages`, a jego ograniczenia widać dopiero
po odczytaniu dzieci wariantu — nie po nazwie ani po zrzucie.

**How to apply:** Zanim zaplanujesz komunikat z nagłówkiem albo z akcją, przeczytaj dzieci wariantu
`Severities=Warning, Type=Message`. Jeśli potrzebujesz więcej niż jednej linii, złóż własny pas
z tych samych atomów i tokenów co wyżej — tak powstał `Zebrani/AccountNotice` (PBI #1958).
