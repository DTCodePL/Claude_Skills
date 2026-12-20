---
name: zebrani-primeng-text-hover-brak-tokenu-koloru
description: Wariant [text] przycisku PrimeNG nie ma tokenu koloru hoveru, a walka o specyficzność ma dwie pułapki liczenia
metadata:
  type: project
---

PrimeNG 22 dla wariantu `[text]` maluje na hoverze `color: var(--p-button-text-<sev>-color)` —
TEN SAM token co w spoczynku. **Tokenu koloru najechania dla tego wariantu nie ma**, więc zmiana
barwy na hoverze musi zostać własną regułą CSS; „zrób to tokenem" jest tu niewykonalne.
Odczytane z wygenerowanego arkusza motywu w przeglądarce, nie z dokumentacji.

Reguła biblioteki `.p-button-text.p-button-secondary:not(:disabled):hover` ma specyficzność
**(0,4,0)** — `:not()` samo nie liczy się nigdy, ale jego argument (`:disabled`) liczy się zawsze.
Angular dokłada atrybut enkapsulacji, więc dwie własne klasy dają (0,4,0), czyli REMIS —
rozstrzygany kolejnością, a arkusz PrimeNG idzie PO stylach komponentu. Potrzebne są **trzy**
wystąpienia klasy (0,5,0) — a w arkuszu GLOBALNYM, gdzie Angular atrybutu nie dokłada, **cztery**. Warianty BEZ ustawionej severity trafiają na (0,3,0) i wygrywają już
przy dwóch — stąd objaw „hover działa na jednych linkach, na innych nie".

Druga strona tej samej monety: `:not(a):not(b)` liczy się DWA razy, `:not(a, b)` raz (specyficzność
najmocniejszego argumentu). Rozbicie wykluczeń na łańcuch podnosi regułę globalną o stopień i zaczyna
ona wygrywać z komponentowymi `text-decoration: none` — sprawdzone, podkreśliło całą kartę na `/design`.

**Why:** dwa razy w jednym zadaniu zdiagnozowałem „reguła jest zła", podczas gdy reguła była poprawna,
a przegrywała kaskadę; komentarz w kodzie twierdził, że wygrywa.

Kanoniczne miejsce tego stanu to dziś klasa `.zeb-link` w `src/styles.scss` (kontrakt odnośnika,
decyzja właściciela 2026-09-04: sam kolor, bez podkreślenia). Komponent go NIE powtarza.

**How to apply:** zanim uznasz, że stan hoveru „nie jest napisany", sprawdź w przeglądarce, czy
JEST i przegrywa. Przy `pButton [text]` licz `:not(:disabled)` jako pełny stopień. Powiązane:
[[zebrani-primeng-text-button-hover-border-jump]], [[zebrani-fe-primeng-first-minimal-custom-css]].
