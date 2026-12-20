---
name: figma-measure-text-before-fixed-width
description: "Zanim ustawisz FIXED width tekstu, żeby wymusić zawijanie — zmierz jego naturalną szerokość"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2ba3c47-6bea-4928-8edb-49fb2a648c07
  modified: 2026-08-03T17:23:31.370Z
---

Ustawiając w Figmie tekstowi `layoutSizingHorizontal='FIXED'` po to, by zawinął się na N linii, **najpierw zmierz jego naturalną szerokość jednoliniową** (`textAutoResize='WIDTH_AND_HEIGHT'` → odczytaj `width`), a dopiero potem dobierz wartość. Szerokość „na oko" wpisana do specyfikacji rozjeżdża cały układ w drugą stronę, niż zakładasz.

Przykład, na którym to wyszło (stopka publiczna, 2026-08-03): kazałem ustawić taglinowi 340 px, licząc na dwie linie po 20 px. Naturalna szerokość tego łańcucha to **338 px** — tekst został jedną linią, kolumna marki spadła ze 140 na 68 px i przestała się wyrównywać z sąsiednimi. Poprawna wartość to 227 px; przedział 210–330 daje dwie linie, ale 240–330 zostawia sierotę w drugiej linii.

Drugi wariant tego samego błędu: **kontener FIXED szerszy niż jego najszersza zawartość tworzy dziurę**. Kolumnę marki ustawiłem na 400 px pod nieistniejący tagline 340 — realnie najszerszy element miał 227 px, więc 173 px kolumny zostało puste i między marką a kolumną linków zrobiła się przerwa ~290 px, czyli dokładnie ten defekt, który usuwaliśmy. Po zwężeniu do 320 px kolumny wyszły 320/392/392.

**Why:** Obie liczby przeszły przez „build" bez błędu — Figma nie protestuje, gdy FIXED width jest bez sensu. Wychodzi to dopiero na zrzucie, a zrzut łatwo obejrzeć pobieżnie i uznać, że skoro wysokości się zgadzają, to jest dobrze.

**How to apply:** W briefie dla subagenta nie podawaj szerokości zawijania jako liczby — podaj **kryterium** („dwie linie, bez sieroty") i każ zmierzyć punkty łamania. Do każdego kontenera FIXED dopisz sprawdzenie `container.width − max(child.width)` i próg, powyżej którego ma to zgłosić. Powiązane: [[zebrani-figma-file-layout]].
