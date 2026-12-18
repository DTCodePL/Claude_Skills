# Uzupełnienia projektu Zebrani do faz 2–6

Czytasz sekcję fazy razem z plikiem tej fazy (mapa: `SKILL.md` projektu, sekcja «Mapa czytania»). Poszczególne punkty mówią, do którego miejsca pliku fazy się odnoszą.

## Faza 2 — Zebrani

### Pkt 4a «Potok zamiast szeregu» w `faza-2-fale.md` — notatka (na końcu punktu)

   W #2913 przez 75 % aktywnego czasu w tle działało dokładnie jedno zadanie.

### Routing — Walidacja wykonawców, notatka (po zdaniu o odbiorze architekta)

W #2913 wykonawcy wywołali `dotnet test` ok. 37 razy, a pełny zestaw trwa
12–13 min.

### Routing — Brief krótki, notatka (na końcu akapitu)

W #2913 trzy kontynuacje kosztowały ok. 1,7 h.

## Faza 3 — Zebrani

### Dowód w przeglądarce — logowanie (po ścieżce scenariusza w poleceniu)

Gdy scenariusz loguje, do polecenia podajesz też `BC_LOGIN`/`BC_PASSWORD` (konta demo).

## Faza 4 — Zebrani

Brak uzupełnień.

## Faza 4b — Zebrani

### Lokalny sygnał jakości (zamiast pierwszego zdania akapitu)

**Lokalny sygnał jakości z 2026-09-23** (3 etapy: PBI #2282 +
DomSztukiFE ×2) wspierał recenzje Spark/Gemini.

### Bramka końcowa — warunek (początek akapitu, przed słowami «**po** recenzjach etapów»)

Gdy feature dotyka uwierzytelniania i sesji, płatności (Stripe), PIN-u
sprzedawcy, migracji danych, naliczania pieczątek i nagród, jednorazowych
kodów albo limitów prób,

### Bramka końcowa — przebiegi sekwencyjne (zamiast zdania o sekwencyjności)

Przy sygnale ostrzegawczym albo bez odczytu idą **sekwencyjnie**: w PBI
#1603 dwie równoległe bramki na dużym diffie wyczerpały okno Plus.

### Bramka końcowa — opłacalność (zamiast zdania «Bramka raz na feature łapie defekty…»)

Bramka raz na feature się opłaca — na PBI #2137, po dwóch recenzjach Sola,
ówczesna bramka (Astra) znalazła pięć realnych defektów (podwójny POST,
pominięte odświeżenie kart, `retryAfterSeconds` poza zakresem, zawieszone
żądanie po błędzie ładowania nakładki, brak sprawdzenia roli klienta).

### Dlaczego nie Astra — notatka (po zdaniu o widełkach)

bramka Astra ∥ Sol na 195 plikach BE (PBI #1603) padła po 13 min, a sama
Astra na 88 plikach FE (PBI #2370) — po 6 min, obie bez raportu.

### Triaż, pkt 1 — przykłady fałszywych alarmów (nawias w punkcie)

(recenzent nie zna konwencji repo — np. zgłasza brak `standalone: true`,
`p-button` zamiast `[pButton]`, Cream zamiast białego jako „błąd")

## Faza 4c — Zebrani

Brak uzupełnień.

## Faza 5 — Zebrani

Brak uzupełnień.

## Faza 6 — Zebrani

### Pkt 2 — nagłówek (zamiast nagłówka w pliku fazy)

2. **Statusy tasków deweloperskich** PBI (FE/BE/DB itd. — nie Manual
   tests/E2e tests, te zostają otwarte, zwykle już przypisane do testera):

### Pkt 3 — brief generatora, przypadek regresji (zdanie o przypadku regresji)

Dla Buga: przypadek regresji z krokami odtworzenia z planu, opisujący
zachowanie poprawne, oraz werdykty dla przypadków, których dotyczy łatka.

### Pkt 5 — szablon, odczyt (zamiast linii «- Odczyt: …»)

```text
   - Odczyt: https://pre.zebrani.pl/version.json (FE) i
     https://pre.zebrani.pl/api/version (BE); w UI pasek/stopka FE · BE,
     jeśli to miejsce pokazuje wersje.
```
