---
name: figma-odcisk-musi-czytac-wagi-obrysu
description: "Odcisk strukturalny sprawdza tylko to, co wypisuje — komponent PIN-u przeszedł trzy zielone audyty bez obrysu góra i dół"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 152187d4-2e5a-4680-b212-ba5300708aa1
  modified: 2026-08-10T17:49:50.010Z
---

Odcisk strukturalny jest dowodem **wyłącznie dla właściwości, które jawnie odczytuje**. Wszystko poza jego listą jest niesprawdzone, a nie „w porządku".

2026-08-10, komponent `Zebrani/Sellers/PinCells`: audyt czytał `width`, `height`, `layoutSizing`, liczbę komórek, wiązania wypełnień i `opacity`. Przeszedł na zielono trzy razy — raz u wykonawcy, raz w rundzie naprawczej, raz w niezależnym re-review. Dopiero przegląd końcowy odczytał `strokeTopWeight` i `strokeBottomWeight`: obie były **zerowe** we wszystkich ośmiu wariantach. Kontrolka renderowała się jako klamra `( | | | )` zamiast zamkniętej kasety, co podważało jedyne uzasadnienie wyjątku od zakazu odtwarzania komponentów PrimeNG.

**Why:** Zielony audyt czyta się jako „komponent jest poprawny", a znaczy tylko „wymienione właściwości mają oczekiwane wartości". Ja też przeoczyłem to na zrzucie — patrzyłem na obrazek i zobaczyłem spawaną grupę, bo jej się spodziewałem.

**How to apply:** Pisząc odcisk, wypisz najpierw właściwości, na których stoi **wygląd** komponentu, nie tylko te, na których stoi jego struktura: `strokeTopWeight`/`Right`/`Bottom`/`Left` osobno (nie `strokeWeight`), `cornerRadius`, `strokeAlign`, `clipsContent`, `visible` rodzica. Gdy wada wyjdzie później, dopisz brakującą właściwość do skryptu w tym samym ruchu co naprawę — inaczej ta klasa wady wróci. Zrzut ekranu i odcisk sprawdzają rozłączne rzeczy i żaden nie zastępuje drugiego — patrz [[figma-render-nie-jest-dowodem]].
