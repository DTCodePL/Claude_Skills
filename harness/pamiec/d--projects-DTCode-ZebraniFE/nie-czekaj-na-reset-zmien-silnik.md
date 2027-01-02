---
name: nie-czekaj-na-reset-zmien-silnik
description: "Nie czekaj: linia zablokowana → inna linia teraz; recenzent w tle nie blokuje bramy; zapas Claude przed resetem → bierz Claude; „czekam do X” = uruchom niezależne kroki w tej samej wiadomości"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 8e8fb7ec-31f9-441f-a2a5-7148efd6f8ff
  modified: 2026-12-12T14:55:02.550Z
---

Gdy recenzent albo wykonawca czeka na reset puli, nie planujesz opóźnionego startu. Od razu przechodzisz na inną kwalifikującą się linię.

**Why:** właściciel 2026-12-12 (Bug #2825). Wonder trafił na dzienny limit 3/3, a Gemini A i B były zablokowane. Zaplanowałem więc start Sola `high` za ~65 min, po resecie okna Codexa. Odpowiedź właściciela: „nie czekaj do 15:50, zmień silnik i tyle”. Polecenie właściciela posłużyło jako powód `-WonderPowod` dla recenzji plików niezmiennika.

**How to apply:**
- Przy blokadzie linii od razu kwalifikujesz ponownie wśród dostępnych teraz linii. Twarde bramki zostają: inna rodzina, zdolność do stawki.
- Jeśli jedyną dostępną linią jest Wonder nad dziennym limitem, użyj `-WonderPowod` z powodem i zamelduj to jednym zdaniem.
- Na reset czekasz tylko wtedy, gdy żadna linia spełniająca twarde bramki nie jest dostępna. Wtedy mówisz to wprost, zamiast w ciszy planować start na później.
- Powiązane: reguła 2 globalnego `CLAUDE.md` (CZERWONY: brief `wykonawca-opus` idzie do Wonder Full `max` albo czeka; potwierdzone przez właściciela 2026-12-20).

**Drugie polecenie tego samego dnia (Bug #2825, 15:55):** „nie czekaj na codex i gemini, idź dalej bez niego, użyj nawet tej samej rodziny jak trzeba”.
- Wykonanie: Carbon pominięty w tej funkcji, bo Gemini A było zablokowane do 22:51. Bramki Sol, które już działały, nie blokowały kolejnych kroków, a niezależne kroki (QA Sphere, Faza 4c) ruszyły od razu.
- Zgoda na tę samą rodzinę dotyczyła tej funkcji (reguła 6: odstępstwa właściciela nie tworzą reguły). Przy kolejnej blokadzie nadal najpierw szukasz innej rodziny. Recenzję z tej samej rodziny bierzesz tylko wtedy, gdy innej nie ma, i meldujesz to jednym zdaniem.

**Trzecie polecenie, wzorzec stały (Bugi #3540/#3541, 12.12 wieczorem):** „nie czekaj na spark, idź dalej, możemy orać claude, bo o 4 rano reset”.
- Zewnętrzny recenzent działający w tle nie blokuje kolejnych kroków ani bramy. Na bramie meldujesz, że jego wynik jest w drodze, i dołączasz go, gdy przyjdzie. Potwierdzone P0/P1 poprawiasz przed commitem.
- Gdy tydzień Claude'a jest wyraźnie poniżej tempa przed resetem (np. 46 % przy 95 % upływu), pracę bierzesz na linie Claude'a zamiast czekać na zablokowane pule. Twarde bramki zostają.

**Czwarte polecenie (paczka 11 bugów #3487, 12.12 ok. 22:00):** „po chuj czekasz na 22:15, masz w chuj limitu na claude”. Napisałem „po 22:15 powtórzę zrzuty” i nic nie uruchomiłem. Powodem była lokalna blokada Turnstile kont demo, nie pula.
- Każde „czekam do X” pokazuje właścicielowi bezczynność. W tej samej wiadomości uruchamiasz wszystkie niezależne kroki: bramkę bez recenzenta dodatkowego, pełny zestaw testów, kolejny brief.
- Lokalną blokadę logowania sprawdzasz zapytaniem tylko do odczytu: `LoginThrottles.LastFailedAt` + 15 min (`LoginThrottlePolicy.IdleResetWindow`). Godzinę podajesz dokładnie, bez zaokrąglania w górę. Próby odrzucone przez Turnstile nie przesuwają okna.

**Piąte polecenie (#3977–#3979, 2026-12-22):** „Nie czekaj, to glupie. Inny silnik uzyj albo nawet niech claude to zrobi”. Pięć recenzji plików niezmiennika odłożyłem na po północy z powodu dziennego limitu Wondera, choć pula Muse była zużyta w 41 %.
- Dzienny albo tygodniowy limit Wondera to też blokada linii: recenzja plików niezmiennika idzie od razu do Sparka 1.3 `max` (inna rodzina niż Claude), a gdy nie ma innej rodziny, do agenta Claude'a z innym modelem niż autor.
- Posiadane zgody na `-WonderPowod` wykorzystujesz tego samego dnia na najbardziej ryzykowne części, zamiast planować je na następny dzień.

**Szóste polecenie (#4118, 2026-12-30):** „nie czekaj na reset codexa zmien silnik szkoda czasu”, „masz przeciez muse i gemini neon”. Bramkę końcową wysokiej stawki zaplanowałem na 55 min później, po resecie okna Codexa.
- Dotyczy też bramki końcowej z reguły 6: gdy Codex jest zablokowany, cały diff czytają od razu Muse Wonder Full `max` i Gemini Neon `xhigh`, każdy swoją część, zamiast czekać na Astrę.
- W raporcie końcowym piszesz, że bramka poszła inną linią i dlaczego.

**Siódme polecenie (#4264, 2027-01-01):** „bramke konca niech zrobi kto inny niz codex”. Codex przeczytał cały diff, a na ponowne czytanie poprawek zabrakło mu okna 5 h.
- Poprawki po bramce czyta wtedy od razu inna rodzina (Gemini Neon `xhigh`), a Codex do tego zadania nie wraca, także po resecie.
- Jedna bramka Astry `high` potrafi zużyć ponad 60 % okna 5 h (18 % → 81 %), więc przy starcie bramki z góry planuj inną linię do ponownego czytania.
