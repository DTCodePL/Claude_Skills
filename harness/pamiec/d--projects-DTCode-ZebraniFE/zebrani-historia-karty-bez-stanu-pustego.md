---
name: zebrani-historia-karty-bez-stanu-pustego
description: Dialog Historia karty nie ma i nie może mieć stanu pustego — karta rodzi się razem z pierwszym zdarzeniem
metadata: 
  node_type: memory
  type: project
  originSessionId: a7266b0a-d580-4e59-8234-75b77c6c4fca
  modified: 2026-08-09T11:54:01.812Z
---

**Karta programu nie może istnieć z pustą historią, więc makieta „brak historii" jest stanem nieosiągalnym.** Potwierdzone 2026-08-09 przy budowie `Zebrani/Customers/DialogHistory`, zanim powstał zbędny wariant.

Łańcuch dowodowy, w całości z dokumentów o statusie `zatwierdzony`:

1. `RB-PROGRAM-UDZIAL-I-KARTA` — udział i karta powstają **dorozumianie, wraz z pierwszą naliczoną pieczątką**. To naliczenie jest zdarzeniem ewidencji, więc karta startuje z historią o długości 1.
2. `RB-KLIENCI-USUNIECIE-UDZIALU` — usunięcie kasuje kartę **razem** z historią. Nie zostawia karty pustej, tylko żadnej; kolejna pieczątka tworzy udział od zera i znów z pierwszym zdarzeniem.
3. Korekta właściciela i odbiór nagrody **dopisują** wpis, żadna niczego nie usuwa. Nie ma operacji, która wyzerowałaby listę.

Zapisane w `Dokumentacja/Zebrani/interfejsy/wlasciciel/klienci/README.md`, sekcja „Dialog historii" — tam jest pełne uzasadnienie i tam należy odsyłać.

**Why:** Bez zapisanego uzasadnienia pomysł wraca, bo „każda lista ma stan pusty" to silny odruch projektowy. Sam dokument interfejsu wymieniał stany dialogu (ładowanie, doładowanie strony, błąd) bez pustego, ale **nie mówił dlaczego** — a milczące pominięcie czyta się jak luka do uzupełnienia, nie jak decyzja. Makieta takiego stanu utrwaliłaby regułę, której nie ma.

**How to apply:** Zanim zaprojektujesz stan pusty czegokolwiek w Zebrani, sprawdź, czy encja w ogóle może istnieć bez dzieci. Karta nie może; lista klientów może i **ma** stan pusty (`Zebrani/Customers/States`, `State=Pusty`). Nie zlewaj tych dwóch — to samo rozróżnienie co „Pusty" kontra „Brak wynikow" w tamtym secie: pierwszy mówi „nie ma nic", drugi „nic nie pasuje do kryteriów". Gdyby dialog historii dostał kiedyś filtrowanie albo zakres dat, powstałby wyłącznie ten drugi. Powiązane: [[zebrani-figma-file-layout]], [[figma-content-components-on-feature-page]].
