---
name: qas-faktury-wymagaja-odbieranej-skrzynki
description: Brief generatora QA Sphere — przypadki z e-mailem Fakturowni na zegarze testowym Stripe; wzorzec 1633 (example.test) kłóci się z 1645 (skrzynka z +)
metadata:
  node_type: memory
  type: feedback
  originSessionId: 02cf391d-3be9-4d38-95a8-b30143db867e
  modified: 2026-10-20T14:38:22.934Z
---

Przy przypadkach QA Sphere, które łączą przygotowanie na zegarze testowym Stripe (ZEB 1633/1642, konto `qas…@example.test`, skrypt P w bazie) ze sprawdzaniem faktury z Fakturowni (ZEB 1644–1650), brief generatora musi z góry rozstrzygnąć adres: **odbierana skrzynka z dopiskiem `+` wg 1645** i placeholder `<adres konta>` w skryptach SQL. Polecenie „kopiuj słowo w słowo z 1633” bez tego zastrzeżenia daje `@example.test` i nieweryfikowalne e-maile (PBI #2723, 2026-10-20 — P1 w 9 przypadkach, korekta K1).

Do tego samego briefu od razu:
- na zegarze testowym data sprzedaży na fakturze = `PaidAt` = czas symulowany, nie dzień kliknięcia;
- rezygnacja ze zwrotem po odnowieniu na zegarze daje dwie korekty (zakupu i odnowienia);
- konwencja folderu 174: „Panelu Fakturowni nie otwierasz”. Poświadczenia panelu w przypadku są dopuszczone (INT-FAKTUROWNIA rew. 2026-10-19, ZEB 1651), ale tylko gdy panel jest naprawdę potrzebny;
- NIP firmy w danych testowych bierz z 1646 (`5260250274` przechodzi sumę kontrolną), nigdy wymyślony.

**Why:** generator dostał sprzeczne wzorce i wybrał pierwszy; recenzja i dwie korekty kosztowały ~30 min.
**How to apply:** w briefie generatora QA Sphere dla faktur, płatności i zwrotów wpisz te punkty jako decyzje, zanim generator zacznie. Powiązane: [[qasphere-testy-zebrani]], [[zebrani-stripe-konto-testowe]], [[zebrani-fakturownia-token-pre-niewazny]].
