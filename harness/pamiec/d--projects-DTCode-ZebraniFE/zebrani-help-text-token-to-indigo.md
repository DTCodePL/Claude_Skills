---
name: zebrani-help-text-token-to-indigo
description: "help-text to severity help (rodzina success/info/warn/danger), a nie tekst pomocniczy — Indigo jest tam poprawne; do tekstów pomocniczych bierz secondary-text"
metadata:
  node_type: memory
  type: project
  originSessionId: 5fa56976-6baf-4dbc-9380-9c5683dfdd0b
  modified: 2026-08-23T21:56:13.901Z
---

**KOREKTA 2026-08-23 — pierwotna diagnoza była błędna, a jej uzasadnienie fałszywe dwiema drogami.**

`Semantic/text/help-text` to **severity `help`** — ta sama rodzina co `success` / `info` / `warn` / `danger`, czyli funkcjonalna paleta PrimeNG. To **nie jest** „tekst pomocniczy". Nazwa popycha ku złemu odczytaniu i właśnie na nim zbudowałem wniosek „nieprzemapowany defekt do naprawy".

Kolor spoza palety Ink + Cream + Wasabi + Jade jest tam **poprawny i zamierzony** — dokładnie tak jak zieleń w `success` czy czerwień w `danger`. Reguła „kolory tylko z palety marki" nie obejmuje palet funkcjonalnych; mówi o tym wprost `FE · Styling & Colors` w `CLAUDE.md` („`success` / `info` / `warn` / `danger` / `help` keep Aura's functional palettes").

**Co obaliło pierwotne uzasadnienie** (odczytane z zainstalowanej `@primeuix/themes/dist/aura`):

| Twierdzenie z pierwotnej notatki | Stan faktyczny |
| --- | --- |
| „pozostałość po Aurze, której primary to indygo" | domyślne `primary` Aury to **emerald** |
| (domyślnie zakładane) „w Aurze `help` to indygo" | w Aurze `help` to **purple** |
| (domyślnie zakładane) „`help` jest rolą semantyczną" | `help` występuje w Aurze **wyłącznie w `button`** — `tag`, `message`, `badge`, `toast` nie mają go wcale i nie zawierają ani purple, ani indigo |

Żadna z tych dróg nie prowadzi do Indigo — pochodzenie tej wartości pozostaje **nieustalone** (prawdopodobnie zestaw Community, z którego wywodzi się biblioteka, ale tego nie sprawdziłem). Nie dopisuj tu domysłu bez odczytu.

**KOREKTA DRUGA, ROZSTRZYGAJĄCA 2026-08-24:** biblioteka trzyma **Indigo 800 / Indigo 300** — czyli dokładnie to, co zdecydował właściciel. Pierwotny wpis „800/300" był więc prawdziwy co do wartości, choć postawiony bez dowodu. Korekta poniżej („biblioteka trzyma 700/400") **jest błędna** — pochodziła z odczytu przez plik konsumujący, który zwraca migawkę sprzed ostatniej publikacji; patrz [[figma-konsument-zwraca-migawke-publikacji]]. Zostawiam ją jako zapis drogi, bo pokazuje, jak spójny i całkowicie fałszywy potrafi być taki odczyt.

**KOREKTA PIERWSZA, NIEAKTUALNA — wartości poniżej NIE są z biblioteki.** Wpisałem tu wcześniej „biblioteka niesie `help-text` = light-dark(Indigo 800, Indigo 300)". To fałsz i źródło błędu, który wszedł potem do briefu i zatrzymał całe zadanie. **Odczyt z pliku** (`importVariableByKeyAsync` + rozwiązanie aliasów, 2026-08-24): biblioteka trzyma **stopień 700 w Light i 400 w Dark** dla wszystkich pięciu ról `Semantic/text/{success,info,warning,help,danger}-text`. Kontrola metody w tym samym odczycie: `primary-text` = Wasabi 800/300 i `accent` = Jade 500/300, oba zgodne z kodem.

**800/300 to decyzja właściciela** („jednolita rampa"), której biblioteka jeszcze nie odwzorowuje — nie jej stan. Zamieniłem rozstrzygnięcie w pomiar i podałem je dalej jako fakt.

**Stan faktyczny biblioteki:** `help-text` = `light-dark(Indigo 700 #4338ca, Indigo 400 #818cf8)`, ustawiony 2026-08-23 razem z pozostałymi czterema rolami severity. Właściciel rozstrzygnął, że **kod idzie za biblioteką na Indigo**, co oznacza przemapowanie rodziny `help` w `button` z purple na indigo. Skutek uboczny: zmienia się wygląd **wypełnionego** przycisku `help`, który kontrast spełniał i przed zmianą — to zmiana wizualna, nie naprawa.

**Co z pierwotnej notatki zostaje w mocy:** do **tekstów pomocniczych** używaj `Semantic/text/secondary-text` (Ink 600, key `b6c59424c164ac5a7d4e555a49daa1a54e803d98`). Prescription była dobra, diagnoza nie — `help-text` nigdy nie był kandydatem na tekst pomocniczy, więc nie było czego „naprawiać".

**Why:** nazwa tokenu nie mówi, jaką rolę pełni. Dwie tury pod rząd wyciągnąłem z nazwy zły wniosek — tu (`help-text` ≠ tekst pomocniczy) i przy `danger-text` na `messages/error` (patrz [[zebrani-danger-text-nie-dziala-na-messages-error]], gdzie pasująca para nazw też okazała się parą, której nic nie tworzy). Do tego dołożyłem **przyczynę** („pozostałość po Aurze") bez odczytania Aury — a wymyślone uzasadnienie utrwala błąd skuteczniej niż sam błąd, bo brzmi jak dowód.

**How to apply:** zanim uznasz wartość tokenu za defekt, ustal jego **rolę** — odczytaj konsumentów i sprawdź, czy należy do palety funkcjonalnej, czy do marki. Jeśli formułujesz przyczynę („to pozostałość po X"), **zweryfikuj X odczytem**, a jeśli nie możesz — napisz „pochodzenie nieustalone". Pokrewne: [[skill-tokens-are-stale]], [[zebrani-warstwa-semantyczna-w-bibliotece]], [[wcag-threshold-scope-before-patch]], [[brief-nie-awansuj-jednego-pomiaru-na-regule]]
