---
name: zebrani-rzad-pieczatek-na-mobile
description: Rząd pieczątek ZAWSZE jest instancją komponentu; wariant Zawijanie=Nie to sztywne 476 px ze SPACE_BETWEEN i na mobile zawsze przycina
metadata:
  type: feedback
---

**Rząd pieczątek zawsze buduj z komponentu `Zebrani/PieczatkiRzad`** (set `1320:49953`, strona Components) — nigdy odczepioną ramką ani ręcznie zestawionymi instancjami `Zebrani/Pieczatka`. Polecenie właściciela z 2026-08-24.

**Why:** odczepiona ramka nie ma osi `Nadmiar`, `Zawijanie` ani `Stan`, więc żetonów zwinięcia `+N` nie da się na niej wysterować, a stany zastępcze wychodzą hackami — 8 wariantów `Widok=Waski` karty `Zebrani/ProgramCard/Pieczatki` miało odczepiony rząd, a wyszarzenie „Zakończony” było zrobione `opacity: 0.5` zamiast wariantu `Stan=Disabled`. Naprawione 2026-08-24: wszystkie 16 wariantów karty prowadzą rząd przez instancję.

**How to apply:**
- `Zawijanie=Nie` ma szerokość 476 px, `SPACE_BETWEEN` i `itemSpacing 0` — 10 slotów po 32 px to 320 px treści, więc w karcie mobilnej (296 px w środku) wylewa się i jest przycinane, a żeton `+N` na slocie 10 znika pierwszy. **Każdy rząd na ekranie mobilnym musi mieć `Zawijanie=Tak`** — dwa jawne rzędy `Rzad 1`/`Rzad 2` po 5 slotów `FILL`, skalują się do dowolnej szerokości. Patrz [[figma-siatka-zawijana-nie-daje-sie-wyjustowac]].
- Arytmetyka żetonów: `Przed` + pokazane zebrane = licznik, pokazane puste + `Za` = brakujące. Sprawdzaj w obie strony — łączna liczba slotów bywa poprawna mimo złego podziału (`Nadmiar=Oba` przy 14/20 miał `+5`/`+6`, poprawne to `+6`/`+5`).
- Podmieniając odczepioną ramkę na instancję: odczytaj sekwencję slotów, dobierz wariant po `Nadmiar`/`Stan`, wstaw instancję na ten sam indeks, `layoutSizingHorizontal = 'FILL'`, dopiero potem usuń starą. Żetony siedzą zawsze na slocie 01 (`Zebrany`) i 10 (`Brakujacy`) — jeśli oczekiwana pozycja żetonu nie zgadza się z wariantem, przerwij zamiast nadpisywać.
- Oś `Widok=Szeroki|Waski` karty istnieje, ale **ekrany mobilne nadal używają `Szeroki` z nadpisanym `Zawijanie=Tak`** — `Szeroki` sam przelicza się poprawnie na 328 px. Do rozstrzygnięcia, czy wpiąć `Waski`. Patrz [[figma-instancja-narzuca-geometrie]].
