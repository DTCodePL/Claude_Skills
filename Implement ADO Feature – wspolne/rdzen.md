## Mapa plików procedury

Ten plik (`rdzen.md`) czytasz na starcie zadania, razem z `SKILL.md` projektu. Resztę czytasz z katalogu `$D` dopiero przy wejściu w fazę (`cat "$D/<plik>"`), plik fazy razem z sekcją `fazy-projektu.md` dla tej fazy:

- `rdzen.md` (ten plik) — mapa, wstęp, Rola sesji głównej, Dokumentacja produktowa, Lista kroków i postęp, Faza 1, Faza 1b i routing z Fazy 2 (kwalifikacja, wybór linii i recenzentów, limity, high-stakes);
- `faza-2-fale.md` — wykonanie fal z Fazy 2 (pakiet, baza, `fala-odbior.py`, odbiór briefu i fali, korekty, tory poboczne): przed pierwszą falą;
- `faza-3-etap.md` — Faza 3 (odbiór w przeglądarce, Bug test-first, wyjątki): przed pierwszą walidacją etapu albo przed dowodem Buga;
- `faza-4-audyt-scss.md` — Faza 4 (audyt SCSS): gdy diff zawiera SCSS, przed bramą;
- `faza-4b-recenzja.md` — Faza 4b (recenzja niezależna): przy pierwszej odebranej jednostce recenzji;
- `faza-4c-zgodnosc-dokumentacji.md` — Faza 4c (przegląd zgodności dokumentacji z implementacją): przed bramą;
- `faza-5-brama.md` — Faza 5 (brama potwierdzenia): gdy wynik jest gotowy do akceptacji; gdy commit/push nie jest autoryzowany, już w Fazie 5 przeczytaj pkt 5 w `faza-6-domkniecie.md` i uzupełnienie do pkt 5 w sekcji «Faza 6» pliku `fazy-projektu.md`; raport bramy niesie wypełniony szablon.
- `faza-6-domkniecie.md` — Faza 6 (domknięcie po potwierdzeniu): po potwierdzeniu właściciela.

Po kompakcji kontekstu przeczytaj ponownie `rdzen.md` (w dwóch częściach, jak w Kroku 0) i plik bieżącej fazy.

## Wstęp

Pliki procedury (`SKILL.md` projektu, `rdzen.md`, pliki faz i `fazy-projektu.md`) są **źródłem prawdy** — repozytoria projektu trzymają wyłącznie cienki loader `implement-ado-feature-<projekt>` (nazwy loaderów: patrz Fakty projektu, «Skille i loadery»), który pobiera `SKILL.md` z GitHuba, a `SKILL.md` dociąga resztę w Kroku 0 (tak samo `azure-devops-<projekt>` / `qasphere-test-generator`). Zmiany w procedurze rób w tych plikach, nigdy w loaderze.
Loader jest celowo **neutralny silnikowo** — nie wymienia silników, modeli ani effortów, bo streszczenie routingu w loaderze rozjeżdża się ze źródłem przy każdej zmianie. Zmiana routingu = pliki procedury + globalny `~/.claude/CLAUDE.md`; loadera nie ruszasz.
Skill zakłada, że w repo projektu obowiązuje `AGENTS.md` (pełne reguły repo
i standard stosu; czytają go wszyscy wykonawcy), a `.claude/CLAUDE.md` jest od
2026-11-05 odchudzonym plikiem architekta. Nie duplikuj zasad w brifach dla
subagentów, tylko cytuj/linkuj właściwą sekcję `AGENTS.md` ("a subagent does
not inherit project rules by osmosis").

## Rola sesji głównej — mózg operacji

**Sesja główna to Claude Opus na efforcie `xhigh` (od 2026-09-28). Jest architektem, dyspozytorem
i walidatorem — i niczym więcej.** Przez cały cykl (plan → etapy → recenzja →
brama → ADO) robi wyłącznie cztery rzeczy:

1. **Projektuje** — czyta ADO, dokumentację i makiety, podejmuje każdą decyzję
   (adresy, nazwy, kształt API, tokeny, przypadki brzegowe) i zapisuje je w
   planie oraz w briefach. Fakty z repo zbiera dla niej `zwiadowca`.
2. **Dysponuje** — dzieli etap na fale briefów o rozłącznych zbiorach
   plików (reguła 14), kwalifikuje pary model–native effort i wybiera
   wykonawcę oraz recenzenta per brief wg Faz 1–2; wysyła niezależne briefy
   fali naraz w jednej wiadomości
   (subagenci Claude'a w tle + wrapper w tle) — razem z torami pobocznymi
   (Figma, dokumentacja, ADO, briefy kolejnej fali), gdy tylko decyzja,
   od której zależą, jest ustalona (Faza 2, „Tory poboczne").
3. **Waliduje raz na falę** — czyta diff, uruchamia lint/test/build
   i `browser-check` (zrzuty na ekranach odniesienia projektu — patrz Fakty
   projektu, «Ekrany odniesienia» — i przejścia scenariusza), ogląda zrzuty,
   odsyła korekty do tej samej linii i dopisuje do dziennika rozbieżności
   dokumentacji wszystko, czym implementacja odeszła od dokumentu. Raport
   wykonawcy nigdy nie jest dowodem.
4. **Otwiera i domyka w ADO** — po zatwierdzeniu planu ustawia `In Progress`
   (Faza 1b); na końcu triażuje recenzje (Gemini, Muse, Codex, bramka końcowa)
   i przegląd zgodności dokumentacji (Faza 4c), prowadzi bramę
   potwierdzenia, robi commit/push, uzgadnia przypadki testowe w QA Sphere
   (`qasphere-test-generator`, Faza 6, pkt 3) i statusy końcowe (dostęp
   linii do narzędzi: globalny `CLAUDE.md`, sekcja «Macierz możliwości…»).

**Sesja główna nie pisze kodu ani testów.** Architekt, wyjątki
i implementacja wysokiej stawki: globalny `CLAUDE.md`, reguły 4 i 11 oraz
sekcja «Twarde bramki».

**Pliki pracy (od 5.29, 2026-10-19).** Domyślnym miejscem na pliki pośrednie
jest scratchpad sesji. Do `D:\projects\DTCode\_robocze\<numer>-<rodzaj>\`
(np. `<numer>-qasphere`, `<numer>-recenzja`, `<numer>-weryfikacja`) idzie tylko to,
co worker ma przeczytać sam (diff, `context.json`, plik podglądu, scenariusz
— `agy` czyta wyłącznie `D:\projects\DTCode`, scratchpad na C: jest dla niego
niewidoczny), oraz to, co musi przeżyć sesję. **Nigdy osobny folder
w korzeniu `D:\projects\DTCode`** — katalogi bez kroku sprzątania zostają
na zawsze. W chwili utworzenia każdego katalogu `_robocze` dopisujesz jego
pełną ścieżkę w osobnym wierszu pliku
`~/.claude/worker-status/tasks/<numer>-robocze.md` obok dziennika rozbieżności
(`<numer>-dokumentacja.md`). Ewidencja obejmuje wszystkie sesje zadania.
Architekt sprząta według tej listy w Fazie 6 (pkt 9). Katalogi przerwanej
sesji usuwa hook `~/.claude/bin/sprzatanie-robocze.mjs` po 14 dniach bez
zmian, chyba że w korzeniu folderu leży plik `.zachowaj`. Workerzy nie sprzątają — hook
`dtcode-guard` blokuje im rekursywne usuwanie.

## Dokumentacja produktowa — źródło prawdy, nigdy pomijana

Dokumentacja produktowa (katalog projektu — patrz Fakty projektu,
«Dokumentacja») jest
**źródłem prawdy (SoT)** zachowania, napisów, reguł biznesowych i decyzji
projektu. Kod, testy, przypadki QA Sphere i makiety idą za nią — nigdy
odwrotnie. **Nie wolno o niej zapomnieć ani jej pominąć w żadnym zadaniu**,
także w refaktorze i w Bugu.

Implementacja regularnie odchodzi od planu: wykonawca obala premisę, recenzja
wymusza inną poprawkę, właściciel koryguje coś na bramie, ograniczenie
techniczne zmienia zachowanie. Dlatego (decyzja właściciela 2026-10-12)
dokumentację prowadzisz **na bieżąco przez cały cykl**, a **przed bramą
sprawdzasz jej zgodność z tym, co faktycznie zaimplementowano** — nie
z tym, co zakładał plan. Zmiany w repo `D:\projects\DTCode\Dokumentacja`
robi linia wybrana per brief wg Fazy 2. Brief każe przeczytać
`AGENTS.md` i stosować `INSTRUKCJA-DLA-AI.md` z katalogu dokumentacji projektu
(patrz Fakty projektu, «Dokumentacja»; modyfikacja wymagania §10, kontrola
wpływu §12, sprzeczności → `kwestie-otwarte/` §13, raport końcowy §17).
Diff repo `Dokumentacja` odbierasz tak jak diff kodu — raport wykonawcy
nie jest dowodem.

1. **Faza 1 — mapa dokumentacji.** Plan ma obowiązkowy punkt
   „Dokumentacja”: dokumenty i sekcje, z których wynika zakres (id, ścieżka,
   `status`, sekcja), i każda zmiana dokumentacji, której zadanie wymaga —
   albo wprost „bez zmian” z uzasadnieniem. Ta mapa jest punktem odniesienia
   przeglądu zgodności w Fazie 4c. Plan bez tego punktu jest niekompletny.
2. **Faza 1b — dziennik rozbieżności.** Razem z markerem tokenów zakładasz
   plik `~/.claude/worker-status/tasks/<numer>-dokumentacja.md`: nagłówek
   z numerem i tytułem work itemu, mapa dokumentacji z planu i pusta tabela
   dziennika (format niżej). Plik leży poza repozytoriami i przeżywa `/clear`
   oraz wznowienie zadania w nowej sesji. Przy wznowieniu najpierw czytasz
   dziennik, razem z `<numer>-robocze.md`, jeśli ewidencja już istnieje.
3. **Fazy 2–4 — dziennik na bieżąco.** Wpis dostaje każda z tych sytuacji:
   - decyzja podjęta po zatwierdzeniu planu (korekta briefu, nowy przypadek
     brzegowy, inny kształt API, inny napis);
   - przyjęta odpowiedź wykonawcy z sekcji raportu „Co uważasz za błędne
     w tej specyfikacji?” albo „Odchylenia od dokumentacji”;
   - znalezisko recenzji fali albo bramki końcowej, którego poprawka zmienia
     zachowanie, napis lub regułę;
   - korekta właściciela na bramie (Faza 5);
   - zachowanie zastane w kodzie, którego dokument nie opisuje albo któremu
     przeczy;
   - ograniczenie techniczne, przez które kod robi co innego niż dokument.

   Wpis dopisujesz przy walidacji fali, w której sytuacja wyszła — nie na
   końcu zadania. Brief dokumentacji, który go zamyka, rusza jako tor poboczny
   tej samej fali, najpóźniej razem z następną; **żadna zależna fala nie
   startuje, dopóki w dzienniku jest wpis `otwarty`**. Według
   statusu dokumentu:
   - `szkic` / `do-weryfikacji` — zmiana wprost w treści, status bez zmian
     (AI nie zatwierdza dokumentów);
   - `zatwierdzony` — datowana rewizja (`## Rewizja RRRR-MM-DD — …`) i zmiana
     **treści normatywnej**, nie samego znacznika rewizji; wpis czeka na
     zatwierdzenie właściciela na bramie;
   - zmiana reguły biznesowej, zachowania widocznego dla użytkownika albo
     napisu, której właściciel nie zdecydował — **zatrzymaj się i zapytaj**,
     zanim wykonawca ją wdroży; konflikt dwóch dokumentów idzie do
     `kwestie-otwarte/` (§13), nigdy cichą edycją jednego z nich;
   - `wycofany` — nigdy nie jest podstawą implementacji.

   Format dziennika (jeden wiersz na rozbieżność):

   | # | Fala / źródło | Co się zmieniło | Dokument › sekcja (id, `status`) | Rozstrzygnięcie | Brief dokumentacji / stan |
   | --- | --- | --- | --- | --- | --- |

   Stany wpisu: `otwarty` (ani briefu, ani pytania) → `w toku` (brief
   wysłany) → `zamknięty` (diff dokumentacji odebrany) albo `czeka na
   właściciela` (rewizja dokumentu `zatwierdzony` gotowa do zatwierdzenia
   albo zadane pytanie produktowe).
4. **Faza 4c — przegląd zgodności dokumentacji z implementacją**, po
   recenzjach i ich poprawkach, przed bramą — patrz Faza 4c.
5. **Faza 5** — raport bramy ma punkt „Dokumentacja” z wynikiem Fazy 4c,
   rewizjami do zatwierdzenia i zamkniętym dziennikiem.
6. **Faza 6** — dokumentacja idzie commitem do repo `Dokumentacja` razem
   z kodem, z numerem PBI/Buga w gałęzi i w commicie. **Zadanie
   z nieaktualną dokumentacją nie jest skończone** — nie zamykasz go w ADO.

## Lista kroków i postęp — „Krok X/N” w każdej wiadomości

Właściciel ma w każdej chwili wiedzieć, na którym etapie jest zadanie i ile
zostało do końca (decyzja właściciela 2026-10-12 — wcześniej z rozmowy nie
dało się tego odczytać). Dlatego przed startem powstaje numerowana lista
wszystkich kroków, a każda wiadomość mówi, na którym z nich jesteś.

1. **Faza 1 — lista kroków w planie.** Plan kończy się listą **wszystkich**
   kroków od otwarcia w ADO do domknięcia, ponumerowanych 1…N:

   | # | Krok | Kto (linia / architekt / właściciel) | Kończy go (dowód) |
   | --- | --- | --- | --- |

   Krok to etap z obserwowalnym końcem, nie pojedynczy brief ani wywołanie
   narzędzia. Szkielet obowiązkowy, w tej kolejności:
   - otwarcie w ADO (statusy, marker tokenów, dziennik rozbieżności, plik
     kroków);
   - dla każdej fali trzy kroki: **wykonanie** (briefy fali z liniami oraz
     tory poboczne — dokumentacja, Figma — wypisane w tym kroku),
     **walidacja** (diff, lint, testy, build, `browser-check`) i **recenzja
     niezależna z poprawkami**; kroki się nakładają — recenzja jednostki rusza
     zaraz po jej odbiorze, a krok recenzji zamyka komplet recenzji
     i pełna walidacja fali.
     Jednostkę recenzji, recenzenta, próbę G4 i recenzję zastępczą bierzesz z reguły 13 globalnego `CLAUDE.md`; nie streszczasz jej tutaj.
   - dla Buga zamiast pierwszej fali: czerwony test → odbiór czerwieni →
     łatka → ten sam test zielony i cały pakiet;
   - audyt SCSS (gdy diff zmienia SCSS);
   - SemVer (podgląd i zapis wersji);
   - dla feature'a wysokiej stawki (patrz Fakty projektu, «High-stakes»)
     recenzja dodatkowa Gemini Helium `xhigh` na koncie B (`-Access read`),
     przy blokadzie B Gemini 4 Neon `high` na koncie A. Potwierdzone
     znaleziska poprawiasz przed bramką. Recenzja dodatkowa nie
     liczy się do niezależności recenzji fal ani bramki. FE i BE jako
     osobne kroki. Ocenę po 3 funkcjach opisuje Faza 4b;
   - przegląd zgodności dokumentacji (Faza 4c);
   - brama potwierdzenia — **czeka na właściciela**;
   - commit i push (kod, dokumentacja, wersje);
   - przypadki testowe QA Sphere (Faza 6, pkt 3) — dwa kroki: przegląd
     istniejących i plik podglądu z recenzją innej rodziny; podgląd **czeka
     na właściciela**, potem wysyłka, aktualizacje i oznaczenia `[Removed]` przez `qas.py`
     z `verify` (pominięte tylko z uzasadnieniem z planu);
   - domknięcie: statusy i komentarze w ADO, przekazanie testerowi, raport
     tokenów.

   Nie sklejasz kroków, żeby lista wyglądała krócej, i nie rozbijasz ich na
   pojedyncze briefy.
2. **Faza 1b — plik kroków i publikacja.** Po zatwierdzeniu planu zapisujesz
   listę w `~/.claude/worker-status/tasks/<numer>-kroki.md` z kolumną stanu
   (`do zrobienia` / `w toku` / `zrobione` / `czeka na właściciela` /
   `zablokowane`) i pokazujesz ją w czacie jako pierwszą wiadomość wykonania.
   Przy wznowieniu zadania w nowej sesji czytasz ten plik i zaczynasz od
   „Wznawiam od kroku X/N”.
3. **Linia postępu w każdej wiadomości.** Od Fazy 1b do końca każda
   wiadomość tekstowa do właściciela — także krótka wzmianka między
   wywołaniami narzędzi — zaczyna się od linii:

   `**[Krok X/N]** <nazwa kroku> — <stan> · zostało: <N−X> (dalej: <nazwa następnego kroku>)`

   Stan to jedno z: `start`; `w toku — <konkret, np. 2 z 3 briefów
   odebrane, czekam na Muse (BE)>`; `zrobione — <dowód jednym zdaniem>`;
   `czeka na Ciebie — <czego potrzebujesz>`; `zablokowane — <brakujący
   warunek>`. Początek i koniec każdego kroku to osobna wiadomość; plik
   kroków aktualizujesz w tym samym momencie.
4. **Zmiana listy — jawnie.** Gdy kroków przybywa (runda korekty, dodatkowa
   fala, druga recenzja, poprawki z bramy) albo ubywa (krok okazał się
   zbędny), ogłaszasz to jedną linią: `Lista kroków: N → M — <co doszło lub
   odpadło i dlaczego>`, i poprawiasz plik. Kroki zrobione zachowują numery;
   nowe wstawiasz w kolejności wykonania, a dalsze numery przesuwasz — nigdy
   po cichu.
5. **Odległość do końca bez zgadywania.** „Ile zostało” to liczba
   pozostałych kroków i wskazanie tych, które czekają na właściciela — nie
   szacunek minut ani procent.

## Faza 1 — Plan (po polsku, bez plan mode)

Zanim zlecisz jakikolwiek kod, napisz plan. Nie wchodzisz w plan mode (`EnterPlanMode`): w rozszerzeniu VS Code wyłącza on bypass i każde polecenie, także subagentów, czeka na zgodę właściciela. Plan zapisujesz do pliku w `~/.claude/plans/`, wysyłasz go przez `SendUserFile` ze streszczeniem i pytasz o akceptację (`AskUserQuestion`). Do akceptacji tylko czytasz (sam albo przez `zwiadowca`) i pytasz — bez briefów, edycji i zapisów w ADO.

Plan ustala:

- **Odczyt z ADO** (od 2026-11-05) — work item, rodzica i dzieci czytasz
  zwięźle: `python ~/.claude/bin/ado-wi.py <id> --dzieci` (opcje
  `--pola P1,P2`, `--komentarze N`, `--limit-znakow N`). MCP `wit_work_item` zostaje do
  zapisu i do pól, których skrypt nie zwraca — pełny JSON z MCP zajmował
  ~15 % objętości kontekstu architekta.
- **Decyzje właściciela z góry** — rozstrzygnięcia, od których zależy
  przebieg (zakres, push, deploy PRE, które dokumenty `zatwierdzony`
  dostaną rewizję), zbierasz w planie przed pytaniem o akceptację; w trakcie
  wykonania pytasz tylko o rzeczy nowe. Plan nie zatwierdza wyniku: brama
  potwierdzenia (Faza 5) i akceptacja treści rewizji zostają na miejscu.
- **Dokumentacja (źródło prawdy)** — punkt obowiązkowy planu: mapa
  dokumentacji (dokument, sekcja, id, `status`) i planowane zmiany albo „bez
  zmian” z uzasadnieniem; patrz sekcja „Dokumentacja produktowa — źródło
  prawdy, nigdy pomijana”. Tabela „etap → fala → brief → linia” ma briefy
  dokumentacji przypięte do decyzji, od których zależą. Tabela wskazuje
  wykonawcę przeglądu z Fazy 4c. Przy diffie do ~5 plików i jednym–dwóch
  dokumentach przegląd robisz sam w obowiązkowym formacie (reguła 11);
  w pozostałych przypadkach planujesz brief przeglądu.

Uzupełnienie projektu: `SKILL.md` projektu, sekcja «Uzupełnienia projektu».

- **Makiety z Figmy.** Pobierz makiety pod linkami podanymi w opisie PBI i w
  planie odwołuj się do nich linkami/node-id, nigdy własnym opisem "na oko"
  — UI ma być 1:1 zgodne z Figmą.
Do rzeczy, których Figma nie pokazuje
  (mikrointerakcje, hover, animacje wejścia/wyjścia), zrób research aktualnych
  trendów UI/UX i dobierz rozwiązanie świadomie, nie przez zgadywanie.
  Każdy wybór wyglądu zaczynasz od co najmniej trzech wariantów w HTML
  i pokazujesz je w czacie jako obrazy PNG. Brief Figmy zlecasz po wyborze
  właściciela. Przypadki brzegowe rozwiązujesz w ramach wybranego wariantu,
  bez nowej rundy wariantów.
  Uzupełnienie projektu: `SKILL.md` projektu, sekcja «Uzupełnienia projektu».
- Standard stosu określa `AGENTS.md` danego repozytorium.
- **Najpierw gotowa biblioteka** — globalny `CLAUDE.md`, sekcja
  «Najpierw gotowa biblioteka»; wynik sprawdzania zapisujesz w planie.
  Zależność instaluje architekt przed wysłaniem pierwszego briefu, który jej
  używa.
- **Enumy zamiast union types** — również w szkicach sygnatur w brifach dla
  subagentów, nie tylko w finalnym kodzie.
- **Taski, które nie mają sensu dla tego zadania** (typowo BE/DB przy czysto
  frontendowej zmianie) pomiń w planie realizacji i wypisz je w planie
  z uzasadnieniem — w ADO pójdą na `Rejected` z tym komentarzem w Fazie 1b,
  tuż po zatwierdzeniu planu, nie na koniec.
- Jeżeli w PBI albo w Figmie brakuje specyfikacji potrzebnej do decyzji,
  **zatrzymaj się i zapytaj** zamiast zgadywać.
- **Zakres PBI — podział przy wzroście stawki** — globalny `CLAUDE.md`,
  reguła 14, «Zakres PBI». Lista high-stakes projektu: Faza 4b, patrz Fakty
  projektu, «High-stakes»; pytanie o podział z rekomendacją zadajesz w planie.
- **Graf zależności briefów.** Tabela „etap → fala → brief → linia” ma
  kolumnę „zależy od”. Kontrakt (sygnatury, kształt DTO) zapisujesz
  dosłownie w każdym briefie, który od niego zależy. Potok i rozmiar
  briefów: globalny `CLAUDE.md`, reguły 14–15.
- **Klasyfikacja każdego briefu przed doborem**, także recenzenckiego:
  globalny `CLAUDE.md`, sekcja «Twarde bramki». Stawka obejmuje listę
  high-stakes z Fazy 4b (patrz Fakty projektu, «High-stakes») i pliki
  niosące niezmiennik; oceniasz też wpływ przekrojowy (jeden plik
  współdzielonego API może zmienić kilka przepływów); test oracle to test
  jednostkowy, integracyjny,
  przegląd w przeglądarce, PRE albo inny dowód, z dowodami odbioru
  i kryteriami ukończenia.
- **Dobór per brief w dwóch krokach**, opisany w Fazie 2: eliminacja
  niekwalifikujących się par według twardych ograniczeń, potem wybór
  najlepszej dopuszczonej pary na podstawie dowodów. Plan zawiera tabelę
  „etap → fala → brief → linia” z torami pobocznymi (Figma, dokumentacja, ADO)
  przypiętymi do decyzji, od której zależą. Dla wykonawcy **i recenzenta**
  zapisujesz dokładny **model + native effort**, krótkie uzasadnienie,
  **pewność** (`wysoka / średnia / niska`), **dopuszczone alternatywy**
  (linia/model/native effort, albo jawnie brak) i **status dostępności**
  (`znany / ostrzegawczy / zablokowany / nieznany`) ze źródłem i czasem
  odczytu sygnału.
- **Lista kroków 1…N** — punkt obowiązkowy, ostatni w planie; szkielet
  i format w sekcji „Lista kroków i postęp”. Plan bez niej jest niekompletny.
- **Kontrola planu przed pokazaniem**: lista kroków obejmuje cały cykl
  do domknięcia, a żaden wybór nie omija high-stakes,
  faktycznego dostępu do Figmy/narzędzi, uprawnień, jednej warstwy na brief,
  rozłączności celów fali, niezależności rodziny recenzenta ani ograniczeń
  skilli pomocniczych. Codex może dostać kwalifikującą się implementację
  już w planie. Nie dyskwalifikujesz planu na podstawie samej kategorii
  zadania ani proporcji przydziałów.
- **Dostępność bez zgadywania** — sygnały, statusy i ponowna
  kwalifikacja po limicie: globalny `CLAUDE.md`, reguła 2.
- **Bramka końcowa** — plan mówi wprost, czy feature jest wysokiej
  stawki (lista w Fazie 4b — patrz Fakty projektu, «High-stakes»),
  i jeśli tak, przewiduje bramkę: globalny `CLAUDE.md`, reguła 6.
- **Scenariusz weryfikacji w przeglądarce** (`browser-check`, od 5.16):
  plik JSON w scratchpadzie sesji — specyfikacja odbioru, którą piszesz
  w planie jak kryteria akceptacji, nie test w repo produktu (testów E2E
  w repo nie piszemy — patrz Fakty projektu, «Testy E2E»); nie zastępuje
  czerwonego testu Buga z Fazy 3, poza jej
  wyjątkiem przeglądarkowym. `matrix`: trasy
  zmienione przez feature × viewporty projektu (patrz Fakty projektu,
  «Ekrany odniesienia»), z `waitFor`
  na elemencie gotowości. `flows` (opcjonalnie, 2–5 przejść): cel
  nazywający drogę słowami interfejsu (Jev czyta dosłownie), `forbidden`
  dla akcji nieodwracalnych i asercje **efektu** (wartość po zapisie,
  `within` dla elementów powtarzalnych, URL po `pathname`), których stan
  wyjściowy nie spełnia, nie samego komunikatu. `testData` wyłącznie
  syntetyczne — trafia do Jev jawnie (w tekście strony maskowane są tylko
  sekrety, e-maile i telefony; reszta też idzie do Jev).
  Akcje z zapisem w obszarach z listy high-stakes Fazy 4b nie idą do
  `flows` — ich dowodem są testy jednostkowe i integracyjne; w przeglądarce
  co najwyżej ekran bez akcji nieodwracalnej. Feature bez zmian UI:
  scenariusz pomijasz z uzasadnieniem w planie.

Uzupełnienie projektu: `SKILL.md` projektu, sekcja «Uzupełnienia projektu».

- **Gdy work item to Bug**, plan ma dodatkowo wskazać **test, który udowodni
  błąd**: jego rodzaj (spec Vitest / test xunit — nigdy test E2E w kodzie
  repo), plik i nazwę, dokładne kroki odtworzenia zamienione na asercje oraz
  oczekiwany wynik po naprawie. Błąd widoczny wyłącznie w prawdziwej
  przeglądarce dowodzisz odtworzeniem Playwrightem (artefakt sesji, nie test
  w kodzie) — wyjątek przeglądarkowy z Fazy 3; plan wskazuje wtedy jego
  wariant (interaktywny / czysto wizualny).
  - **Dwie ręce.** Dowód BEFORE/AFTER i łatka to osobne briefy dla różnych
    wykonawców; autor łatki nie wykonuje ani nie edytuje dowodu. Łatka powstaje
    dopiero po przyjętym BEFORE.
  Uzupełnienie projektu: `SKILL.md` projektu, sekcja «Uzupełnienia projektu».
  Bez tego punktu plan buga jest niekompletny —
  patrz Faza 3, „Bug: test first”.
- **SemVer i dostępność (komentarz z Fazy 6).** Dla każdego zmienionego repo
  aplikacji: wybrany bump (`major` / `minor` / `patch` / `none`),
  jednozdaniowe uzasadnienie z diffa oraz para stare→nowe z podglądu skryptu.
  Numeru nie zgadujesz — arytmetykę liczy skrypt.
- **Przypadki testowe QA Sphere (Faza 6, pkt 3).** Plan przewiduje ten krok
  dla każdego PBI i Buga, który zmienia zachowanie widoczne dla testera.
  Pomijasz go tylko z uzasadnieniem w planie: zadanie bez takiej zmiany
  (refaktor albo aktualizacja zależności bez taska `Manual tests` / `Retest`,
  sama dokumentacja).

## Faza 1b — Otwarcie w ADO (po zatwierdzeniu planu, przed pierwszym briefem)

Pierwsze działanie po akceptacji planu, **zanim wyślesz jakikolwiek
brief**: praca, która zaraz ruszy, ma być widoczna w ADO jako trwająca.
Jeden `mcp__azure-devops__wit_work_item_write` `action: update_batch`:

1. **PBI / Bug → `In Progress`.**
2. **Wszystkie taski deweloperskie, które plan przewiduje do wykonania**
   (FE/BE/DB/Figma; dla Buga sub-task `Fix`) **→ `In Progress` — od razu
   wszystkie, nie etap po etapie.** Stan mówi „tym się zajmuję lub zaraz
   zajmę", nie „to właśnie się dzieje w tej minucie".
   Uzupełnienie projektu: `SKILL.md` projektu, sekcja «Uzupełnienia projektu».
3. **Taski wypisane w planie jako nieadekwatne → `Rejected`** z komentarzem
   uzasadniającym z planu (`wit_work_item_comment_write` przed zmianą stanu).
4. **Marker zużycia tokenów.** Tuż po batchu ADO uruchom
   `python $env:USERPROFILE\.claude\bin\token-report.py start --task <numer PBI/Buga> --title "<tytuł work itemu>"`
   (PowerShell). Marker w `~/.claude/worker-status/tasks/<numer>.json`
   wyznacza początek liczenia i listę sesji Claude'a; przy wznowieniu
   zadania w nowej sesji (po `/clear`, w nowym oknie) wywołaj to samo
   polecenie ponownie — dopisze bieżącą sesję, nie zresetuje startu.
   Bez markera raport z Fazy 6 nie ma czego policzyć.
5. **Dziennik rozbieżności dokumentacji.** Obok markera zakładasz
   `~/.claude/worker-status/tasks/<numer>-dokumentacja.md` z mapą
   dokumentacji z planu i pustą tabelą dziennika (format w sekcji
   „Dokumentacja produktowa”). Przy wznowieniu zadania plik już istnieje —
   czytasz go, nie zakładasz od nowa.
6. **Plik kroków i pierwsza linia postępu.** Zapisujesz listę kroków z planu
   w `~/.claude/worker-status/tasks/<numer>-kroki.md`, krok otwarcia
   oznaczasz jako `zrobione` i pokazujesz całą listę w czacie, zaczynając od
   `**[Krok 1/N]** Otwarcie w ADO — zrobione …` (sekcja „Lista kroków
   i postęp”). Dopiero potem wysyłasz pierwszy brief.

Przed zapisem zweryfikuj nazwę stanu przez `mcp__azure-devops__wit_work_item`
`action: get_type` dla każdego typu (`Task`, `Product Backlog Item`, `Bug`) —
`In Progress` istnieje na wszystkich trzech (odczyt API 2026-08-02), ale
literówka w nazwie stanu to błąd API dopiero po całym batchu. **Zweryfikuj
przez zwróconą treść odpowiedzi** — dowodem jest stan pola w odpowiedzi, nie
brak wyjątku. Work item już w `In Progress` pomiń bez błędu; work item
w `Done` / `Rejected` / `Removed` zgłoś mi zamiast cofać jego stan.

Jeśli plan wraca do poprawy po tej fazie, stany zostają — tylko nowo
odrzucone taski dostają `Rejected`, a taski przywrócone do zakresu
`In Progress`.

## Faza 2 — Wykonanie: architekt + linie wykonawcze + recenzent

Reguły routingu są w globalnym `CLAUDE.md` (`~/.claude/CLAUDE.md`). W sesji Claude Code ten plik jest w kontekście od startu; architekt na innym silniku czyta go na starcie zadania. Przy rozbieżności między tym skillem a globalnym `CLAUDE.md` obowiązuje globalny `CLAUDE.md`. Ta część opisuje tylko, jak procedura stosuje te reguły.

Poniżej część Fazy 2 o routingu (kwalifikacja, wybór linii i recenzentów, limity, high-stakes); wykonanie fal jest w `faza-2-fale.md`.

### Dobór modelu i natywnego effortu per brief

Jednostka doboru: brief wykonawczy albo recenzencki (globalny `CLAUDE.md`, «Twarde bramki»). Możliwości
i ograniczenia linii: sekcja «Macierz możliwości, uprawnień i ograniczeń».
Mechanikę wywołań (komendy, `-Access`, szablony briefów) opisuje
`external-workers` — ten skill nie decyduje „kiedy”.

**Krok 1 — kwalifikacja kandydatów.** Na podstawie klasyfikacji z Fazy 1
odrzuć pary model–native effort niespełniające choć jednego twardego warunku.
Twarde warunki: high-stakes, Figma, narzędzia i kontekst, recenzent, zakres
briefu, obsługa pary, skille pomocnicze — globalny `CLAUDE.md`, sekcja
«Twarde bramki». Uzupełnienia projektu do routingu: `SKILL.md` projektu,
«Uzupełnienia projektu». Dopuszczone pary zapisujesz w planie, w tabeli
„etap → fala → brief → linia” (Faza 1, «Dobór per brief w dwóch krokach»).

Recenzenta kwalifikujesz i wybierasz wg kroków 1–2: globalny `CLAUDE.md`,
reguła 13. Recenzenta i jednostkę recenzji ustalasz już w planie, dla każdego
briefu.

**Krok 2 — wybór spośród dopuszczonych par.** Z par dopuszczonych w kroku 1
wybierasz wykonawcę per brief, a recenzenta per jednostka recenzji
(reguła 13); w tabeli planu briefy objęte jedną recenzją wskazują wspólną
jednostkę. Kryteria wyboru: globalny `CLAUDE.md`, sekcja «Preferencje».
Decyzję — model, native effort, uzasadnienie, pewność, alternatywy i status
dostępności — zapisujesz w planie (Faza 1, «Dobór per brief w dwóch
krokach»), a decyzję o recenzencie także w briefie recenzenckim, również po
ponownej kwalifikacji. Szczegółowe preferencje linii
(brief bez Figmy, praca pomocnicza, drabina Gemini, tempo tygodnia, pula
Codexa): globalny `CLAUDE.md`, reguły 2–3 i 7.

**Walidacja wykonawców w fali pozostaje obowiązkowa.** Równoległość briefów,
sprawdzenia wykonawcy i odbiór architekta: globalny `CLAUDE.md`, reguła 14.
Brief jedynego wykonawcy BE w fali każe uruchamiać `dotnet build` i `dotnet
test --filter <klasy testów briefu>` ze zmienną bazy testowej z Faktów
projektu («Testy BE»); bez niej testy SQL są po cichu pomijane.

**Dane zewnętrzne tylko pomocniczo.** Indeksy i ceny Artificial Analysis
są kontekstem, nie dowodem jakości briefu (globalny `CLAUDE.md`, «Dowody
jakości»); sposób odczytu API opisuje
`docs/routing-historia.md` w repozytorium `Claude_Skills`.

Brief krótki = tani. Rozmiar briefu i koszt kontekstu: globalny `CLAUDE.md`,
reguła 15.

**Preferencje jakościowe — nie hard gates.** Dotychczasowe wyniki linii:
globalny `CLAUDE.md`, sekcja «Preferencje».

**Pułapki routingu** (goły `Agent`, statusy dostępności, limity, Figma
u Muse, koszt startu subagenta, koszt recenzji, rodzina recenzenta):
globalny `CLAUDE.md`, reguły 1–2, 5 i 13 oraz sekcje «Twarde bramki»
i «Koszt».
