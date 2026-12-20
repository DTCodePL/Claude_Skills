---
name: theme-dark-test-przez-przelacznik
description: Dopisanie klasy app-dark ręcznie omija ThemeMode i produkuje fałszywy defekt trybu ciemnego
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5d0cd1b9-743c-43ea-ab1b-4e07bcd2c5c6
  modified: 2026-09-08T11:03:23.673Z
---

Tryb ciemny w Zebrani.pl testuj **przełącznikiem aplikacji** (`button[aria-label="Przełącz motyw"]`),
nigdy przez `document.documentElement.classList.add('app-dark')`.

**Why:** Ręczne dopisanie klasy zmienia tylko CSS. Komponenty, które czytają **sygnał**
`ThemeMode.isDark()` — a nie samą klasę — nie dowiadują się o niczym. Zmierzone 2026-09-08 przy
PBI #1381: widget Cloudflare Turnstile został jasny w ciemnej karcie, bo jego `effect` przerysowujący
widget nasłuchuje sygnału. Zrzut ekranu wyglądał jak niezaprzeczalny dowód defektu i o włos nie
poszedł jako zgłoszenie błędu. Po kliknięciu prawdziwego przełącznika widget przerysował się na
ciemny poprawnie.

**How to apply:** W Playwrighcie najpierw `classList.remove('app-dark')`, potem klik w przełącznik
w nagłówku, potem odczekaj — przerysowanie widgetu Turnstile idzie przez `remove()` + `render()`,
więc trwa. Ta sama pułapka dotyczy każdej kontrolki rysowanej przez cudzy skrypt w `<iframe>`.

**Druga pulapka tego samego pomiaru — CZEKAJ NA KONIEC PRZEJSCIA CSS.** Zmierzone 2026-09-09.
Po kliknieciu przelacznika `getComputedStyle(el).backgroundColor` zwraca wartosc
**interpolowana**, dopoki trwa `transition`. Elementy bez `transition` (np. karta) flipuja
natychmiast, elementy z nia (`.p-togglebutton` ma `transition: background`) jeszcze nie —
i wychodzi FALSZYWA NIESPOJNOSC: ciemna karta z jasna kontrolka w srodku. Wyglada dokladnie
jak defekt tokenu i o wlos nie poszlo jako „wprowadzilem regresje w Dark".
`waitForFunction` na klasie `app-dark` NIE WYSTARCZY — klasa jest na miejscu, zanim animacja
sie zacznie. Odczekaj ~900 ms po przelaczeniu albo poczekaj na `transitionend`.

**Trzecia pulapka — RECZNE ZDJECIE KLASY DAJE STAN MIESZANY.** Zmierzone 2026-09-10 przy
kadrowniku logo. `classList.remove('app-dark')` + natychmiastowy `getComputedStyle` zwrocil
**powierzchnie juz jasne** (tlo dialogu `255,253,249`, tlo sceny `242,239,233`, kolor bledu
Light) przy **kolorze etykiety przycisku PrimeNG wciaz ciemnym** (`134,196,187`). Wynik
kontrastu: **1,72:1** — wyglada na twarde zlamanie WCAG. Po przejsciu na Light PRZELACZNIKIEM
ta sama para daje **6,08:1** (obrys 5,09:1). Odczyt czesciowy jest grozniejszy niz brak
odczytu, bo obie liczby sa "prawdziwe" — tylko pochodza z dwoch roznych motywow naraz.
Nie ratuj sie odczekaniem: przelacz przelacznikiem i przeladuj strone.

Powiązane: [[ng-serve-hmr-stary-styl-w-browser-check]], [[figma-render-nie-jest-dowodem]]
