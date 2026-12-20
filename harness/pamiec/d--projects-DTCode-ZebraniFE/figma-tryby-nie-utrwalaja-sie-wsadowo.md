---
name: figma-tryby-nie-utrwalaja-sie-wsadowo
description: setExplicitVariableModeForCollection nie utrwala sie w tym samym skrypcie co combineAsVariants ani przy wsadowym lataniu wielu wezlow naraz
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-11T19:19:54.588Z
---

Trzy zachowania `setExplicitVariableModeForCollection`, wszystkie ciche. Zmierzone przy budowie atomów formularza Owner Onboarding v2, 2026-08-11.

**Przeciążenie obiektowe gubi tryb dla pustej kolekcji zdalnej.** Wywołanie z obiektem kolekcji (wariant nieoznaczony jako `@deprecated`) po cichu nie zapisuje trybu dla `Collection 1` — zdalnej kolekcji o zerowej liczbie zmiennych, pochodzącej z tej samej biblioteki co `Zebrani PrimeNG`. Przeciążenie ze string-ID, mimo że oznaczone `@deprecated`, działa. Używaj string-ID.

**Nie utrwala się w tym samym skrypcie co `combineAsVariants`.** Trzeba osobnego, kolejnego wywołania `use_figma`. To dokłada się do znanej pułapki, że samo łączenie w zestaw gubi tryby — patrz [[figma-combineasvariants-gubi-tryby-i-nazwy]].

**Wsadowe łatanie wielu węzłów zapisuje tylko część.** W jednym skrypcie poprawiającym 13 węzłów utrwaliło się około pięciu; reszta wymagała kolejnego, odrębnego wywołania. Wzorzec powtarzalny w trzech następujących po sobie odczytach, mechanizm nieznany.

**Why:** Tryb ciemny wygląda na zbudowany do momentu przełączenia motywu, a zielony audyt uruchomiony w tym samym skrypcie co zapis potwierdzi stan, którego nie ma na dysku.

**Zawodzi też pojedynczo.** Nawet wywołanie dla jednej pary węzeł-kolekcja bywa nieutrwalone za pierwszym razem. Jedyny protokół, który okazał się pewny: **jedna para na wywołanie, natychmiastowy odczyt kontrolny, ponowienie do skutku** — w praktyce do dwóch ponowień.

**Sprzeczne diagnozy są normą.** Jeden wykonawca raportował, że działa wyłącznie przeciążenie ze string-ID, drugi — że wyłącznie obiektowe. Oba raporty były szczere. Nie rozstrzygaj tego z raportu; rozstrzyga wyłącznie własny odczyt stanu końcowego.

**Prawdopodobny mechanizm, ustalony 2026-08-11.** Z trzech kolekcji w bloku `DARK` realną robotę wykonuje **jedna**: `.../3732:46` („Zebrani PrimeNG", tryby Light `1569:0` / Dark `1572:5`) — tam leżą wszystkie zmienne semantyczne. `.../1572:1673` to zdezaktualizowana „Collection 1" o **identycznych identyfikatorach trybów**, a lokalna `19:17` nie jest przez te komponenty konsumowana w ogóle. Przy pierwszym zapisie Figma po cichu przekierowuje wpis z martwej kolekcji na żywą i klucz osiada dopiero za drugim razem — stąd „nie utrwala się za pierwszym razem". Ustawiaj wszystkie trzy pary, żeby odcisk zgadzał się z węzłami odniesienia, ale wiedz, która działa.

**`clone()` przenosi `explicitVariableModes` w komplecie.** Klonując wariant Dark nie musisz ustawiać trybów od nowa — sprawdź odczytem i pomiń blok. Zweryfikowane na czterech klonach.

**How to apply:** Zapis trybów rób **osobnym wywołaniem** `use_figma`, po połączeniu w zestaw, po jednej parze naraz. Potem **jeszcze jednym** wywołaniem odczytaj `Object.keys(node.explicitVariableModes)` i porównaj **wartości**, nie tylko liczbę. Jeśli któryś węzeł wypadł — powtórz i sprawdź ponownie. Powiązane: [[figma-zestaw-wariantow-nie-rosnie]], [[figma-green-audit-false-positives]].
