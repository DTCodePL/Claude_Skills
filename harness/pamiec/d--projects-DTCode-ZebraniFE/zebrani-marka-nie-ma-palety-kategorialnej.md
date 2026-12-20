---
name: zebrani-marka-nie-ma-palety-kategorialnej
description: Ink i Jade to ta sama rodzina odcieni — z palety marki nie da się zbudować kategorialnej palety serii danych
metadata: 
  node_type: memory
  type: project
  originSessionId: 537de48d-6b9c-4716-951a-36e0ac74f560
  modified: 2026-08-18T18:06:46.582Z
---

Rampy `zebraniInk` i `zebraniJade` leżą w tej samej rodzinie odcieni (Ink 187–199°, Jade tuż obok). Zmierzone 2026-08-18 przy projektowaniu wykresów Pulpitu właściciela: **Jade 300 wobec Ink 300 w trybie ciemnym daje 1,15:1** — to jeden kolor, nie dwa. Wasabi jest wykluczone jako seria danych, bo użyte na dużej powierzchni przestaje znaczyć „CTA i nagroda". Marka **nie ma z czego zbudować palety kategorialnej** i dokładanie jej byłoby wprowadzeniem barw spoza systemu.

Rozwiązanie przyjęte zamiast palety kategorialnej:
- **jedna seria = jedna barwa** (Jade 500 w Light / Jade 300 w Dark) tam, gdzie słupki się nie stykają i każdy ma etykietę — kolorowanie osi kategorii to i tak błąd wizualizacji;
- **rampa sekwencyjna** tam, gdzie dane są uporządkowane: Light `Jade 200 → 400 → 500 → 800`, Dark `Jade 100 → 300 → 400 → 500` (odstępy sąsiadów 1,97 / 2,02 / 1,84 — najrówniejsze ze zbadanych);
- **szczelina 1 px w barwie karty** między sąsiadującymi segmentami plus obrys `--zeb-border` wokół całej belki. Progu 3:1 między czterema sąsiadami **nie da się spełnić z definicji** — trzy takie kroki wymagają rozpiętości 27:1 przy maksimum 21:1.

**Why:** Propozycja palety kategalnej Jade+Ink brzmiała rozsądnie i została zaakceptowana, zanim ktokolwiek ją zmierzył. Bez pomiaru weszłaby do makiet wykres, na którym dwie serie są nierozróżnialne.

**Gdzie te liczby teraz mieszkają.** Do 2026-08-24 nie nosil ich zaden dokument produktowy. Sa zapisane w `interfejsy/administrator/dashboard/README.md`, sekcja „Wykresy i barwy”, wraz z Jade 500/300 dla jednej serii i progiem 3:1 dla elementu graficznego. Dokument sam mowi, ze jest ich zapisem „dopoki nie powstanie dla nich szersze miejsce” — linkuj tam zamiast wyprowadzac je od nowa. **Nie zostaly przemierzone przy tym zapisie**, tylko przepisane; najslabiej umocowane jest 1,25:1 (czerwien wobec pomaranczu), bo pozostale trzy da sie odtworzyc z palety.

**How to apply:** Zanim zaproponujesz jakąkolwiek paletę serii danych, policz kontrast **w obu motywach** — nazwy tokenów z różnych ramp nie dowodzą, że barwy się różnią. To ta sama pułapka co [[zebrani-danger-text-nie-dziala-na-messages-error]]. Przy stopniach sygnału obowiązuje ten sam wniosek: czerwień i pomarańcz Aury różnią się luminancją o 1,25:1 (Light) i 1,22:1 (Dark), więc stopnia nie wolno oprzeć na odcieniu — niesie go kształt, waga i słowo. Powiązane: [[zebrani-slownik-poziomow-jest-zamkniety-i-zmierzony]], [[skill-tokens-are-stale]].
