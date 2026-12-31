---
name: figma-pulapki-z-nowego-wygladu
description: Pułapki use_figma z budowy makiet nowego wyglądu (29.12) — prześwitujące powiadomienia, zmiana tekstu w przycisku, klony między stronami, limity zrzutów, kolejność trybów
metadata:
  type: reference
---

Potwierdzone 2026-12-29 w pliku Zebrani.pl:

- Komponent `Messages` ma rozmycie tła i półprzezroczyste wypełnienie, więc treść pod nim prześwituje. Dołóż nieprzezroczyste wypełnienie pod spód.
- Napis na przycisku zmieniaj przez `characters` węzła tekstu: `Text#809:2` to przełącznik (BOOLEAN), nie treść.
- Liczniki w zakładkach nadpisuj w instancji zagnieżdżonej, nie w zewnętrznej.
- `Tag` to zestaw wariantów: `importComponentSetByKeyAsync`.
- `createComponentFromNode` usuwa węzeł źródłowy.
- Klon ekranu z innej strony działa dopiero po `await strona.loadAsync()`.
- Ukrycie dziecka w rzędzie auto-layout przesuwa resztę; pomaga `primaryAxisAlignItems = 'MAX'`.
- Tryb jasny i ciemny ustawiaj na końcu, osobnym wywołaniem.
- Zrzut sekcji: najwyżej ok. 9000 px boku; `node.screenshot()` najwyżej 5 obrazów w jednym wywołaniu.
- `html_to_figma` zostawia luźne ramki w punkcie (0,0) strony; trzeba je przenieść albo usunąć.
- Szukanie napisu w makiecie: `page.loadAsync()` i ręczne przejście po `children`, bo zapytanie po typie pomija etykiety w instancjach przycisków.

Zob. [[figma-findallwithcriteria-omija-instancje]], [[figma-paint-opacity-silently-dropped]], [[figma-tryby-nie-utrwalaja-sie-wsadowo]].
