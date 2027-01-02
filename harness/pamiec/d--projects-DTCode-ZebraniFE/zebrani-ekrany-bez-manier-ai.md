---
name: zebrani-ekrany-bez-manier-ai
description: "TWARDE: każdy projekt wyglądu przechodzi przez zasady anty AI slop przed Figmą i kodem: bez strzałek w przyciskach, nagłówek w jednym kolorze, bez „·” jako rozdzielacza"
metadata:
  node_type: memory
  type: feedback
---

Każdy ekran, także narysowany przez Astrę i już zaakceptowany, przed przeniesieniem do Figmy i kodu przechodzi przez `D:\projects\DTCode\Dokumentacja\Wizualizacje\Instrukcje\AI-Slop.md` (rozdział 9 mówi, co dotyczy aplikacji). Przycisk nie ma strzałki ani innej ikony, która wygląda jak znak z klawiatury (także `pi-arrow-*` z PrimeIcons), a nagłówek ma jeden kolor. Informacji nie rozdziela „·”.

**Why:** właściciel, 2027-01-01, przy ekranach sprzedaży (#4274): „przepuść też przez nasze zasady anty ai slopowo, bo np mamy ascii ikonki w przyciskach. Albo mamy naglowek z kawalkiem tekstu w innym kolorze”. Od 2027-01-02 („Wszystko tak”) zakaz dwukolorowego nagłówka obowiązuje też na stronach klientów, AI-Slop.md jest już zmieniony.

**How to apply:** zakazy wpisuj już w brief dla projektanta, a gotowy prototyp policz skryptem (wzór: `_robocze\zebrani-sprzedaz\slop.mjs` i `zasady-anty-slop.md`, folder ma `.zachowaj`). Pozostałe ekrany Zebranych czyści #4405, nie poprawiaj ich przy okazji innego zadania. Zobacz [[zebrani-koncepcje-wygladu-tylko-astra]], [[teksty-jedno-zdanie]], [[zebrani-ikony-tylko-z-primeicons-community]].
