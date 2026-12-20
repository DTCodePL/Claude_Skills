---
name: zebrani-brak-tokenu-powierzchni-odwroconej
description: "Para surfaces/inverse + text/on-inverse powstała 2026-08-24 i czeka na publikację; inverse-text to NIE jej połowa — to biel na trwale ciemnym prymitywie, 102 konsumentów"
metadata:
  node_type: memory
  type: project
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-24T08:38:23.149Z
---

**ROZWIĄZANE 2026-08-24 — para istnieje, ale czeka na publikację biblioteki.**

| token | Light | Dark | Para |
| --- | --- | --- | --- |
| `Semantic/surfaces/inverse` | Ink 950 `#0c1c1c` | Cream 50 `#fffdf9` | **17,25:1 w obu trybach** |
| `Semantic/text/on-inverse` | Cream 50 `#fffdf9` | Ink 950 `#0c1c1c` | |

Wzorzec „aktywna pastylka / ciemne CTA / pasek dolny" jest odtąd wykonalny z tokenów. **Dopóki biblioteka nie zostanie opublikowana i aktualizacja przyjęta w pliku produktu, plik ten tokenów nie widzi** — patrz [[figma-konsument-zwraca-migawke-publikacji]].

---

**`Semantic/text/inverse-text` NIE jest połową tej pary. Nie „napraw" go po raz kolejny.**

Nazwa sugeruje odwracanie się z motywem. Nie odwraca się i **nie powinien**: jego 102 konsumentów (`Logged/Owner/Onboard` 72, `Logged/Owner/Customers` 30) stoi na tle przypiętym do **surowego prymitywu `Zebrani/Ink/800`**, ciemnego w OBU trybach. Biel w obu trybach jest tam poprawna.

Zmierzone, gdy mimo to zmieniono go na wartość odwracającą się (Cream 50 / Ink 950) — zapis cofnięto przed publikacją:

| Powierzchnia | Light | Dark przed | Dark po |
| --- | --- | --- | --- |
| `Ink/800` — aktywna pozycja menu | 11,72 | 11,91 | **1,47** |
| `surfaces/band` — pastylka inicjałów | 1,13 | 17,52 | **1,00** |
| `surfaces/raised` — licznik `ring/current` | 1,00 | 11,91 | **1,47** |

Dwie ostatnie pozycje są **zepsute niezależnie, już 2026-08-24 w trybie jasnym** (1,13 i 1,00) — to osobne defekty pliku produktu, nie skutek tej zmiany.

**Migracja `SidebarItem` na `surfaces/inverse` jest możliwa, ale to ZMIANA WYGLĄDU, nie naprawa długu.** W trybie ciemnym aktywna pozycja przestałaby być dyskretnym Ink 800, a stała się jasną kremową pastylką. Właściciel tego nie zatwierdził; do rozważenia osobno.

**Why — najważniejsza lekcja:** wykonawca zaraportował „zero konsumentów", opierając się na pełnym skanie **biblioteki** i czterech stronach produktu. Na tej liczbie oparto decyzję właściciela. **Liczba konsumentów w bibliotece nie mówi o tokenie NIC** — kit modeluje komponenty, nie ekrany, więc role właściwe produktowi mają tam z definicji zero. Kontrprzykład z tego samego przelotu: `text/accent` ma **0** konsumentów w bibliotece i **~2368** w produkcie.

**How to apply:** „zero konsumentów" wolno napisać dopiero po skanie **obu plików w całości** (~42 strony produktu) — albo z jawną deklaracją, ile stron pokryto. Zera na niepełnym skanie oznaczaj jako „zero na przeskanowanych". **Inwentaryzacja konsumentów jest warunkiem wstępnym zmiany wartości, nie krokiem po niej.** I nie myl „nieużywany" z „niepotrzebny" — `inverse-text` wyglądał na martwy i okazał się żywy, a `forms/filled-background` ma zero po obu stronach, ale jest rolą czekającą, nie śmieciem.

Powiązane: [[zebrani-warstwa-semantyczna-w-bibliotece]], [[zebrani-surface-tokens-light-inversion]], [[figma-konsument-zwraca-migawke-publikacji]], [[brief-nie-awansuj-jednego-pomiaru-na-regule]]
