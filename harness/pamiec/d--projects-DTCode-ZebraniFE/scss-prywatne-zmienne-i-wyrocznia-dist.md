---
name: scss-prywatne-zmienne-i-wyrocznia-dist
description: "SCSS w ZebraniFE — prywatne zmienne partiala jako `$-nazwa` (nie `$_nazwa`, stylelint kebab); czysty refaktor SCSS dowodzisz bajtowo identycznym buildem"
metadata:
  type: feedback
---

Bug #2943 (2026-11-10). Dwie rzeczy, które zadziałały i warto powtarzać:

1. **Prywatne zmienne partiala piszesz `$-nazwa`.** Sass traktuje prefiksy `-` i `_` tak samo (członek prywatny modułu), ale `stylelint-config-standard-scss` ma wzorzec kebab-case `scss/dollar-variable-pattern`, który dopuszcza wiodący `-` i odrzuca `_`. Krótkie prywatne nazwy usuwają też powód do funkcji pomocniczych typu `term($a, $b, $c, $minus)`, które wykonawca dodaje, gdy pełne nazwy z operatorami nie mieszczą się w 100 kolumnach (`scss/operator-no-newline-after` zabrania łamania po operatorze).

2. **Wyrocznia czystego refaktoru SCSS: skróty plików `dist`.** Przed korektą zapisz `find dist -type f \( -name '*.js' -o -name '*.css' \) | sort | xargs sha256sum`, po korekcie zbuduj ponownie i porównaj `diff`. Identyczny wynik dowodzi, że skompilowany CSS się nie zmienił, więc dowód wizualny (AFTER) nie wymaga powtórki. Komentarze SCSS nie trafiają do builda.

**Why:** audyt zaproponował `$_gift-*` — przeszłoby przez Sass, padłoby na stylelincie. Porównanie `dist` oszczędziło ponowny przebieg dowodu przeglądarkowego.

**How to apply:** w briefie refaktoru SCSS podawaj `$-` i każ zostawić kolejność deklaracji; wyrocznię `dist` zapisuj przed wysłaniem briefu. Powiązane: [[angular-primeng-testy-indeks]].
