---
name: zebrani-kontrast-mierz-na-najgorszej-powierzchni
description: "Kanoniczny zbiór powierzchni do pomiaru kontrastu w Zebrani — pomiar na content zaniża naruszenie i przepuszcza złe warianty; band nigdy nie jest najgorszy"
metadata:
  node_type: memory
  type: project
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T21:56:54.391Z
---

Kontrast w tym projekcie mierz **na najgorszej powierzchni, nie na domyślnej**. Zbiór ustalony i zweryfikowany pomiarem w przeglądarce 2026-08-23:

| Motyw | Powierzchnie |
| --- | --- |
| Light | `raised` (Cream 50), `content` (Cream 100), **`chrome` (Cream 300)** ← zwykle najgorsza, `highlight` (Wasabi 100, nieprzezroczysty) |
| Dark | `raised` (Ink 800), `content` (Ink 900), `chrome` (Ink 950) **oraz tint `highlight` spłaszczony nad każdą z tych trzech** ← zwykle najgorszy |

`band` **pomijaj świadomie**: ma `kod: null` w `FIGMA_TOKEN_MAP` (rola istnieje tylko w Figmie), a wartościami (Cream 200 / Ink 950) leży między pozostałymi — **nie zmienia ani jednej liczby**. Prawdziwe osie rozrzutu to `chrome` vs `content` (~1,3×) i obecność tintu `highlight` w Dark (~1,14×), a nie liczba powierzchni.

**Mierz szerzej niż kod z 2026-08-23.** Żaden layout nie maluje jeszcze `--p-content-chrome-background` — powłoki są szkieletowe. Ale `UI-LAYOUT-ZALOGOWANY` i `DEC-PRZEWIJANIE-ZALOGOWANY` stawiają na chrome nagłówek, menu i stopkę, czyli miejsca, w których stoją przyciski. Pomiar tylko na `content` **przepuściłby** wariant Jade dla `button.link` (5,57 ✓ na treści, **4,36 ✗ na chrome**).

**Why:** ten sam błąd wrócił trzy razy, ostatnio w briefie, który **w tym samym akapicie przed nim ostrzegał**. Wpisałem tam trzy liczby zmierzone na najkorzystniejszej powierzchni: Dark `danger` 1,84 zamiast 1,61 (pominięty tint), `button.link` 1,46 zamiast 1,11 (pomiar z `raised`), a `extended-tokens.ts` w 2026-08-23 deklarował dla `accent-text` „5,75:1" — wartość z `content`. Liczba z jednej powierzchni wygląda tak samo autorytatywnie jak najgorsza z ośmiu; **zaniża naruszenie**, więc łatwo uznać problem za mniejszy, niż jest, albo przyjąć wariant, który realnie nie przechodzi.

**How to apply:**

1. Pomiar rób **w przeglądarce** (`ng serve`, `/design/kolory`, oba motywy, wartości rozwiązane przez przeglądarkę), rachunek offline traktuj jako kontrolę krzyżową. Tinty **spłaszczaj nad podłożem** — patrz [[zebrani-tokeny-transparent-sa-nieprzezroczyste]].
2. Przy każdej liczbie **nazwij powierzchnię**, z której pochodzi. Bez nazwy liczba jest bezużyteczna.
3. Po naprawie **dołóż pary bramkujące** do `contrast-pairs.ts` (+ spec) i potwierdź, że realnie się renderują, a nie są cicho pomijane — inaczej naprawa nie jest broniona przed regresją.
4. Sprawdź **zapas nad progiem**, nie tylko sam fakt przejścia. `700/400` dla obrysów `outlined` przechodzi z zapasem 0,74–0,77 pkt — to nie jest wartość „poprawna", tylko „najciemniejszy stopień, który jeszcze przechodzi". Jedno przyciemnienie `chrome` zabiera ten zapas.
5. Próg dobieraj **wg roli**, nie wg nazwy tokenu — patrz [[wcag-threshold-scope-before-patch]].

Pokrewne: [[brief-nie-awansuj-jednego-pomiaru-na-regule]], [[zebrani-wasabi-na-torze-jest-niewidoczny]], [[skill-tokens-are-stale]]
