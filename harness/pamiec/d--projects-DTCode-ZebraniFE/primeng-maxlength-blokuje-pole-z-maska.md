---
name: primeng-maxlength-blokuje-pole-z-maska
description: "walidator maxLength Signal Forms staje się natywnym atrybutem maxlength i blokuje wpisywanie w polu z maską — licz DŁUGOŚĆ ZAMASKOWANĄ, nie długość modelu"
metadata: 
  node_type: memory
  type: project
  originSessionId: be45993a-ebb6-46a5-afbc-931ddf9b800b
  modified: 2026-09-09T09:01:30.939Z
---

W ZebraniFE `maxLength(path.x, STAŁA)` z Signal Forms **nie zostaje w warstwie walidacji** —
PrimeNG `BaseInput` (od 22.1.0) przekłada go wprost na **natywny atrybut `maxlength`** na
`<input>`. Atrybut ogranicza znaki **WPISYWANE**, czyli postać widoczną w polu. Gdy pole ma
maskę `ngx-mask` z `[dropSpecialCharacters]="true"`, model niesie same cyfry, ale użytkownik
wpisuje cyfry **razem z separatorami maski** — i przeglądarka blokuje klawiaturę na poziomie
DOM, zanim maska zdąży cokolwiek zrobić.

**Objaw jest mylący:** pole po prostu przestaje przyjmować znaki w połowie, bez żadnego
komunikatu, bez błędu walidacji, bez wpisu w konsoli. Wygląda jak zepsuta maska albo konflikt
Signal Forms z `writeValue`, a jest zwykłym `maxlength` liczonym od złej postaci.

Zmierzone 2026-09-09 na polu NIP: `NIP_MAX_LENGTH = 10` (poprawne dla modelu) przy masce
`000-000-00-00` zatrzymywało wpisywanie **po ósmej cyfrze** — dwa myślniki zjadały limit.
Poprawka: `13`, czyli `"000-000-00-00".length`. Ten sam mechanizm jest już obsłużony przy
telefonie: `PHONE_MAX_LENGTH = 16`, a nie dziewięć cyfr numeru.

**Why:** stała nazywa się „max length pola", więc odruchowo wpisuje się do niej długość
wartości domenowej. Przy polu bez maski to jest to samo i przez to nie boli — dopiero maska
rozdziela obie długości, a nic w kodzie ani w komunikacie o tym nie przypomina.

**How to apply:** zakładając maskę na istniejące pole, **od razu sprawdź jego stałą
`*_MAX_LENGTH`** i przelicz ją na długość ZAMASKOWANĄ (`wzorzec.length`). Walidator postaci
i sumy kontrolnej (np. `isValidNip`/`NIP_LENGTH`) mierzy model i zostaje bez zmian — to dwie
różne liczby i trzeba je trzymać osobno, z komentarzem, dlaczego się różnią. Dowodem jest
wpisanie pełnej wartości **z klawiatury** (`pressSequentially`), nie `fill()` — `fill()`
ustawia wartość jednym ruchem i **omija** limit, więc pokaże zielono na zepsutym polu.
Zob. [[signal-forms-submit-z-uchwytu-input-nie-dziala]].
