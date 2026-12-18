## Mapa plików procedury

Ten plik (`rdzen.md`) czytasz na starcie zadania, razem z `SKILL.md` projektu. Resztę czytasz z katalogu `$D` dopiero przy wejściu w fazę (`cat "$D/<plik>"`), plik fazy razem z sekcją `fazy-projektu.md` dla tej fazy:

- `rdzen.md` (ten plik) — mapa, wstęp, Rola sesji głównej, Dokumentacja produktowa, Lista kroków i postęp, Faza 1, Faza 1b i routing z Fazy 2 (kwalifikacja, macierz, wybór linii i recenzentów, limity, high-stakes, pułapki);
- `faza-2-fale.md` — wykonanie fal z Fazy 2 (pakiet, baza, `fala-odbior.py`, odbiór briefu i fali, korekty, tory poboczne): przed pierwszą falą;
- `faza-3-etap.md` — Faza 3 (odbiór w przeglądarce, Bug test-first, wyjątki): przed pierwszą walidacją etapu albo przed dowodem Buga;
- `faza-4-audyt-scss.md` — Faza 4 (audyt SCSS): gdy diff zawiera SCSS, przed bramą;
- `faza-4b-recenzja.md` — Faza 4b (recenzja niezależna): przy pierwszej odebranej jednostce recenzji;
- `faza-4c-zgodnosc-dokumentacji.md` — Faza 4c (przegląd zgodności dokumentacji z implementacją): przed bramą;
- `faza-5-brama.md` — Faza 5 (brama potwierdzenia): gdy wynik jest gotowy do akceptacji; gdy commit/push nie jest autoryzowany, już w Fazie 5 przeczytaj pkt 5 w `faza-6-domkniecie.md` i uzupełnienie do pkt 5 w sekcji «Faza 6» pliku `fazy-projektu.md`; raport bramy niesie wypełniony szablon.
- `faza-6-domkniecie.md` — Faza 6 (domknięcie po potwierdzeniu): po potwierdzeniu właściciela.

Po kompakcji kontekstu przeczytaj ponownie `rdzen.md` i plik bieżącej fazy.

## Wstęp

Pliki procedury (`SKILL.md` projektu, `rdzen.md`, pliki faz i `fazy-projektu.md`) są **źródłem prawdy** — repozytoria projektu trzymają wyłącznie cienki loader `implement-ado-feature-<projekt>` (nazwy loaderów: patrz Fakty projektu, «Skille i loadery»), który pobiera `SKILL.md` z GitHuba, a `SKILL.md` dociąga resztę w Kroku 0 (tak samo `azure-devops-<projekt>` / `fix-devops-bug-<projekt>` / `qasphere-test-generator`). Zmiany w procedurze rób w tych plikach, nigdy w loaderze.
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
   (Faza 1b); na końcu triażuje recenzje (Gemini, Muse, Sol, bramka końcowa)
   i przegląd zgodności dokumentacji (Faza 4c), prowadzi bramę
   potwierdzenia, robi commit/push, uzgadnia przypadki testowe w QA Sphere
   (`qasphere-test-generator`, Faza 6, pkt 3) i statusy końcowe (MCP do ADO
   ma też Gemini; Muse nie ma żadnego MCP (właściciel, 2026-11-26);
   Figmę — Claude, Codex i Gemini).

**Sesja główna nie pisze kodu, nie pisze testów, nie przepisuje po wykonawcy
i nie czyta dwudziestu plików „żeby sprawdzić"** — każde z tych działań to
brief do właściwej linii. Implementacja wymagająca Opusa (brief wysokiej
stawki — o ile lista high-stakes projektu nie jest pusta, patrz Fakty
projektu, «High-stakes» — albo za trudny dla Sonneta) idzie do nazwanego
subagenta
`wykonawca-opus` (opus `xhigh`, od 2026-09-25). Jedyny wyjątek to reguła 11
z globalnego `CLAUDE.md`: jednolinijkowa zmiana, przy której brief kosztuje
więcej niż robota. `xhigh` sesji (od 2026-09-28 — `max` to przerost formy nad
treścią) jest po to, żeby decyzje i walidacja były najlepsze w całym łańcuchu
— nie po to, żeby tym effortem pisać komponenty.

**Pliki pracy (od 5.29, 2026-10-19).** Domyślnym miejscem na pliki pośrednie
jest scratchpad sesji. Do `D:\projects\DTCode\_robocze\<numer>-<rodzaj>\`
(np. `<numer>-qasphere`, `<numer>-recenzja`, `<numer>-weryfikacja`) idzie tylko to,
co worker ma przeczytać sam (diff, `context.json`, plik podglądu, scenariusz
— `agy` czyta wyłącznie `D:\projects\DTCode`, scratchpad na C: jest dla niego
niewidoczny), oraz to, co musi przeżyć sesję. **Nigdy osobny folder
w korzeniu `D:\projects\DTCode`** — katalogi bez kroku sprzątania zostają
na zawsze. Katalogi zadania usuwa Faza 6
(pkt 9); przerwane przed nią usuwa hook sesji
`~/.claude/bin/sprzatanie-robocze.mjs` po 14 dniach bez zmian, chyba że
w korzeniu folderu leży plik `.zachowaj`. Workerzy nie sprzątają — hook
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
   oraz wznowienie zadania w nowej sesji — przy wznowieniu czytasz go
   jako pierwszy, przed briefami kolejnej fali.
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
     niezależna z poprawkami**; kroki się nakładają — recenzja jednostki
     (brief niezmiennika albo komplet fali jednej rodziny autora) rusza
     zaraz po jej odbiorze, a krok recenzji zamyka komplet recenzji
     i pełna walidacja fali;
   - dla Buga zamiast pierwszej fali: czerwony test → odbiór czerwieni →
     łatka → ten sam test zielony i cały pakiet;
   - audyt SCSS (gdy diff zmienia SCSS);
   - SemVer (podgląd i zapis wersji);
   - recenzja dodatkowa Gemini 4 Carbon `high`, potem bramka końcowa Sol
     `max` (gdy feature jest wysokiej stawki według listy high-stakes projektu
     — patrz Fakty projektu, «High-stakes»; FE i BE jako osobne kroki);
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

## Faza 1 — Plan (Plan Mode, po polsku)

Zanim zlecisz jakikolwiek kod, wejdź w Plan Mode i ustal:

- **Odczyt z ADO** (od 2026-11-05) — work item, rodzica i dzieci czytasz
  zwięźle: `python ~/.claude/bin/ado-wi.py <id> --dzieci` (opcje
  `--pola P1,P2`, `--komentarze N`, `--limit-znakow N`). MCP `wit_work_item` zostaje do
  zapisu i do pól, których skrypt nie zwraca — pełny JSON z MCP zajmował
  ~15 % objętości kontekstu architekta.
- **Decyzje właściciela z góry** — rozstrzygnięcia, od których zależy
  przebieg (zakres, push, deploy PRE, które dokumenty `zatwierdzony`
  dostaną rewizję), zbierasz w planie przed `ExitPlanMode`; w trakcie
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
- **PrimeNG maksymalnie, stylowania minimalnie.** Komponenty, design system
  PrimeNG i nasze tokeny kolorów — unikaj w jak najwyższym stopniu stylowania
  per komponent (własny CSS/SCSS). Do układu i responsywności strony używaj
  grida Bootstrapa (`src/vendor/bootstrap-grid.min.css`) zamiast własnych
  media query/flexboksa tam, gdzie grid wystarcza.
- **Najpierw gotowa biblioteka** (właściciel, 2026-12-08; sekcja „Najpierw
  gotowa biblioteka” w globalnym `CLAUDE.md`). Zanim plan zleci własny kod
  ogólnego mechanizmu (widżet UI, obróbka obrazów i plików, parsowanie,
  wykresy, edytor, przeciąganie itp.), sprawdzasz po kolei:
  1. co projekt już ma (PrimeNG, Angular CDK, obecne zależności FE i BE);
  2. darmową, utrzymywaną bibliotekę (MIT, Apache-2.0, BSD, ISC), ocenioną
     na faktach z rejestru pakietów i jej kodu: wydanie w ~12 miesięcy,
     peer dependencies, klawiatura i ARIA, SSR i praca bez Zone.js, brak
     skryptów instalacyjnych, rozmiar, pokrycie wymagań;
  3. dopiero potem własny kod.

  Plan podaje bibliotekę z wersją i odrzuconych kandydatów z powodem albo
  uzasadnia własny kod. Różnicę zachowania biblioteki od dokumentacji
  rozstrzyga właściciel w planie. Zależność instaluje architekt przed briefem,
  który jej używa; brief podaje bibliotekę, wersję i API.
- **Enumy zamiast union types** — również w szkicach sygnatur w brifach dla
  subagentów, nie tylko w finalnym kodzie.
- **Taski, które nie mają sensu dla tego zadania** (typowo BE/DB przy czysto
  frontendowej zmianie) pomiń w planie realizacji i wypisz je w planie
  z uzasadnieniem — w ADO pójdą na `Rejected` z tym komentarzem w Fazie 1b,
  tuż po zatwierdzeniu planu, nie na koniec.
- Jeżeli w PBI albo w Figmie brakuje specyfikacji potrzebnej do decyzji,
  **zatrzymaj się i zapytaj** zamiast zgadywać.
- **Zakres PBI — podział przy wzroście stawki** (od 2026-11-16, reguła 14).
  Plan może odkryć pracę ponad treść PBI, która podnosi klasę stawki:
  migrację danych, plik niezmiennika z listy high-stakes projektu (Faza 4b;
  patrz Fakty projektu, «High-stakes») albo dołączenie innego
  PBI. Wtedy w pytaniu do właściciela rekomendujesz podział: najpierw zakres
  PBI z własną bramą, rozszerzenie jako osobny PBI. Łączenie rekomendujesz
  tylko wtedy, gdy nie podnosi stawki prostszej części.
- **Graf zależności briefów** (od 2026-11-16, potok z reguły 14). Tabela
  „etap → fala → brief → linia” ma kolumnę „zależy od”. Briefy zależne tylko
  od decyzji i kontraktu startują w pierwszej fali: dokumentacja, FE według
  kontraktu DTO, testy według kontraktu. Kontrakt (sygnatury, kształt DTO)
  zapisujesz dosłownie w obu briefach. Brief `wykonawca-opus` obejmuje jeden
  niezmiennik (≤ ~100 wywołań, ≤ ~200 tys. kontekstu, reguła 15), a fakty
  potrzebne wykonawcy zbierasz z góry przez `zwiadowca`.
- **Klasyfikacja każdego briefu przed doborem**, także recenzenckiego:
  stawka i skutki błędu (w tym lista high-stakes z Fazy 4b — patrz Fakty
  projektu, «High-stakes» — oraz pliki niosące niezmiennik); niepewność/nowość;
  zależności, zakres plików i wpływ przekrojowy;
  potrzebne narzędzia, uprawnienia i kontekst (Figma, repo FE/BE, Playwright,
  QA Sphere, kontekst sesji); dostępny **test oracle** (test jednostkowy,
  integracyjny, przegląd w przeglądarce, PRE lub inny dowód) i **dowody odbioru**
  wraz z kryteriami ukończenia. Niewiadoma dotycząca produktu, API,
  bezpieczeństwa, danych lub kryterium odbioru pozostaje pytaniem do
  właściciela; wykonawca nie rozstrzyga jej sam.
- **Dobór per brief w dwóch krokach**, opisany w Fazie 2: eliminacja
  niekwalifikujących się par według twardych ograniczeń, potem wybór
  najlepszej dopuszczonej pary na podstawie dowodów. Plan zawiera tabelę
  „etap → fala → brief → linia” z torami pobocznymi (Figma, dokumentacja, ADO)
  przypiętymi do decyzji, od której zależą. Dla wykonawcy **i recenzenta**
  zapisujesz dokładny **model + native effort**, krótkie uzasadnienie,
  **pewność** (`wysoka / średnia / niska`), **dopuszczone alternatywy**
  (linia/model/native effort, albo jawnie brak) i **status dostępności**
  (`znany / ostrzegawczy / zablokowany / nieznany`) ze źródłem i czasem
  odczytu sygnału. Brak lokalnych wyników podobnego briefu oznacza niską
  pewność. Nazwy effortów różnych dostawców nie oznaczają równoważnej jakości.
  Liczba briefów per linia to bilans obciążenia, nie kryterium poprawności.
- **Lista kroków 1…N** — punkt obowiązkowy, ostatni w planie; szkielet
  i format w sekcji „Lista kroków i postęp”. Plan bez niej jest niekompletny.
- **Kontrola planu przed pokazaniem**: lista kroków obejmuje cały cykl
  do domknięcia, a żaden wybór nie omija high-stakes,
  faktycznego dostępu do Figmy/narzędzi, uprawnień, jednej warstwy na brief,
  rozłączności celów fali, niezależności rodziny recenzenta ani ograniczeń
  skilli pomocniczych. Codex może dostać kwalifikującą się implementację
  już w planie. Nie dyskwalifikujesz planu na podstawie samej kategorii
  zadania ani proporcji przydziałów.
- **Dostępność bez zgadywania**: nie prosisz o `/usage`; hook
  `~/.claude/bin/limity-hook.mjs` dostarcza sygnały Claude'a (`[limity Claude]`
  z tempem tygodnia) oraz zapas Codexa i Muse (`[pule]`), a wrappery
  rzeczywiste komunikaty limitu innych linii. Nie szacujesz procentu limitu
  na podstawie braku danych ani historii przydziałów. Blokada lub rzeczywiste
  niepowodzenie wymaga ponownej kwalifikacji wg Fazy 2, nie stałego fallbacku.
- **Bramka końcowa** — plan mówi wprost, czy feature jest wysokiej
  stawki (lista w Fazie 4b — patrz Fakty projektu, «High-stakes»),
  i jeśli tak, przewiduje recenzję `gpt-6.2-sol`
  `max` całego diffu po recenzjach etapów. Przy dużym diffie FE i BE mają
  osobne przebiegi: równoległe, gdy `[pule]` pokazuje zapas okna 5 h Codexa
  na oba, inaczej sekwencyjne (reguła 6).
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

Pierwsze działanie po wyjściu z Plan Mode, **zanim wyślesz jakikolwiek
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

Poniżej część Fazy 2 o routingu (kwalifikacja, macierz, wybór linii i recenzentów, limity, high-stakes, pułapki); wykonanie fal jest w `faza-2-fale.md`.

### Dobór modelu i natywnego effortu per brief

Jednostką doboru jest brief, nie numer ani typ work itemu. Globalna matryca
`~/.claude/CLAUDE.md` opisuje możliwości i ograniczenia; nie stanowi stałego
przydziału „rodzaj pracy → model”. Mechanikę wywołań (komendy, `-Access`,
szablony briefów) opisuje `external-workers` — ten skill nie decyduje „kiedy”.

**Krok 1 — kwalifikacja kandydatów.** Na podstawie klasyfikacji z Fazy 1
odrzuć pary model–native effort niespełniające choć jednego twardego warunku:

- high-stakes: pliki niezmiennika z listy high-stakes projektu (patrz
  Fakty projektu, «High-stakes») oraz briefy za trudne dla Sonneta
  (współbieżność, niezmienniki bezpieczeństwa, logika przekrojowa z cichym
  błędem) pozostają na `wykonawca-opus` (Opus `xhigh`), nie ze względu
  na wolumen (jedynym innym autorem jest ramię próby C2
  `wykonawca-sonnet-xhigh`, reguła 14 globalnego `CLAUDE.md`); zachowany
  wyjątek blokady hooka opisano niżej.
  Uzupełnienia projektu do routingu: `SKILL.md` projektu, «Uzupełnienia projektu».
  Ekrany, szablony, style i i18n bez niezmiennika oceniasz osobno.
  **Plaster dzielisz** (od
  2026-11-01, reguła 3): brief `wykonawca-opus` wymienia imiennie pliki
  niosące niezmiennik, z uzasadnieniem dla każdego; reszta plastra (DTO,
  mapowania, podpięcie endpointu, ekran, i18n, testy bez niezmiennika) idzie
  osobnym briefem tej samej fali do innej kwalifikującej się linii — o ile
  pliki są rozłączne, a kontrakt między nimi (sygnatury, kształt DTO) oba
  briefy zapisują dosłownie; inaczej zostaje w briefie Opusa. Wpis rejestru
  podaje „pliki niezmiennika / pliki briefu”. Gemini nigdy nie pisze
  plików niezmiennika (recenzuje je tylko Gemini 4 Neon `xhigh` w próbie G4
  i Gemini 4 Carbon `high` jako recenzent dodatkowy);
- Figma: wykonawca ekranu z makiety sam pobiera kontekst projektu;
  wymagany jest faktyczny dostęp do Figmy. Link lub transkrypcja makiety
  nie zastępuje dostępu. Muse nie kwalifikuje się do Figmy; Gemini — z dostępem potwierdzonym w sesji (właściciel, 2026-11-26).
  Próba A/B linii Figmy zamknięta 2026-10-12: w linii Claude'a ekrany
  z Figmy zostają przy `wykonawca` (Sonnet 5.5 `high`);
- próba testera zamknięta 2026-10-13 (reguła 14 globalnego `CLAUDE.md`):
  w linii Claude'a briefy testów idą do `tester`, który biegnie na
  Haiku 5.5 `xhigh` (wcześniej Sonnet 5.5 `medium`); recenzenta wybierasz
  per brief jak dla każdego innego briefu;
- narzędzia, repozytoria, uprawnienia oraz potrzebny kontekst muszą być
  dostępne w wybranej linii; brak dziedziczenia sesji wymaga samodzielnego
  briefu, a brak nieprzenoszalnego kontekstu wyklucza kandydata;
- wykonawca musi móc bezpiecznie zapisywać i weryfikować własne pliki;
  recenzent działa tylko do odczytu, ma kompetencje do stawki i zakresu
  oraz pochodzi z innej rodziny niż autor (Faza 4b). Niezależność końcowej
  bramki Sol (rodzina Codex) dotyczy plików niosących niezmiennik high-stakes: te
  zawsze pisze `wykonawca-opus` (wyjątek CZERWONEGO: Muse Wonder Full `max`;
  ramię próby C2: `wykonawca-sonnet-xhigh`), więc
  bramka z rodziny Codex jest wobec nich niezależna. Codex może pisać
  briefy bez niezmiennika w funkcji high-stakes (ekrany, szablony, style,
  i18n, testy bez niezmiennika); ich niezależność zapewnia recenzja fali
  z rodziny innej niż Codex, a bramka czyta cały diff funkcji, także te
  pliki, ale dla nich nie zastępuje recenzji fali;
- każdy brief obejmuje jedną warstwę; równoległe cele muszą być rozłączne.
  Zakres i test oracle muszą być wykonalne zgodnie z regułami walidacji fali;
- obowiązują ograniczenia skilli pomocniczych. QA Sphere zachowuje własne
  reguły autora, recenzenta i skryptu publikującego `qas.py` — ogólny routing
  ich nie nadpisuje. Fable nadal nie jest recenzentem;
- model oraz natywny effort muszą być obsługiwane w danym narzędziu.
  Agent Claude'a musi być nazwany i nieść jawny effort w definicji;
  nie wolno obchodzić blokady hooka ani podstawiać dziedziczonego effortu.

Recenzenta kwalifikujesz i wybierasz wg kroków 1–2 Fazy 2: tylko odczyt,
narzędzia i kontekst, kompetencje do zakresu i stawki oraz niezależna
rodzina. Dla wyższej stawki wymagana jest wyższa klasa recenzji; tania
konfiguracja bez tej zdolności odpada w kroku 1. Model/native effort,
uzasadnienie, pewność, alternatywy i status dostępności zapisujesz
w briefie recenzenckim. Sol jest kandydatem bez czekania na limit, ale
nie recenzuje kodu rodziny Codexa; Muse nie recenzuje Muse, Gemini
Gemini (Claude przez `agy` to rodzina Claude). Fable nie recenzuje (ta sama rodzina co Sonnet i Opus).
Przy niskiej stawce preferujesz Sola `high` (tylko,
gdy `[pule]` pokazuje zapas tygodnia Codexa na bramkę) albo Gemini 4 Neon
`medium` przed Muse (mniej zawyżonych P0/P1 do obalenia — zmierzone na Sparku 1.3,
decyzja właściciela 2026-10-12 — oraz tygodniowa pula Muse); przy wyższej
stawce Muse jest kandydatem z parą z tabeli reguły 8: Wonder Full `max`
dla plików niezmiennika (w limicie Wondera; w próbie G4 naprzemiennie
z Gemini 4 Neon `xhigh`), Spark `max`, Gemini 4 Neon `high` (od 2026-11-24) albo Sol `high`
(przy zapasie na bramkę) dla średniej stawki (wcześniej sam Spark `max`). **Recenzent dodatkowy**
(właściciel, 2026-11-24, reguła 13): cały diff feature'a wysokiej stawki
czyta dodatkowo Gemini 4 Carbon `high` (`-Access read`), raz,
po recenzjach fal i poprawkach, przed bramką Sol, FE i BE osobno;
potwierdzone znaleziska poprawiasz przed bramką. Nie zastępuje recenzji
ani bramki i nie recenzuje pracy Gemini.

**Jednostka recenzji** (od 2026-11-16, reguła 13):
- **brief z plikiem niezmiennika** — recenzja per brief;
- **briefy bez niezmiennika** — jedna recenzja na falę i rodzinę autora,
  cały diff fali tej rodziny w jednym przebiegu;
- **fala mieszana** — dzielisz zmiany według autora i każdemu zbiorowi
  dajesz recenzenta z innej rodziny niż jego autor;
- **feature bez niezmiennika mieszczący się w jednej fali** — jeden przebieg
  na cały feature, gdy recenzent jest z innej rodziny niż każdy autor.

**Krok 2 — wybór spośród dopuszczonych par.** Architekt wybiera wykonawcę
i recenzenta na podstawie lokalnych wyników podobnych briefów z
`docs/model-routing-evaluation.md` w repo `Claude_Skills`, przewidywanej
liczby/kosztu korekt, czasu do akceptacji i wiarygodnego sygnału dostępności.
Złożoność, niepewność/nowość briefu oraz jego zależności wpływają też na
dobór natywnego effortu.
**Brief bez Figmy i bez niezmiennika — Sonnet na równi z innymi liniami**
(właściciel, 2026-12-10, reguła 3): kwalifikujesz go do `wykonawca` (Sonnet),
Sparka `max`, Gemini 4 Neon (`medium`, złożony `high`) albo krótkiego briefu
Codexa (≤ 5 plików) według lokalnych wyników archetypu, czasu do akceptacji
i zapasu pul; żadna linia nie ma pierwszeństwa. Recenzja innej rodziny
i odbiór architekta bez zmian. **Pracę pomocniczą też rozkładasz**
(właściciel, 2026-11-24: używać także innych silników, nie przenosić całej
pracy z Claude'a): testy według wzorca — `tester`, Spark `max` albo Neon
`low`/`medium` (czerwony test Buga zostaje u `tester`); fakty z repo —
`zwiadowca`, Hydrogen `low` (proste) albo Neon `low` (odczyt,
`ścieżka:linia`); mechanika z gotową treścią — `mechanik` albo Hydrogen
`low` (wyrocznia: diff i lint). **Drabina Gemini** (właściciel, 2026-12-02,
reguła 3 globalnego `CLAUDE.md`): najniższy stopień, który udźwignie
brief, bo pula liczy koszt tokenów, a token Hydrogena kosztuje połowę
Neona;
delegowany audyt a11y — `audytor-a11y` albo Neon `xhigh` (odczyt, inna
rodzina niż autor audytowanego kodu). **Tempo tygodnia**
(reguła 2): przy wyprzedzeniu tempa w linii
`[limity Claude]` powyżej +10 pp fale bez niezmiennika mogą iść do
`koordynator-fali` (pilotaż D), recenzje poza Wonderem, briefy bez Figmy
poza Claude'em; powyżej +20 pp na Opusie zostaje tylko projekt, pliki
niezmiennika i odbiór. To wskazówka, nie blokada.
Codex jest pełnoprawnym kandydatem do kwalifikujących się briefów już
w planie — nie czeka na limit innej linii. Działa jednak na ChatGPT Plus,
czyli najmniejszej puli: przy każdej kwalifikacji Codexa liczysz zużycie jego
puli (bez długich przebiegów i effortów nieuzasadnionych briefem). Zapas
czytasz z linii `[pule]` hooka (`codex app-server`: procent okna 5 h
i tygodnia, reset, darmowe resety); bez świeżego odczytu sygnał jest
`nieznany` — procentu nie szacujesz z historii ani z ceny. W funkcji
high-stakes Codex dostaje co najwyżej krótkie briefy bez niezmiennika
(≤ 5 plików, effort nie wyższy niż `high`) i tylko wtedy, gdy tydzień
zostawia zapas na bramkę; dłuższe lub cięższe idą do innej dopuszczonej
linii. Po pierwszym komunikacie limitu Codexa przed bramką
(sygnał `zablokowany`) nie przydzielasz mu kolejnych briefów tej funkcji —
bramka ma pierwszeństwo. Wybór nie służy zużyciu wszystkich
limitów ani minimalizacji kosztu pierwszego przebiegu. Przy braku danych
lokalnych utrzymujesz wymagany poziom jakości i ryzyka oraz oznaczasz
pewność jako niską. Nie wymyślasz punktacji, sztywnego progu kosztu ani
rankingu z małej próbki. Publiczny ranking jest pomocniczą wskazówką,
nie rozstrzyga sam i nie może kompensować niespełnionej bramki.

Model i native effort zapisujesz jawnie także dla recenzenta, razem
z uzasadnieniem, pewnością, dopuszczonymi alternatywami i statusem
dostępności. `high`, `xhigh` czy `max` u różnych dostawców nie są
równoważne. W tabeli poniżej opcje effortu to znane konfiguracje danej linii,
nie automatyczna mapa „lekki/ciężki”; przed użyciem potwierdź obsługę
wybranej pary. Brak obsługi eliminuje ją w kroku 1.

**Walidacja wykonawców w fali pozostaje obowiązkowa.** Briefy idą naraz
(subagenci Claude'a w tle + wrapper w tle), każdy osobnym wywołaniem
wrappera (nie `Start-Job`), z zakazem gita zmieniającego stan i `npm install`.
Wykonawca sprawdza tylko własne pliki (`npx --no-install eslint <pliki>`,
`npx --no-install prettier --check <pliki>`, `ng test --include <spec>`)
i nigdy nie uruchamia `npm run lint:fix`, `npm run format`, `npm run build`
ani — przy > 1 wykonawcy BE w fali — `dotnet build` / `dotnet test`.
Jedyny wykonawca BE w fali uruchamia `dotnet build` i `dotnet test --filter
<klasy testów briefu>` (ze zmienną bazy testowej — patrz Fakty projektu,
«Testy BE»). Pełnego zestawu nie
uruchamia, chyba że wymaga tego oracle briefu, np. powtórzenia testu
niestabilnego. Pełny zestaw należy do odbioru architekta (od 2026-11-16,
reguła 14).
Brief każdej linii mówi to wprost (dla Sonneta/Opusa nadpisuje „Finishing
Every Implementation”). Architekt uruchamia pełne sprawdzenia po fali;
raport wykonawcy nie zastępuje dowodów.

**Dane zewnętrzne tylko pomocniczo.** Jeśli potrzebne, liczby indeksów
i ceny odczytujesz z API Artificial Analysis:
`GET https://artificialanalysis.ai/api/v2/language/models/free?page=N`, nagłówek
`x-api-key: <klucz z ~/.claude/CLAUDE.md>`. Potwierdź, jaki model i native
effort opisuje rekord — brak przyrostka nie dowodzi równoważności effortów.
Koszt zadania indeksu
(`artificial_analysis_intelligence_index_cost.cost_per_task.total_cost`)
nie jest kosztem lokalnego briefu.

Brief krótki = tani (reguła 15, od 2026-09-28 — 54–81 % kosztu każdej linii
Claude'a to ponowne czytanie kontekstu przy każdym wywołaniu narzędzia):
jeden brief = jedna warstwa, cel ≤ ~150 wywołań i ≤ ~300 tys. kontekstu
(koszt rośnie mniej więcej z kwadratem długości przebiegu); brief każe
uruchamiać sprawdzenia z cichym wyjściem, a raport wykonawcy jest zwięzły,
bez wklejonego diffu. Brief `wykonawca-opus` celuje niżej (od 2026-11-16):
jeden niezmiennik, ≤ ~100 wywołań, ≤ ~200 tys. kontekstu, ze ścieżkami,
sygnaturami i faktami od `zwiadowca`, żeby skończył przed progiem miękkim.
Kontynuacja po progu to błąd podziału: zapisujesz ją w rejestrze, a następny
plan dzielisz drobniej.

### Matryca możliwości i twardych ograniczeń

| Linia / model / znane natywne efforty | Możliwości i dostęp | Twarde ograniczenia w pilotażu |
| --- | --- | --- |
| sesja główna — Claude Opus `xhigh` | plan, decyzje, briefy, WCAG/tokeny, walidacja dowodów, triaż, domknięcie ADO | architekt; nie pisze kodu ani testów poza wyjątkami reguły 11 (zmiana jednolinijkowa, drobna korekta potwierdzonego znaleziska w plikach bez niezmiennika — Faza 2, krok 4b) |
| `wykonawca-opus` — Opus `xhigh` | pliki niosące niezmiennik high-stakes; briefy za trudne dla Sonneta | nie wolumen, ekran, szablon, styl ani i18n bez niezmiennika; obowiązuje hook; rodzina Claude — nie recenzuje Claude'a |
| `wykonawca` — Sonnet 5.5 `high` | Figma MCP, kontekst sesji, repo FE/BE, implementacja; inne narzędzia po potwierdzeniu | jedna warstwa; wymagany faktyczny dostęp; nie przejmuje niezmienników wymagających Opusa; brief bez Figmy na równi z innymi liniami (krok 2); rodzina Claude — nie recenzuje Claude'a |
| `wykonawca-sonnet-xhigh` — Sonnet 5.5 `xhigh` (próba C2 od 2026-11-01) | pliki niosące niezmiennik high-stakes wyłącznie jako ramię próby, naprzemiennie z `wykonawca-opus` | poza próbą nie dostaje briefów; ta sama para recenzenta co Opus, bramka Sol `max` bez zmian; rodzina Claude — nie recenzuje Claude'a |
| `koordynator-fali` — Sonnet 5.5 `high` (pilotaż D od 2026-11-01) | wykonanie pakietu fali napisanego przez architekta: uruchomienie briefów, walidacja diffu i cichych sprawdzeń, recenzje, obalanie P0/P1, korekty, raport | bez kodu, bez zmiany decyzji, bez fal z plikami niezmiennika; odbiór fali (pełne lint/test/build) zostaje u architekta; rodzina Claude |
| Muse (`-Engine spark`) — para per archetyp briefu od 2026-10-25 (reguła 8 globalnego `CLAUDE.md`; dwa szczeble kosztu: Spark contributor ~0,045 % tygodnia na przebieg `max`, Wonder ~3,2 % (≈ 70 Sparków) — tryb contributor go nie obejmuje): `muse-wonder-full-1.0-contributor` `max` tylko wyjątek CZERWONEGO i recenzja fali plików niezmiennika, w limicie Wondera egzekwowanym przez wrapper (10 przebiegów w tygodniu, 3 w dniu; obejście tylko `-WonderPowod` dla krytycznego briefu, z meldunkiem dla użytkownika); `muse-wonder-1.0-contributor` bez archetypu (liczy się do limitu jak Full); `muse-spark-1.3-contributor` `max` — pozostała implementacja, złożony brief bez niezmiennika, testy, dokumentacja, audyt SCSS, QA Sphere (także w funkcji high-stakes), korekty, recenzja niskiej i średniej stawki; Spark `high` — przeglądarka `pwcli`, PRE; para wyższa tylko z powodem w briefie; limit tygodniowy (reset pon. 00:00 UTC) — odczyt `muse usage --json` w `[pule]` (`minimal|low|medium|high|xhigh|max`; `none` i `ultra` wrapper odrzuca — `ultra` ma zamkniętą bramkę i biegnie jako `xhigh`); Wonder i Spark to jedna rodzina | natywnie na Windows (`-MuseHost windows`, zawsze `--no-foreign-personal-context`; WSL — tryb awaryjny); `-Access write`: Node/dotnet, pętla własnych testów, przeglądarka przez `pwcli`; `-Access read`: audyt i recenzja | bez MCP na stałe (właściciel, 2026-11-26): brief wymagający MCP (ADO, Figma, Playwright MCP, QA Sphere, Mikrus) kwalifikujesz do innej linii; high-stakes tylko w zachowanym wyjątku blokady hooka; bez gita i `npm install`; bez limitu slotów, ale rozłączne cele |
| Gemini — `agy`, effort zakodowany w sufiksie identyfikatora; konto A na Windows (zapis i odczyt) i konto B w WSL (tylko odczyt, bez MCP, wyłącznie Hydrogen, od 2026-12-02; konto C utracone): `gemini-4-neon-low/medium/high/xhigh`, `gemini-4-hydrogen-low`, `gemini-4-hydrogen-medium/high` (tylko odczyt na B), `claude-sonnet-5-5-high` tylko w próbie CA; Flash, Orchestrator i Hydrogen `xhigh` poza routingiem | zapis i pętla lint/test na Windows, MCP ADO, Playwright, Angular, QA Sphere, Mikrus, Figma, odczyt `D:\projects\DTCode` i WWW; drabina kosztu (właściciel, 2026-12-02): Hydrogen `low` — mechanika z gotową treścią i proste fakty z repo; Hydrogen `medium`/`high` na B — odczyt bez MCP zamiast Neona `low`/`medium` (najpierw B, żeby balansować pule); Neon `low` — fakty, audyt dokumentów, testy według wzorca; Neon `medium` — wykonawca bez Figmy i niezmiennika, research, recenzja niskiej stawki i QA Sphere; Neon `high` — ekran z Figmy i makieta, złożony brief, recenzja średniej stawki; Neon `xhigh` — próba G4 (pliki niezmiennika) i audyt a11y | nigdy pisanie plików niezmiennika; ścieżki absolutne, jawny odczyt `AGENTS.md`, zakaz powłoki w briefie recenzji zgodnie z `external-workers`; Gemini to jedna rodzina (Claude przez `agy` — rodzina Claude); odczyt Hydrogenem bierze z puli B, a Neon, Carbon, zapis, Figma i MCP z puli A — stan per konto w linii `[pule]`, wrapper odmawia startu na koncie z zapisaną blokadą 429 |
| Codex — `gpt-6.2-sol` (`low|medium|high|xhigh|max|ultra`; Terra poza routingiem od 2026-11-25 — reguła 7), `gpt-6-luna` (`low|medium|high|xhigh|max`) | implementacja, testy, research, audyt/recenzja; Figma (ekran z Figmy, makieta przez `use_figma`) i Playwright po potwierdzeniu dostępu w konkretnej sesji; `-Mode review` do odczytu | pełnoprawny kandydat, porcje ≤ 5 plików (implementacja/testy; recenzji nie dzielisz — bramka końcowa czyta cały diff w jednym przebiegu); nie zastępuje Opusa na high-stakes; nie recenzuje własnej rodziny; research bez poleceń powłoki; najmniejsza pula (Plus), zapas z `[pule]` — w funkcji high-stakes tylko krótkie briefy bez niezmiennika (≤ 5 plików, effort ≤ `high`) przy zapasie tygodnia na bramkę, po limicie przed bramką brak kolejnych briefów tej funkcji |
| `tester` — Haiku 5.5 `xhigh` (od 2026-10-13, po próbie z reguły 14 globalnego `CLAUDE.md`; wcześniej Sonnet 5.5 `medium`) | speci Vitest / AXE / xunit; czerwony test Buga; testy według wzorca dzieli ze Sparkiem `max` i Neonem `low`/`medium` (reguła 3) | test przed łatką i bez edycji przez autora łatki; odrębne briefy testu i łatki; obowiązuje hook |
| `mechanik` — Haiku 5.5 `low` | pojedyncze klucze i18n, rename, przeniesienie pliku | mechaniczne drobiazgi, nie implementacja wysokiej stawki |
| `zwiadowca` — Haiku 5.5 `low` | fakty z repo przed decyzją; dzieli z Hydrogenem `low` i Neonem `low` (reguła 3) | tylko odczyt |
| `audytor-a11y` — Opus `high` | delegowany audyt kontrastu/fokusu/tokenów; dzieli z Gemini 4 Neon `xhigh` (reguła 3) | audyt, nie przejęcie implementacji |
| QA Sphere — autor Muse: Spark 1.3 `max`, także w funkcji high-stakes (od 2026-10-25); Gemini `-Access write`, gdy Muse zajęty albo z limitem | plik podglądu wg `qasphere-test-generator` | recenzja: plik Muse → Gemini 4 Neon `-Access read` (przy blokadzie Gemini Sol `high`), plik Gemini → Muse `-Access read`; publikacja/poprawki/weryfikacja przez architekta skryptem `qas.py`; sesja nie pisze przypadków i nie woła `create_test_case` / `update_test_case` |
| bramka końcowa — `gpt-6.2-sol` `max` (od 2026-10-05, zamiast Astry) | cały feature high-stakes po recenzjach fal; przy dużym diffie osobno FE i BE — równolegle przy zapasie okna 5 h Codexa w `[pule]`, inaczej sekwencyjnie | bramka z Fazy 4b; niezależna wobec plików niosących niezmiennik (pisze je Opus); nie zastępuje recenzji fal, także dla plików bez niezmiennika pisanych przez Codex |

**Preferencje jakościowe — nie hard gates.** Dotychczasowe wyniki recenzji
Spark/Gemini, researchu Sola i audytu SCSS Sparka (zmierzone na Sparku 1.3,
nie na Wonderze) są wskazówkami do kroku 2.
Historyczna próba researchu Gemini z 2026-09-24 (raport bez adresów
źródeł) jest negatywnym sygnałem do ponownej oceny per brief — to nie hard
gate i nie oznacza stałego przydziału rutynowego researchu do Sola `medium`.
Nie ustanawiają wyłączności, kolejności silników ani automatycznych
przydziałów. Odpowiednie modele wybierasz per brief z dopuszczonego zbioru;
ograniczenia nazwanych agentów i skilli pomocniczych nadal obowiązują.
Nie zakładaj dostępu do narzędzi na podstawie samej nazwy modelu.

Przykład decyzji, nie szablon routingu: dla fali z ekranem, BE i i18n
najpierw wykluczasz kandydatów bez Figmy z briefu ekranu oraz bez wymaganego
test oracle z briefu BE. Plik niezmiennika high-stakes pozostaje na Opusie.
Dla pozostałych briefów porównujesz dopuszczone konfiguracje na podstawie
lokalnych wyników i sygnałów dostępności — Codex może wygrać już w planie.
Recenzent każdego zbioru zmian jest z innej rodziny niż autor. Wszystkie
briefy mają rozłączne pliki, a architekt odbiera diff, lint, format, testy,
build i wymagane dowody po każdej fali, z rezerwą na 2–3 korekty.
Zachowujesz najwyżej ~4 briefy z pętlą testów naraz i do ~10 briefów na falę.
Ocena routingu odbywa się wg rejestru, nie zamiast recenzji kodu fali.

Pułapki, które w tym skillu kosztowały najwięcej:

- **Gołe `Agent` z samym `model` dziedziczy effort sesji (`xhigh`).** Subagenta
  Claude'a wywołujesz wyłącznie jako nazwanego agenta z listy wyżej — tylko
  definicja agenta niesie `effort`.
- **Status dostępności jest jawny.** `znany` oznacza wiarygodny bieżący
  odczyt, `ostrzegawczy` — komunikat ostrzegawczy (np. ŻÓŁTY hooka),
  `zablokowany` — blokadę (np. CZERWONY hooka albo rzeczywisty limit
  wrappera), a `nieznany` — brak wiarygodnego odczytu zapasu.
  Zapisujesz źródło i czas odczytu; historia przydziałów nie daje procentu
  pozostałego limitu. Hook `~/.claude/bin/limity-hook.mjs` czyta endpoint
  co ≤ 90 s i dopisuje `[limity Claude]` oraz `[pule]` (Codex
  z `codex app-server`, Muse z `muse usage --json`; świeży odczyt = `znany`,
  `allowance: null` Muse = `nieznany`); nie prosisz o `/usage`.
  ŻÓŁTY ostrzega, nie blokuje mocnego wykonawcy na zapas. CZERWONY blokuje
  subagentów Claude'a poza `zwiadowca` i `mechanik`. Zachowany wyjątek
  `[konieczny: powód]` dla krytycznego briefu wymaga zgłoszenia użytkownikowi;
  nie rozszerzasz go z powodów kosztowych.
- **Limit albo rzeczywiste niepowodzenie = ponowna kwalifikacja.** Odbierz
  stan artefaktów, zaktualizuj sygnał (limit → `zablokowany`), ponownie
  wylicz dopuszczone pary dla wykonania lub recenzji wg kroków 1–2 i zapisz
  model/native effort, uzasadnienie, pewność i alternatywy nowej decyzji.
  Zachowany wyjątek przy CZERWONYM: brief `wykonawca-opus` może trafić
  do Muse Wonder Full `max` w limicie Wondera (nigdy do Gemini, Sonneta ani
  Codexa) albo czeka;
  ten wyjątek nie otwiera high-stakes na Codexa. Figma nadal wymaga
  rzeczywistego dostępu, testy właściwego oracle, recenzja innej rodziny.
  Bramka Sol `max` zachowuje własny model i effort; jej limit nie
  dopuszcza słabszej bramki. Gemini po trzykrotnym 503 traktujesz jako
  rzeczywiste niepowodzenie linii i ponownie kwalifikujesz kandydatów.
  Przy ponownej kwalifikacji recenzenta stosujesz wyjątek Claude → Claude z reguły 13 globalnego `CLAUDE.md`.
  Jeśli nie ma bezpiecznej dostępnej linii, **zatrzymaj zadanie i zgłoś
  blokadę** wraz z brakującym warunkiem; nie wymuszaj niedopuszczonego
  fallbacku. Zmianę linii meldujesz jednym zdaniem. Po resecie dostępności
  ponownie oceniasz kandydatów, nie wracasz automatycznie do stałej mapy.
  Sama cena tokenu albo odczyt `AGENTS.md` nie uzasadnia wyboru.
- **Brief dla Muse nie może wymagać transkrypcji makiet.** Muse
  nie ma Figma MCP; dostaje wyłącznie briefy opisane w całości tekstem.
  Ekran z makiety albo makieta w Figmie wymaga linii z faktycznym dostępem
  do Figmy (`wykonawca`, kwalifikujący się Codex albo Gemini 4 Neon,
  każdy z dostępem potwierdzonym w sesji). Wykonawca sam pobiera `get_design_context`
  i weryfikuje własne pliki zgodnie z regułami fali; pełny build robi
  architekt. Ekran funkcji high-stakes bez niezmiennika to osobny brief.
- **Start każdego subagenta Claude'a to ~58 k tokenów promptu.** Drobiazgi
  (kilka kluczy i18n, dwa rename'y) idą w jednym briefie do jednego
  `mechanik`a, nie w pięciu wywołaniach.
- **Effort nie jest dźwignią kosztu recenzji, model i wybór diffu są.**
  Ok. 80 % kosztu recenzji to czytanie kodu (wejście), reasoning ~9 % —
  stąd bramka na `gpt-6.2-sol` `max` raz na feature, na końcu, nie na etap
  (pomiary Astry: `Claude_Skills/docs/routing-historia.md`).
- **Recenzent z tej samej rodziny co autor to nie recenzja.** Muse (Wonder
  i Spark) nie recenzuje kodu Muse, Gemini — kodu Gemini, Sol — kodu Codexa, a Fable
  nie recenzuje wcale (rodzina Sonneta i Opusa). Nie dublujesz recenzentów
  równolegle. Wybór recenzenta per brief
  zawsze przechodzi kwalifikację. Brief wymaga sprawdzenia scenariusza
  P0/P1 przed zgłoszeniem, a Ty każde P0/P1 potwierdzasz albo obalasz
  jednym poleceniem przed poprawką.
