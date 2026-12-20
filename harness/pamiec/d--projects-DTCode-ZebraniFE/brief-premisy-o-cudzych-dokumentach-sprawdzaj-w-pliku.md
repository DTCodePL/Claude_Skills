---
name: brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku
description: "Defekty planów koncentrują się w zdaniach o stanie istniejących dokumentów — sprawdź każde w pliku, zanim wejdzie do briefu"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 64fce6ad-c5bc-49d0-bcfe-1771ccff5351
  modified: 2026-12-20T17:42:57.840Z
---

Przy wdrożeniu dokumentacji Pulpitu administratora (2026-08-24) plan i specyfikacja miały **dziesięć defektów, wszystkie moje**. Rozkład jest pouczający: **pięć to fałszywe twierdzenia o tym, co już zawierają inne dokumenty**, a nie błędy projektowe.

Najdroższy: spec twierdził, że mechanizmu odbić poczty „nie ma nawet w projekcie". `INT-POCZTA-TRANSAKCYJNA` miał go opisanego i nazwanego rozstrzygniętym — odroczony był wyłącznie automat. To zmieniło zadanie z „dopisz sekcję" na „popraw istniejącą i znieś odroczenie z podaniem powodu", czyli zupełnie inną robotę. Podobnie: zakazałem ruszać sekcji `Wejścia` dokumentu nadrzędnego, bo sprawdziłem w niej **drugie zdanie**, a sprzeczność siedziała w pierwszym.

**Why:** opisywanie cudzego dokumentu z pamięci brzmi tak samo pewnie jak opisywanie go z odczytu, a recenzja zadaniowa tego nie łapie — recenzent porównuje wykonanie z briefem, nie brief z rzeczywistością. Wychodzi to dopiero, gdy wykonawca sprawdzi premisę, albo wcale.

**To samo dotyczy własnych starszych dokumentów (2026-09-16):** wpisałem do routingu zdanie „Codex liczy wiadomości, więc effort na wiadomość jest darmowy", przeniesione z własnej rozpiski z 6.09, która sama zastrzegała „limity policzone, nie zmierzone", i zbudowałem na nim regułę. Właściciel to wyłapał; sprawdzenie na stronie cen dostawcy pokazało, że „wiadomość" to jednostka wyświetlania limitu, nie rozliczenia. Fałszywa premisa z **własnego** starszego dokumentu jest tak samo groźna jak z cudzego — a trudniejsza do zauważenia, bo brzmi jak coś już ustalonego. Zdanie o tym, jak liczy abonament, cytuj ze strony dostawcy albo oznacz jako niezmierzone.

**How to apply:** każde zdanie briefu zaczynające się od „dokument X mówi / ma / nie ma" otwórz i sprawdź, zanim je zapiszesz — łącznie ze zdaniami sąsiednimi, bo sprzeczność bywa akapit obok. Klauzula „jeżeli premisa jest błędna, ZATRZYMAJ SIĘ i zgłoś" działa i uratowała to zadanie dwa razy, ale jest siatką bezpieczeństwa, nie metodą. Wzorce kontrolne (`grep`) sprawdzaj na pliku przed wpisaniem do planu: `migawk` nie pasuje do „migawek", `"3 dni"` łapie podciąg w „23 dni", a liczby zapisane w grawisach albo słownie przechodzą przez każdą bramkę. Powiązane: [[brief-polska-odmiana-psuje-niezmienniki-tekstowe]], [[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]], [[brief-nie-awansuj-jednego-pomiaru-na-regule]].
