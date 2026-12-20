# Kroki 2–3 — Przypadki: wyliczanie, przegląd, standalone

## Krok 2 — Przeanalizuj zadanie i wylicz WSZYSTKIE przypadki

Cel: **100% pokrycia przypadków użycia**. Zbierz kontekst z rozmowy, diffa (`git diff`, `git log -1 -p`), zmienionych plików, opisu feature'a. Następnie wypisz przypadki, przechodząc przez **każdą** kategorię (pomiń tylko ewidentnie nie dotyczące — i powiedz, że pominąłeś):

- **Happy path** — główny scenariusz sukcesu i poprawne warianty.
- **Ścieżki alternatywne** — inne poprawne drogi do celu.
- **Walidacja wejścia** — pola puste/wymagane, za krótkie/za długie, zły format, znaki specjalne, biały znak, PL/Unicode, wstrzyknięcia (`<script>`, SQL-like).
- **Wartości brzegowe** — min, max, min-1, max+1, 0, granice dat/kwot/ilości.
- **Dane negatywne / błędne** — niespójne kombinacje, nieistniejące rekordy, złe ID.
- **Stany puste** — brak danych, pusta lista, pierwszy raz, brak wyników.
- **Uprawnienia i autoryzacja** — role, brak dostępu, niezalogowany, wygasła sesja/token, cudzy zasób.
- **Stany i konfiguracja** — feature flagi, ustawienia konta/projektu, plany/subskrypcje, zależności konfiguracyjne.
- **Błędy zewnętrzne** — timeout, 4xx/5xx zależnego API, brak sieci, padnięcie integracji (płatności, WhatsApp, KSeF).
- **Idempotencja / podwójne akcje** — podwójny submit, ponowne wysłanie, równoległe edycje.
- **Persystencja** — odświeżenie, powrót, ponowne wejście — czy stan się utrzymuje.
- **Lokalizacja / i18n** — jeśli wielojęzyczne (PL/EN/RU/UA).
- **Wydajność / wolumen** — duże listy, paginacja (jeśli dotyczy).

Dla każdego przypadku zanotuj: priorytet (high = krytyczny/happy path głównej ścieżki, medium = istotny, low = edge), kategorię (tag/folder), oczekiwany rezultat.

## Krok 2b — Przejrzyj to, co już jest w QA Sphere (zostaje / aktualizacja / `[Removed]`)

Zestaw nie zaczyna od zera: obszar, którego dotyczy zadanie, zwykle ma już przypadki, a zmiana mogła część z nich
unieważnić. **Zakres przeglądu** to foldery obszaru funkcjonalnego zmiany — całe poddrzewa — które wskazuje architekt
(`qas.py context --review-folder <id>`; w `context.json` lista `existing[]` z pełną treścią każdego przypadku). Każdy
przypadek z `existing[]` dostaje **dokładnie jeden werdykt** w `review[]` (`seq`, `verdict`, `reason`):

| Werdykt  | Kiedy                                                                                                                                                                                                                          | Co dalej                                                                                                                         |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------- |
| `keep`   | opisuje zachowanie, które nadal obowiązuje, a treść (kroki, dane, napisy, trasy, konta, warunek wstępny) zgadza się z kodem i dokumentacją `zatwierdzony`                                                                         | nic                                                                                                                              |
| `update` | ten sam cel testu, ale zmieniła się treść: napis, trasa, krok, dane, konto, warunek wstępny albo wymaganie (np. dopisanie PBI do `requirements`)                                                                                 | wpis w `updates[]` — pełna podmiana list wg Kroku 6.4, punktem wyjścia jest treść z `existing[]`                                   |
| `retire` | zachowania już nie ma albo zastąpiło je inne, którego ten przypadek nie opisze po aktualizacji (inny cel testu); duplikat innego przypadku (zostaje lepszy); przypadek oparty na dokumencie `wycofany`                            | wpis w `retire[]` z powodem i `replacedBy` — klucze nowych przypadków albo `seq` istniejących, które przejmują jego pokrycie |

**Nie wycofujesz:** przypadku, który dziś nie przechodzi przez znany defekt (opisuje zachowanie poprawne — tester
oznacza go jako nieudany); przypadku tylko dlatego, że jest stary, ASCII-only albo inaczej sformułowany (starsze
zestawy zostają, jak są); przypadku spoza zakresu przeglądu — taki trafia do raportu, nie do `retire`
(`qas.py lint --context` odrzuca wpis `retire` spoza `existing[]`). Przypadek typu `filled` (wygenerowany
z szablonu) przyjmuje w `update_test_case` wyłącznie `priority` — oznaczenie `[Removed]` i każda inna zmiana
idą na jego szablonie.

**Brakujące** to pozycje listy z Kroku 2, których nie pokrywa żaden przypadek `keep` ani `update` — tylko one idą do
`testCases`. Pozycja pokryta aktualizacją nie dostaje drugiego, nowego przypadku.

**`[Removed]` zamiast usunięcia.** QA Sphere nie usuwa ani nie przenosi przypadków przez API — ani REST, ani MCP
(zmierzone 2026-10-13 na ZEB/612: `PATCH` z `folderId` zwraca 200, podbija `version` i zostawia folder; MCP
`update_test_case` nie przyjmuje `folderId`; usuwania nie ma w żadnym z nich). Dlatego `qas.py retire` przypadek
**oznacza** — tag `[Removed]` i prefiks tytułu `[Removed] `, bez zmiany treści i bez przenoszenia (decyzja
właściciela 2026-10-13) — i wypisuje adresy oznaczonych przypadków. Przypadku z tym oznaczeniem się nie wykonuje;
jeśli ma zniknąć z rejestru, usuwa go człowiek w UI QA Sphere (filtr po tagu `[Removed]`). Przypadki oznaczone
`[Removed]` są poza zakresem kolejnych przeglądów. Bez skryptu (claude.ai) to samo robi `update_test_case`
z samym `title` i `tags` (pełna lista tagów z odczytu + `[Removed]`). Tag z nawiasami QA Sphere przyjmuje bez
zmiany pisowni (próba 2026-10-13 na ZEB/612, stan przywrócony).

## Krok 3 — Napisz test casy jako STANDALONE (reguły treści)

Wykonalne przez osobę, która **pierwszy raz widzi aplikację**. Wszystko po **polsku**. Obowiązkowo:

- **Tytuł** — konkretny, zorientowany na rezultat: _"<Aktor> powinien <rezultat>, gdy <warunek>"_.
- **Precondition** — pełne, samowystarczalne: środowisko/URL; wymagane konto i rola + jak je zdobyć/dane logowania; konfiguracja krok po kroku (jak co ustawić); konkretne dane testowe.
- **Kroki** — każdy = **akcja** + **dokładne dane wejściowe** (realne wartości) + **oczekiwany rezultat kroku**. Ostatni krok = jasny **finalny output** (dokładny komunikat, stan, wartość, przekierowanie).
- Bez założeń „user wie jak". Trzeba coś skonfigurować → podaj instrukcję.
- Dane wej/wyj **wprost** (np. „NIP: `123-456-78-90`", „Oczekiwany komunikat: _Nieprawidłowy NIP_").
- **Polskie znaki pisz normalnie** — ogonki, „cudzysłowy", myślnik `—`. Zmierzone 2026-09-22: przechodzą bez strat przez MCP i przez REST. Nie dopisuj już zdania o „ograniczeniu QA Sphere"; starsze zestawy są ASCII-only z tego powodu i **zostają, jak są** — nie przepisuj ich.
