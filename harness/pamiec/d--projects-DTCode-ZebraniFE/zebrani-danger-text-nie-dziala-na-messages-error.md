---
name: zebrani-danger-text-nie-dziala-na-messages-error
description: "Token danger-text na tle messages/error nie osiaga 4,5:1 w zadnym motywie — jest skalibrowany do powierzchni neutralnych, nie do nasyconej plamy komunikatu"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-23T21:39:15.117Z
---

**KOREKTA 2026-08-23 — ta para nie istnieje w żadnym komponencie.** Sprawdzone odczytem: tokeny `Semantic/messages/{success,warning,error,info}` mają po **jednym** konsumencie każdy i wszystkie cztery to prostokąty na tablicy dokumentacyjnej `pallate`. Komponent `Messages` maluje tło **tintem `utility/{sev}-transparent`**, a nie tokenem `messages/*`. Liczby poniżej są arytmetycznie poprawne, ale opisują rolę, której nic nie tworzy — **nie „naprawiaj" tego po raz kolejny.**

Dodatkowo obie strony tej pary zmieniły się od tamtego pomiaru: `danger-text` w Dark poszedł na Red 300 (dałby tu 5,28), a `*-transparent` przeszły z nieprzezroczystego stopnia 900 na alfę — patrz [[zebrani-tokeny-transparent-sa-nieprzezroczyste]].

**Trwała wartość tej notatki leży w rozwiązaniu, nie w pomiarze:** wzorzec „tytuł i treść na `default-text`, sygnał niesie ikona i tło" jest dobry i obowiązuje niezależnie od tego, którym tokenem to tło jest malowane.

Zmierzone 2026-08-11 przy budowie baneru błędu w onboardingu właściciela:

| Motyw | Tekst | Tło | Kontrast |
| --- | --- | --- | --- |
| Light | `Semantic/text/danger-text` = Red 700 `#b91c1c` | `Semantic/messages/error` = Red 200 `#fecaca` | **4,47:1** |
| Dark | Red 400 `#f87171` | Red 900 `#7f1d1d` | **3,62:1** |

Oba poniżej progu 4,5:1. `danger-text` ma tę samą wartość co `utility/danger-background` — jest skalibrowany do czytania na **powierzchni neutralnej** (Cream / Ink), a nie na nasyconej plamie `messages/error`. W bibliotece nie ma pary „tekst na tle komunikatu".

**Rozwiązanie bez dokładania tokenu:** tytuł i treść baneru biorą `Semantic/text/default-text` (9,3:1 w Light, 9,9:1 w Dark). Sygnał błędu niosą **ikona, wypełniony przycisk akcji i samo tło** — kolor nie jest jedynym nośnikiem, więc reguła „colour is never the only signal" jest spełniona. Ikona może zostać w `danger-text`, bo jako element graficzny ma próg **3:1**, który przechodzi w obu motywach. Przycisk akcji: wypełnienie `utility/danger-background` + etykieta `text/on-functional` daje 6,5:1 w Light i 6,3:1 w Dark.

**Why:** Naturalnym odruchem jest wpisać `danger-text` na `messages/error`, bo nazwy pasują do siebie. Para nazw nie jest dowodem kontrastu, a ten konkretny duet zawodzi w obu motywach naraz — więc nie złapie tego nawet sprawdzenie jednego motywu.

**How to apply:** Każdą parę tekst-na-tle mierz, zanim ją zbudujesz, zwłaszcza gdy tło jest z rodziny `messages/*`. Powiązane: [[wcag-threshold-scope-before-patch]], [[zebrani-warstwa-semantyczna-w-bibliotece]].

**Uzupełnienie 2026-08-20 — na neutralnej powierzchni też nie zawsze przechodzi.** Zmierzone przy menu akcji na `Logged/Admin/Users`: `Semantic/text/danger-text` na `Semantic/surfaces/raised` daje **6,37:1 w Light**, ale **4,31:1 w Dark** — poniżej 4,5:1 dla tekstu 16 px. Zdanie „jest skalibrowany do powierzchni neutralnych" jest więc prawdziwe tylko dla Light. W ciemnym motywie destrukcyjna pozycja menu musi brać `text/default-text`, a czerwień zostaje na ikonie (próg 3:1, przechodzi).
