---
name: zebrani-pierscien-fokusu-przykleja-sie
description: Pierścień :focus-visible utrzymuje się po programowym powrocie fokusu, więc objaw widać dopiero po wcześniejszym kontakcie z klawiaturą — świeża sesja samą myszą go nie odtwarza
metadata:
  type: feedback
---

Gdy `@angular/aria` po zamknięciu menu oddaje zaznaczenie PROGRAMOWO na przycisk otwierający, Chrome zachowuje na nim `:focus-visible` — ale tylko wtedy, gdy wcześniej w tej karcie padło jakieś zdarzenie klawiatury. Świeża strona, cała interakcja wyłącznie myszą: `fv=false`, pierścienia nie ma. Ta sama sekwencja po jednym `Escape` albo `Tab`: `fv=true` i pierścień zostaje przez kolejne interakcje myszą.

**Why:** próbując odtworzyć zgłoszenie „czasem pojawia się ramka", pomiar na świeżej stronie samą myszą dał czysty wynik i wyglądał na dowód, że defektu nie ma. Objaw był realny — brakowało tylko kroku klawiaturowego w scenariuszu. „Czasem" ze zgłoszenia użytkownika oznaczało dokładnie to.

**How to apply:** scenariusz odtwarzający lepki pierścień fokusu MUSI zaczynać się od kontaktu z klawiaturą (Tab albo Escape), a dopiero potem iść myszą. Dowód poprawki rób różnicowo w tej samej chwili: zmierz stan z poprawką, zdejmij jej hak (np. `el.removeAttribute(...)`) i zmierz ponownie — inaczej nie odróżnisz „poprawka działa" od „przeglądarka i tak nie pokazałaby pierścienia". Patrz [[zebrani-focus-visible-niekonsekwentny-po-roving-tabindex]] i [[figma-render-nie-jest-dowodem]].
