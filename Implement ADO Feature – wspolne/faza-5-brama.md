## Faza 5 — Brama potwierdzenia (nie zamykaj ADO sam)

Czytasz ten plik, gdy wynik jest gotowy do akceptacji, razem z sekcją «Faza 5» z `fazy-projektu.md`.

Po zakończeniu implementacji **ZATRZYMAJ SIĘ i czekaj na moje potwierdzenie**.
Nie ruszaj statusów w ADO (poza `In Progress` z Fazy 1b, które już stoi) ani
nie commituj samodzielnie na tym etapie. Raport bramy zaczyna się od linii
`**[Krok X/N]** Brama potwierdzenia — czeka na Ciebie · zostało: …`.

Raport bramy zawiera punkt **„Dokumentacja”**:

- zmienione pliki i sekcje dokumentacji produktowej albo uzasadnienie „bez
  zmian”;
- wynik Fazy 4c — liczby werdyktów macierzy zgodności i każda rozbieżność
  z rozstrzygnięciem;
- rewizje dokumentów `zatwierdzony` do zatwierdzenia — każda z treścią
  zmiany (co obowiązywało, co obowiązuje) i pytaniem do właściciela, nie
  sama nazwa pliku;
- otwarte pytania produktowe i nowe `kwestie-otwarte/`;
- potwierdzenie, że w dzienniku rozbieżności nie ma wpisu `otwarty` ani
  `w toku`.

Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 5».

Oraz punkt **„SemVer”**: bump z uzasadnieniem i pary stare→nowe per
zmienione repo (z podglądu/zapisu skryptu). Gdy commit/push nie jest autoryzowany, raport
niesie też gotowy tekst komentarza dostępności (wypełniony szablon z Fazy 6,
pkt 5) — bez ogłaszania publikacji. Gdy commit/push nie jest autoryzowany, już w Fazie 5 przeczytaj pkt 5 w `faza-6-domkniecie.md` i uzupełnienie do pkt 5 w sekcji «Faza 6» pliku `fazy-projektu.md`; raport bramy niesie wypełniony szablon. Bez tych punktów brama nie jest gotowa.
Raport potwierdza też recenzję i odbiór dowodów każdej fali, spełnienie
ograniczeń routingu oraz wpisy istotnych briefów do rejestru (albo
uzasadnione mechaniczne pominięcia); dla feature'a wysokiej stawki (według
listy high-stakes projektu — patrz Fakty projektu, «High-stakes») zawiera też
aktualny wynik bramki końcowej (`gpt-6.3-astra` `high`).

- Jeśli zgłoszę poprawki → najpierw ogłoś zmianę listy kroków (`Lista
  kroków: N → M`) → wprowadź je i odbierz. Gdy poprawka zmienia kod, przed
  powrotem na bramę zlecasz recenzję tej zmiany wg reguły 13. Po drobnej
  korekcie wg reguły 11 pomijasz ponowną recenzję, chyba że korekta zmienia
  logikę poza wskazanym miejscem. Przy feature wysokiej stawki zapewniasz
  aktualny wynik bramki końcowej dla zmienionego diffu (reguła 6). Każda
  poprawka, która zmienia zachowanie, napis albo regułę, dostaje wpis
  w dzienniku i brief dokumentacji, a Faza 4c przechodzi ponownie na
  delcie poprawek — dopiero potem wracasz na bramę.
- Rewizje, które zatwierdzę, oznaczasz w dzienniku jako `zamknięty`;
  rewizja odrzucona wraca do triażu Fazy 4c (zmienia się kod albo treść
  rewizji).
- Jeśli potwierdzę, że jest OK → przejdź do Fazy 6.
