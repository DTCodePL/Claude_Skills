---
name: chrome-autouzupelnianie-odczyt-playwright-liczy-sie-jako-gest
description: "Pomiar haseł uzupełnianych przez Chrome: `evaluate`/`waitForSelector` Playwrighta odsłania dane jak gest i ukrywa błąd; menedżer haseł działa na 127.0.0.1, nie na localhost"
metadata:
  type: reference
---

Bug #3791 (2026-12-26). Chrome pokazuje stronie uzupełniony login i hasło dopiero po pierwszym geście użytkownika. Do tego czasu `input.value` jest puste, a każdy zapis do pola, także tej samej wartości, kasuje uzupełnienie.

- `page.evaluate` i `waitForSelector` Playwrighta liczą się jako gest. Sonda, która dotknie strony przed pierwszym kliknięciem, przechodzi mimo błędu (tak przeszło 38 prób w rundzie 21.12).
- Menedżer haseł nie przyjął pary dla `http://localhost:<port>`, a dla `http://127.0.0.1:<port>` tak.
- Gotowe sondy: `D:\projects\DTCode\_robocze\3791-odtworzenie\2026-12-26\` (`run-3791.py`, `run-od-razu.py`; katalog ma `.zachowaj`).

**How to apply:** po otwarciu strony odczekaj ok. 3 s bez żadnego odczytu, kliknij przez `page.mouse.click`, dopiero potem czytaj pola. Zawsze dodaj prosty formularz kontrolny. Powiązane: [[signal-forms-submit-z-uchwytu-input-nie-dziala]], [[playwright-tylko-reczne-odtworzenie-bez-e2e]].
