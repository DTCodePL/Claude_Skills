---
name: zebrani-tokeny-transparent-sa-nieprzezroczyste
description: Tokeny *-transparent to warstwa stanu wg Aury; biblioteka miała je w Dark błędnie jako nieprzezroczysty stopień 900 — naprawa to alfa 16 procent
metadata: 
  node_type: memory
  type: project
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-21T11:57:43.731Z
---

`Semantic/utility/*-transparent` w bibliotece Zebrani **nie niosły przezroczystości**. Rozwiązane 2026-08-21, `a=1` na każdym kroku łańcucha, w obu trybach — np. `danger-transparent @Dark -> Red/Red-900 = rgba(127,29,29, a=1)`, a `@Light -> Red/Red-50`.

**Rola tokenu nie jest tym, na co wygląda.** To **warstwa stanu** przycisku `Style=Text|Outlined, State=Active` (9 wariantów na severity) oraz tło komponentu `Message` (3 na severity) — nie tło plakietki. Aura definiuje ją jako `color-mix(in srgb, {red.400}, transparent 84%)`, czyli **alfę**. Biblioteka nie odziedziczyła konwencji nazewniczej, tylko **źle zaimplementowała wartość**: nazwy `*Transparent` w Aurze w ogóle nie ma, to nazwa własna Zebrani.

**Prawdziwym defektem była chroma, nie luminancja.** `Red-900` ma rozpiętość kanałów 98 przy rozpiętości powierzchni 22. Luminancja ledwie drgnęła (1,19 → 1,12) — zapadło się wysycenie. Dlatego czytało się jak płyta, a nie jak tint.

**Naprawione 2026-08-21** w pliku biblioteki `ngiTFSOqqH6zqnAGKZT3pd` (*Primeng Design system (Zebrani)*, kolekcja `Zebrani PrimeNG`, 151 zmiennych COLOR, tryby Light/Dark). Pięć tokenów, wyłącznie tryb ciemny, regułą `{severity}-500 @ alfa 0,16`. Uwaga na nazwy: jest **`warning-`**, nie `warn-`; `help-` istnieje; **`contrast-transparent` nie istnieje**.

**Why:** droga „alias do ciemniejszego nieprzezroczystego stopnia rampy" jest **niewykonalna** — rampy funkcyjne kończą się na `900`, więc wymagałaby nowego prymitywu. Jedyną drogą jest alfa. Krycie w tej kolekcji **działa**: `primary-transparent` trzyma `a=0,18` od dawna i był wzorcem naprawy. Teza „w tym pliku nie ma zmiennych z alfą" jest fałszywa.

**How to apply:** zanim rozstrzygniesz cokolwiek o tokenie odziedziczonym po Aurze, **zajrzyj do `node_modules/@primeuix/themes`** — to jedyne miejsce z jednoznaczną odpowiedzią, czym ten token miał być. Progu `3:1` do tintu **nie stosuj**: to warstwa stanu, która zawsze niesie ikonę i tekst, a w trybie jasnym mierzy 1,03–1,10:1 i zawsze tak było — patrz [[wcag-threshold-scope-before-patch]]. Zmiana w bibliotece działa w plikach zależnych **dopiero po publikacji**, a publikacja zmienia wygląd każdego `Message` i każdego aktywnego przycisku tekstowego w trybie ciemnym.

**Zostały dwa niezałatane defekty.** Etykietą na tym tincie jest `Semantic/text/{severity}-text`, nie `default-text` — i **cztery z pięciu severities łamią `4,5:1` w trybie ciemnym niezależnie od tej naprawy**, bo siedzą na stopniu `400` zamiast `300`; patrz [[zebrani-danger-text-nie-dziala-na-messages-error]]. Osobno `secondary-transparent` ma defekt **odwrotny**: Jade-900 na Ink-800 daje 1,05:1, czyli jest praktycznie niewidoczny. Powiązane: [[figma-paint-opacity-silently-dropped]].
