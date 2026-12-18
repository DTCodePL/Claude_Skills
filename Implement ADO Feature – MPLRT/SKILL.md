---
name: implement-ado-feature-mplrt
description: >
  Planowanie i pełna implementacja feature'a / PBI / taska MPLRT na
  podstawie linku lub numeru Azure DevOps — od Plan Mode (z makietami Figmy
  tylko gdy brief ma link, inaczej ekran opisuje dokumentacja interfejsy/),
  przez rozłączne fale wykonania w potoku, audyt i niezależną recenzję
  (per fala i rodzina autora), aż po bramę potwierdzenia i domknięcie w ADO.
  Claude Opus xhigh pozostaje architektem, dyspozytorem i walidatorem
  w pilotażu; sesja główna nie pisze kodu ani testów. Dla każdego briefu
  najpierw kwalifikuje pary model–native effort według twardych ograniczeń,
  potem wybiera wykonawcę i recenzenta na podstawie lokalnych wyników,
  przewidywanych korekt, czasu do akceptacji i wiarygodnego sygnału
  dostępności. Codex jest pełnoprawnym kandydatem bez czekania na limit
  innej linii. Lista high-stakes MPLRT jest pusta (decyzja właściciela);
  mechanizmy wysokiej stawki — wykonawca-opus dla niezmiennika, recenzja
  per brief niezmiennika, końcowa bramka Sol `max` — stosuje dopiero, gdy
  właściciel listę przywróci. Zachowuje dostęp do Figmy, reguły skilli
  pomocniczych i niezależność rodziny recenzenta. Dokumentację produktową
  (źródło prawdy) aktualizuje na bieżąco w trakcie fal i przed bramą
  sprawdza jej zgodność z tym, co faktycznie zaimplementowano. Plan kończy
  się listą kroków 1…N, a każda wiadomość w trakcie wykonania mówi,
  na którym kroku z ilu jest.
  Na starcie, po zatwierdzeniu planu, PBI/Bug i taski do wykonania idą
  na In Progress. Na końcu, po pushu i przed przekazaniem testerowi,
  uzgadnia przypadki testowe w QA Sphere skillem `qasphere-test-generator`:
  przegląda istniejące w obszarze zmiany (zostaje / aktualizacja / `[Removed]`)
  i dodaje brakujące.
  Obejmuje też Bugi — test-first:
  czerwony test, łatka, ten sam test zielony. UŻYWAJ ZAWSZE, gdy user
  poda link lub numer Epic/Feature/PBI/Task/Bug z Azure DevOps projektu
  MPLRT i poprosi o zaplanowanie, zaimplementowanie i/lub naprawienie go
  — nawet jeśli nie padnie słowo "skill".
version: '1.0'
language: pl
project: MPLRT
organization: DTCode
remote:
  github_raw: 'https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/Implement%20ADO%20Feature%20%E2%80%93%20MPLRT/SKILL.md'
  github_page: 'https://github.com/DTCodePL/Claude_Skills/blob/main/Implement%20ADO%20Feature%20%E2%80%93%20MPLRT/SKILL.md'
---

# Implementacja feature'a MPLRT na podstawie ADO

Ten plik jest **źródłem prawdy** procedury — repozytoria projektu
(`MPLRT_FE`, `MPLRT_BE`) trzymają wyłącznie cienki loader
`implement-ado-feature-mplrt`, który pobiera tę treść z GitHuba (tak samo
jak `azure-devops-mplrt` / `fix-devops-bug-mplrt` /
`qasphere-test-generator`). Zmiany w procedurze rób tutaj, nigdy w loaderze.
Loader (wzorzec: `implement-ado-feature-loader MPLRT.md`) jest celowo
**neutralny silnikowo** — nie wymienia silników, modeli ani effortów, bo
streszczenie routingu w loaderze rozjeżdża się ze źródłem przy każdej
zmianie. Zmiana routingu = ten plik + globalny `~/.claude/CLAUDE.md`;
loadera nie ruszasz.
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
   i `browser-check` (zrzuty na trzech ekranach odniesienia w motywie
   jasnym i ciemnym, przejścia scenariusza), ogląda zrzuty,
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
stawki — gdy lista high-stakes istnieje — albo za trudny dla Sonneta)
idzie do nazwanego subagenta
`wykonawca-opus` (opus `xhigh`, od 2026-09-25). Jedyny wyjątek to reguła 11
z globalnego `CLAUDE.md`: jednolinijkowa zmiana, przy której brief kosztuje
więcej niż robota. `xhigh` sesji (od 2026-09-28 — `max` to przerost formy nad
treścią) jest po to, żeby decyzje i walidacja były najlepsze w całym łańcuchu
— nie po to, żeby tym effortem pisać komponenty.

**Pliki pracy (od 5.29, 2026-10-19).** Domyślnym miejscem na pliki pośrednie
jest scratchpad sesji. Do `D:\projects\DTCode\_robocze\<numer>-<rodzaj>\`
(np. `1234-qasphere`, `1234-recenzja`, `1234-weryfikacja`) idzie tylko to,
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

Dokumentacja produktowa (`d:\projects\DTCode\Dokumentacja\MPLRT`) jest
**źródłem prawdy (SoT)** zachowania, napisów, reguł biznesowych i decyzji
MPLRT. Kod, testy, przypadki QA Sphere i makiety idą za nią — nigdy
odwrotnie. **Nie wolno o niej zapomnieć ani jej pominąć w żadnym zadaniu**,
także w refaktorze i w Bugu.

Implementacja regularnie odchodzi od planu: wykonawca obala premisę, recenzja
wymusza inną poprawkę, właściciel koryguje coś na bramie, ograniczenie
techniczne zmienia zachowanie. Dlatego (decyzja właściciela 2026-10-12)
dokumentację prowadzisz **na bieżąco przez cały cykl**, a **przed bramą
sprawdzasz jej zgodność z tym, co faktycznie zaimplementowano** — nie
z tym, co zakładał plan. Zmiany w repo `D:\projects\DTCode\Dokumentacja`
robi linia wybrana per brief wg Fazy 2. Brief każe przeczytać
`D:\projects\DTCode\Dokumentacja\MPLRT\AGENTS.md` i stosować
`D:\projects\DTCode\Dokumentacja\MPLRT\INSTRUKCJA-DLA-AI.md`
(modyfikacja wymagania §10, kontrola wpływu §12, sprzeczności →
`kwestie-otwarte/` §13, raport końcowy §17).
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
     `max` (gdy lista high-stakes istnieje i feature jest wysokiej
     stawki; FE i BE jako osobne kroki);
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
  dokumentacji przypięte do decyzji, od których zależą, i brief przeglądu
  zgodności z Fazy 4c.
- **Instrukcja redaktora** — punkt obowiązkowy planu: decyzja „bez
  wydania” z powodem albo „wydanie X, Y lub Z” z listą rozdziałów.
  Wydanie jest potrzebne, gdy zmiana dotyka czegoś, co redaktor widzi
  albo robi w panelu, lub miejsca na stronie publicznej opisanego
  w instrukcji (`DEC-INSTRUKCJA-REDAKTORA`). Poziom: `Y`, gdy dochodzi
  działanie albo zmienia się sposób jego wykonania; `X`, gdy stare
  wydanie wprowadza w błąd w wielu rozdziałach; `Z` w pozostałych
  przypadkach (tekst, zrzuty, te same kroki). Gdy `wersja.json`
  instrukcji ma puste `data`, instrukcja nie była jeszcze wydana:
  zadanie jej nie wydaje (pierwsze wydanie 1.0.0 robi PBI linku
  „Instrukcja” z `npm run wydaj -- --pierwsze
  --fe D:\projects\DTCode\MPLRT_FE`), tylko zapisuje w planie, które
  rozdziały zmieni pierwsze wydanie, i zmienia ich źródła. Wynik
  `npm run wplyw` dopisujesz do tego punktu w Fazie 4c, bo dopiero tam
  istnieje diff zadania — na czystym drzewie narzędzie nie ma czego czytać.
- **Makiety z Figmy (warunkowo — plik MPLRT, fileKey `4wlzvrRUg5fr89LjGDS5Bd`,
  jest na start pusty; biblioteka `Primeng Design system (MPLRT)` to kopia
  Zebrani w trakcie dostosowania, a jej kolory i fonty Zebrani nie są
  wzorcem MPLRT — `PROD-PROJEKT-GRAFICZNY`).** Gdy opis PBI
  ma link do makiety: pobierz makiety pod tymi linkami i w planie odwołuj
  się do nich linkami/node-id, nigdy własnym opisem "na oko" — UI ma być
  1:1 zgodne z Figmą. Do rzeczy, których Figma nie pokazuje
  (mikrointerakcje, hover, animacje wejścia/wyjścia), zrób research aktualnych
  trendów UI/UX i dobierz rozwiązanie świadomie, nie przez zgadywanie. Gdy
  brief nie ma linku do makiety, ekran opisuje wyłącznie dokumentacja
  `interfejsy/` i do niej odwołujesz się w planie.
  Każdy wybór wyglądu zaczynasz od co najmniej trzech wariantów w HTML
  i pokazujesz je w czacie jako obrazy PNG. Brief Figmy zlecasz po wyborze
  właściciela. Przypadki brzegowe rozwiązujesz w ramach wybranego wariantu,
  bez nowej rundy wariantów.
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
  migrację danych, plik niezmiennika (gdy lista high-stakes istnieje —
  w MPLRT jest pusta, patrz Faza 4b) albo dołączenie innego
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
  stawka i skutki błędu (w tym lista high-stakes z Fazy 4b — w MPLRT pusta
  do decyzji właściciela — oraz pliki niosące niezmiennik); niepewność/nowość;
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
  stawki (lista w Fazie 4b — w MPLRT pusta do decyzji właściciela),
  i jeśli tak, przewiduje recenzję `gpt-6.2-sol`
  `max` całego diffu po recenzjach etapów. Przy dużym diffie FE i BE mają
  osobne przebiegi: równoległe, gdy `[pule]` pokazuje zapas okna 5 h Codexa
  na oba, inaczej sekwencyjne (reguła 6).
- **Scenariusz weryfikacji w przeglądarce** (`browser-check`, od 5.16):
  plik JSON w scratchpadzie sesji — specyfikacja odbioru, którą piszesz
  w planie jak kryteria akceptacji, nie test w repo produktu (w MPLRT nie
  robimy testów E2E); nie zastępuje czerwonego testu Buga z Fazy 3, poza jej
  wyjątkiem przeglądarkowym. `matrix`: trasy
  zmienione przez feature × telefon 360×560, tablet 768×1024 i HD
  1280×720 × Light/Dark, z `waitFor`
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
- **Sprawdzenia w scenariuszu (od 2026-12-14).** Zrzut oceniany okiem nie
  wystarcza. W dniach 10–14 grudnia 2026 tester zgłosił 48 Bugów, z czego
  około 30 dotyczyło wymiarów niezgodnych z makietą, fokusu i klawiatury albo
  stanów błędu na małym ekranie. Scenariusz zawiera więc asercje
  `browser-check` (`README.md`, sekcja „Sprawdzenia w trybie matrix”):
  - **Wymiary z Figmy** (`expect.measure`). Dla każdego nowego albo
    zmienionego stanu ekranu z makietą plan podaje tabelę wymiarów odczytanych
    z Figmy (`get_design_context`, `get_metadata`), osobno dla każdego
    viewportu: wysokości pól i przycisków, rozmiary ikon, odstępy między
    kluczowymi elementami, marginesy treści od krawędzi, rozmiar okien
    dialogowych i krój nagłówków (`style`). Wartości wspólne bierzesz
    z dokumentacji, nie z pojedynczej makiety: przyciski i ikony
    z `produkt/projekt-graficzny.md`, szerokość kolumny treści
    z `wymagania-przekrojowe/czytelnosc-i-nawigacja.md`. Tolerancja
    domyślna to 1 px, a większą uzasadniasz. Ta sama tabela trafia do briefu
    wykonawcy ekranu.
  - **Stany z kryteriów akceptacji**, każdy jako osobna pozycja `matrix`:
    błąd, ponowny błąd po „Spróbuj ponownie”, ponowienie zakończone
    sukcesem, przekroczenie czasu, pusta lista, otwarte okno dialogowe, długa
    treść. Stan wywołujesz atrapą `network` (przekroczenie czasu przez
    `"hang"`, nie `"abort"`) i krokami. Atrapa nie przechwytuje żądań SSR,
    więc taki stan osiągasz nawigacją kliencką. Na 360×560 główna akcja
    i komunikat stanu są w `expect.visible`, a tam, gdzie dokumentacja mówi,
    dokąd trafia fokus, dochodzi `expect.focus`.
  - **Klawiatura** (`keyboard`) na każdej trasie ze zmienionymi elementami
    interaktywnymi. Stan z otwartym oknem dialogowym sprawdzasz
    z `reverse: true`.
  - **Cele dotyku**: `targetSize` na poziomie scenariusza,
    `{ "min": 44, "viewports": ["mobile", "tablet"] }`, zgodnie
    z `wymagania-przekrojowe/czytelnosc-i-nawigacja.md` (44 px do 991 px;
    decyzja `decyzje/2026-11-29-pola-klikalne.md`). Odnośniki w tekście
    narzędzie pomija samo. Każde inne wyłączenie przez `exclude` uzasadniasz
    w planie wyjątkiem z dokumentacji. Elementy, które mają 44 px także na
    komputerze (nagłówek, menu, pasek mediów), sprawdzasz przez
    `expect.measure`.
  - **Ograniczenie ruchu** (`motion: "reduce"`) dla ekranu z animacją,
    szkieletem ładowania, filmem albo płynnym przewijaniem.
  - Viewporty scenariusza nazywasz `mobile` (360×560), `tablet` (768×1024)
    i `desktop` (1280×720).
- **Gdy work item to Bug**, plan ma dodatkowo wskazać **test, który udowodni
  błąd**: jego rodzaj (spec Vitest / test xunit — nigdy test E2E w kodzie
  repo), plik i nazwę, dokładne kroki odtworzenia zamienione na asercje oraz
  oczekiwany wynik po naprawie. Błąd widoczny wyłącznie w prawdziwej
  przeglądarce dowodzisz odtworzeniem Playwrightem (artefakt sesji, nie test
  w kodzie) — wyjątek przeglądarkowy z Fazy 3; plan wskazuje wtedy jego
  wariant (interaktywny / czysto wizualny). Błąd wymiaru, fokusu,
  zasłonięcia, celu dotyku albo animacji dowodzisz najpierw scenariuszem
  `browser-check` ze sprawdzeniem, które przed łatką nie przechodzi, a po niej
  przechodzi. Bez tego punktu plan buga jest niekompletny —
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
   zajmę", nie „to właśnie się dzieje w tej minucie". `Manual tests`
   (dla Buga `Retest`) zostaje nietknięty — to praca testera. Otwarty task
   `E2e tests` ze starszego PBI zamykasz jako `Rejected`: w MPLRT nie
   robimy testów E2E (decyzja użytkownika z 2026-12-16).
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

Główny wątek nigdy nie jest wykonawcą tego, co da się zlecić:

1. **Projektujesz** — podejmujesz z góry każdą decyzję (nazwy, pliki, tokeny,
   kształt API, przypadki brzegowe), żeby wykonawca nie musiał zgadywać.
   Fakty z repo z więcej niż ~3 plików zbiera `zwiadowca` (Haiku — odczyt
   kontekstu ~20× tańszy niż w sesji architekta); sam czytasz tylko diff
   i pliki potrzebne do decyzji.
2. **Dzielisz na fale i dysponujesz** — briefy fali o rozłącznych zbiorach
   plików wysyłasz naraz w jednej wiadomości, każde na linię zakwalifikowaną
   i wybraną dla briefu; fala zależna od plików poprzedniej startuje dopiero
   po jej walidacji i niezależnej recenzji. Każdy brief dostaje pełną
   specyfikację plus właściwe sekcje `AGENTS.md`, klauzulę "jeśli premisa w tej
   specyfikacji jest błędna, ZATRZYMAJ SIĘ i zgłoś zamiast wykonywać
   dosłownie" oraz wymaganą sekcję raportu "Co uważasz za błędne w tej
   specyfikacji?". Każdy brief piszący kod albo test cytuje sekcję „Kod
   dla człowieka, nie dla agentów” z globalnego `CLAUDE.md`. Brief
   implementacji i brief korekty podaje też ścieżki
   dokumentów z mapy, które jego zakres realizuje, i ma drugą wymaganą
   sekcję raportu: **„Odchylenia od dokumentacji”** — zachowania, napisy
   i reguły wdrożone inaczej, niż mówi brief albo dokument, oraz te, których
   żaden dokument nie opisuje, z `plik:linia` — albo jawnie „brak”.
3. **Walidujesz raz na falę** — nigdy na słowo wykonawcy. Dowodem zamykającym
   zadanie jest diff, lint, testy, build, zrzut ekranu — nie deklaracja
   sukcesu. Odbiór robi jedno polecenie (od 2026-11-05):
   `python D:\projects\DTCode\Claude_Skills\narzedzia\fala-odbior\fala-odbior.py`.
   `ng test` i `fala-odbior.py --repo` uruchamiasz ze ścieżką z wielką
   literą dysku (`D:\…`). Przy `d:\…` Vitest kończy cały pakiet błędem
   „failed to find the runner”.
   Przed falą piszesz pakiet (`_robocze\<numer>-odbior\pakiet.json`: `stos`
   i `briefy` z `id`, `autor` oraz globami `pliki`) i zapisujesz bazę:
   `--repo <repo> --zapisz-baze <baza.json>`. Po briefie: `--repo <repo>
   --baza <baza.json> --pakiet <pakiet.json> --brief <id>` — tylko pliki
   tego briefu (FE: eslint, stylelint, prettier i zgodność kluczy i18n;
   BE: zakres i statystyka). Błąd i18n w briefie, który nie dotyka
   tłumaczeń, rozstrzygasz po zakończeniu briefów i18n. Po **każdej** fali
   i przed bramą: to samo bez `--brief`, z `--pelny` i `--katalog-logow
   <_robocze\<numer>-odbior>` — zakres całej fali (pliki bez właściciela,
   nakładki), a do tego FE: pełne lint, format, testy, build; BE: build
   i testy. **Pełny zestaw BE** uruchamiasz raz po fali BE i raz przed bramą
   Sol albo bramą potwierdzenia (od 2026-11-16, reguła 14). W procesie
   odbioru ustawiasz `MPLRT_TEST_SQLSERVER` na lokalny `localhost\SQLEXPRESS`
   z `Integrated Security=True` i `TrustServerCertificate=True`, bez
   `Initial Catalog`, według `D:\projects\DTCode\MPLRT_BE\README.md`.
   Bez tej zmiennej testy SQL są po cichu pomijane. W logu odbioru
   sprawdzasz, czy testy SQL rzeczywiście się wykonały.
   Uwaga o narzędziu: `fala-odbior.py` w komunikatach nadal sprawdza
   `ZEBRANI_TEST_SQLSERVER`. W MPLRT sprawdza poprawność samego `pl.json`;
   parzystość kluczy weryfikuje w repozytoriach, które mają też `en.json`.
   Korekty między nimi sprawdzasz bez `--pelny`: `fala-odbior --brief`,
   `dotnet build` i `dotnet test --filter` dotkniętych klas. Zależna fala
   czeka na recenzję tylko wtedy, gdy zależy od recenzowanych plików. Baza odcina
   cudze pliki, nie cudze zmiany: plik zmieniony już przed falą i ruszony
   w fali niesie obie — wymieniasz go w raporcie bramy, a do commita
   bierzesz tylko fragmenty briefu (łatka zawężona do nich, `git apply
   --cached`). Przy częściowym commicie tłumaczeń sprawdzasz klucze
   wymagane przez commitowane zmiany w indeksie poleceniem
   `git show :src/assets/i18n/pl.json`.
   Werdykt ma ≤ 40 linii; pełne logi (`00-werdykt-pelny.log`
   i logi poleceń) czytasz przy błędzie albo werdykcie niejasnym lub uciętym. Przy walidacji fali przenosisz do dziennika rozbieżności każdą
   przyjętą pozycję z obu sekcji raportu i każdą decyzję podjętą po planie,
   a briefy dokumentacji dla nowych wpisów wysyłasz z kolejną porcją pracy.
4. **Zlecasz recenzję od razu po odbiorze jej jednostki** (od 2026-11-16,
   reguła 13; Faza 4b) niezależnemu recenzentowi z innej rodziny niż autor.
   Jednostki recenzji:
   - **brief z plikami niezmiennika** — recenzja per brief (Wonder Full
     `max`);
   - **briefy bez niezmiennika** — jedna recenzja na falę i rodzinę autora,
     czyli cały diff fali tej rodziny w jednym przebiegu, po odbiorze
     ostatniego briefu tej rodziny w fali;
   - **feature bez niezmiennika mieszczący się w jednej fali** — jedna
     recenzja na cały feature, gdy recenzent jest z innej rodziny niż
     każdy autor. W pozostałych mieszanych falach dzielisz zmiany według
     autora i każdemu zbiorowi dajesz recenzenta innej rodziny.

   Recenzja biegnie równolegle z następną niezależną falą; czeka na nią
   tylko fala zależna od recenzowanych plików. Nie zastępujesz jej okresową
   oceną routingu.
4a. **Potok zamiast szeregu** (od 2026-11-16, reguła 14). Niezależny brief
   nie czeka na recenzję, korektę ani odbiór innego. Gdy w tle działa jedno
   zadanie, a graf zależności z planu ma niezależne, uruchamiasz je od razu.
4b. **Drobną korektę robisz sam** (od 2026-11-16, reguła 11). Dotyczy
   potwierdzonego znaleziska w plikach bez niezmiennika, z poprawką o znanej
   treści do ~10 zmienionych linii w ≤ 2 plikach. Robisz ją bez briefu
   korekty. Dowodem są ciche sprawdzenia tych plików: eslint i prettier,
   `ng test --include` albo `dotnet test --filter`. Ponownej recenzji nie
   zlecasz, chyba że poprawka zmienia logikę poza wskazanym miejscem.
   Poprawkę wpisujesz do dziennika rozbieżności, jeśli zmienia zachowanie.
   Pliki niezmiennika zawsze wracają do `wykonawca-opus`.
5. **Nie odpytujesz workerów** (od 2026-11-05). Wrapper uruchamiasz w tle
   (domyślnie `-Console summary`: linia startu, raport końcowy, zmiany
   w repo i ścieżka logu) i czekasz na powiadomienie. Logu ani
   `worker-status` nie czytasz w trakcie przebiegu; po nim — tylko przy
   błędzie i tylko potrzebny fragment.

**Tory poboczne równolegle** (decyzja użytkownika 2026-09-25, reguła 14
globalnego `CLAUDE.md`). Gdy decyzja jest ustalona — w kodzie albo w planie —
prace pochodne ruszają naraz, w jednej wiadomości, a nie jedna po drugiej
po kodzie:

- **makiety w Figmie** → po wyborze wariantu przez właściciela zlecasz
  brief linii z faktycznym dostępem do Figmy (Claude, Codex albo Gemini po
  potwierdzeniu dostępu; Muse nie). Przypadki brzegowe zostają w wybranym
  wariancie. Gdy QA stoi przez limit odczytu Figmy u testera, to blokada
  jego środowiska. Makiet nie eksportujesz ani tego nie proponujesz.
- **dokumentacja produktowa** (repo `D:\projects\DTCode\Dokumentacja`,
  `D:\projects\DTCode\Dokumentacja\MPLRT\AGENTS.md`,
  `D:\projects\DTCode\Dokumentacja\MPLRT\INSTRUKCJA-DLA-AI.md`,
  `status` w front matter) → linia
  kwalifikująca się do tego briefu; **obowiązkowo przy każdej zmianie
  zachowania, napisu, reguły albo decyzji** — to źródło prawdy, nigdy pomijane.
  Każdy wpis dziennika rozbieżności dostaje brief w tej samej fali,
  najpóźniej w następnej; brief obejmuje rozłączne pliki dokumentacji
  (równoległe briefy nie edytują jednego dokumentu);
- **ADO** (nowe taski, komentarze, opisy) → Ty sam; większa porcja to brief
  na wybraną linię z potwierdzonym MCP ADO i właściwymi uprawnieniami;
- **briefy kolejnej fali**, które od tej decyzji zależą.

Czekają wyłącznie na decyzję, którą odzwierciedlają — nie na koniec etapu
ani na siebie nawzajem. Warunek jak w fali: rozłączne cele (inne pliki, inne
strony i ramki Figmy, inne work itemy). Brama potwierdzenia (Faza 5) nadal
wstrzymuje domknięcie — commit, push i statusy końcowe idą dopiero po niej.
Dwa znane ograniczenia współbieżności: w jednej sesji przeglądarki karta jest
wspólna (równolegli workerzy dostają osobne sesje — nazwaną `-s=<nazwa>`
w Playwright CLI, osobny przebieg z `--isolated` w MCP — i sprawdzają
`location.href` przed każdym zrzutem), a równoległa przebudowa jednej sekcji
Figmy zostawia plik widocznie rozbebeszony — uprzedź o tym jednym zdaniem,
gdy użytkownik ogląda plik na żywo.

### Dobór modelu i natywnego effortu per brief

Jednostką doboru jest brief, nie numer ani typ work itemu. Globalna matryca
`~/.claude/CLAUDE.md` opisuje możliwości i ograniczenia; nie stanowi stałego
przydziału „rodzaj pracy → model”. Mechanikę wywołań (komendy, `-Access`,
szablony briefów) opisuje `external-workers` — ten skill nie decyduje „kiedy”.

**Krok 1 — kwalifikacja kandydatów.** Na podstawie klasyfikacji z Fazy 1
odrzuć pary model–native effort niespełniające choć jednego twardego warunku:

- high-stakes: **lista MPLRT jest pusta** (decyzja właściciela, 2026-11-24) —
  logowanie i sesja panelu, przyjmowanie plików i migracje danych to zwykłe
  briefy z recenzją innej rodziny; reguły bezpieczeństwa stosu nadal ich
  dotyczą. Zmiana, która wprowadza do serwisu płatności, konta użytkowników
  albo role, wraca do właściciela przed planowaniem. Mechanizmy wysokiej
  stawki z tego skilla (`wykonawca-opus` dla niezmiennika, recenzja per brief
  niezmiennika, bramka Sol `max`) stosujesz dopiero, gdy właściciel listę
  przywróci. Niezależnie od listy briefy za trudne dla Sonneta
  (współbieżność, niezmienniki bezpieczeństwa, logika przekrojowa z cichym
  błędem) pozostają na `wykonawca-opus` (Opus `xhigh`), nie ze względu
  na wolumen (jedynym innym autorem jest ramię próby C2
  `wykonawca-sonnet-xhigh`, reguła 14 globalnego `CLAUDE.md`); zachowany
  wyjątek blokady hooka opisano niżej. Ekrany, szablony, style i i18n
  bez niezmiennika oceniasz osobno. **Plaster dzielisz** (od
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
<klasy testów briefu>` (z `MPLRT_TEST_SQLSERVER`). Pełnego zestawu nie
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
  Gdy każda inna rodzina zdolna do stawki jest zablokowana rzeczywistym
  limitem (status ze źródłem i czasem), pracę Claude'a recenzuje zastępczo
  agent Claude'a innego modelu niż autor, tylko do odczytu, w świeżym
  kontekście i z tym samym briefem (reguła 13). W rejestrze oznaczasz
  recenzję jako zastępczą. Nie zastępuje ona bramki Sol `max` ani
  recenzenta dodatkowego.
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

## Faza 3 — Implementacja etapu (linie wykonują, sesja główna waliduje)

Implementację wykonują linie z Fazy 2 wg briefów — **sesja główna nie pisze
kodu** poza drobną korektą z Fazy 2 (krok 4b). Jej robota w tej fazie to walidacja dowodów raz na falę: diff,
`fala-odbior.py` (Faza 2, krok 3 — `npm run lint` / `npm test` /
`npm run build` albo `dotnet build` / `dotnet test` w jednym poleceniu),
zrzuty na trzech ekranach odniesienia (telefon 360×560, tablet 768×1024,
HD 1280×720) × Light i Dark. Playwright MCP w sesji
architekta nie używasz (od 2026-11-05). Dowód
w przeglądarce dajesz sam narzędziem **`browser-check`**
(`D:\projects\DTCode\Claude_Skills\browser-check`, `README.md` i `FLOWS.md`):
FE (`npx ng serve`, port `4201` z `MPLRT_FE\angular.json`) i BE
(`dotnet run --launch-profile http` w `MPLRT_BE\MPLRTBE`, adres
`http://localhost:5194` z profilu `http` w `Properties\launchSettings.json`)
uruchamiasz sam w tle — gdy nie wstają lokalnie, zatrzymujesz się i zgłaszasz
brak dowodu. Potem `node browser-check.mjs
<bezwzględna ścieżka scenariusza> --out <katalog w scratchpadzie>`
z kluczem `TYPESAFE_API_KEY` ze zmiennych użytkownika, gdy scenariusz ma
`flows` (`[Environment]::GetEnvironmentVariable('TYPESAFE_API_KEY','User')`,
nigdy nie wypisywany). Kontrakt logowania opisuje
`D:\projects\DTCode\Dokumentacja\MPLRT\architektura-techniczna\uwierzytelnianie.md`.
`GET /api/panel/session` wydaje `XSRF-TOKEN`, a `POST /api/panel/auth/login`
z nagłówkiem `X-XSRF-TOKEN` tworzy sesję w ciasteczku. Dane konta
(`BC_LOGIN`/`BC_PASSWORD`) wczytuje proces scenariusza; nie trafiają do
briefu ani logu. Korzystasz z istniejącego konta.
Exit 0 nie dowodzi czystości: oglądasz PNG i czytasz
`consoleErrors`, `pageErrors`, `failedRequests` w `report.json`; PASS
z `passedWithoutActions` to wada scenariusza (asercje spełnione na starcie).
Niezaliczone sprawdzenie (`checks` z `ok: false`) blokuje odbiór jak czerwony
test. Najpierw porównujesz wartość ze scenariusza z Figmą albo dokumentacją:
błąd scenariusza poprawiasz, a defekt aplikacji wraca do autora.
Wynik inny niż PASS triażujesz z raportu: defekt aplikacji → korekta do
autora; wada scenariusza (cel, asercja, lokator) → poprawka i powtórka;
`ERROR`, `TIMEOUT` lub `artifactError` → jedna powtórka. `browser-check`
z Jev zostaje pierwszym krokiem; worker przeglądarkowy — wybrana per brief
linia (Muse, Gemini lub Codex po potwierdzeniu narzędzia), nie subagent
Claude'a (reguła 15 — zrzuty stron szybko puchną w kontekście) — wchodzi
dopiero przy `NEED_FALLBACK`, `LOOP`, `MAX_STEPS`, FAIL, którego raport nie
wyjaśnia, wyniku powtarzającym się po powtórce albo dla interakcji spoza
scenariusza. **Od 2026-10-12 tam, gdzie działa, steruje przeglądarką przez
Playwright CLI** (`Claude_Skills/browser-check/pwcli`; dziś linia Muse):
łączy polecenia w jednym wywołaniu powłoki i celuje `find` / `--raw eval`
zamiast pełnych snapshotów — w pomiarze ~3,3× mniej tokenów i ~2× mniej tur
niż MCP przy tych samych 5 przejściach. Gemini i Codex zostają przy
Playwright MCP z `--isolated` (Gemini ubija demona sesji CLI po każdym
wywołaniu, piaskownica Codexa blokuje rejestr Playwrighta) — ta różnica
kosztu jest argumentem przy kwalifikacji linii, nie stałą trasą. Brief
wkleja sekcje „Narzędzie — Playwright CLI” i „Oszczędny sposób pracy”
z `browser-check/CLI-WORKER.md`, a `-Repo` wskazuje pusty katalog
w scratchpadzie. Podaje też przejście, stan wyjściowy, ustalenia raportu,
`forbidden` scenariusza, zakaz akcji nieodwracalnych i akcji z zapisem
z listy high-stakes Fazy 4b, własną sesję przeglądarki z logowaniem kontem
testowym na początku i `location.href` przed każdym zrzutem.
Po każdej fali całą weryfikację robisz Ty, z rezerwą na 2–3 drobne korekty,
i odbierasz niezależną recenzję z Fazy 4b.

**Raport przekazania zamiast raportu końcowego** (reguła 15, strażnik
kontekstu od 2026-09-28). Hook `~/.claude/bin/kontekst-hook.mjs` każe
subagentowi Claude'a przy 300 tys. kontekstu (Haiku 4.5: 120 tys.) domknąć
bieżącą jednostkę pracy i oddać raport przekazania, a przy 450 tys. (Haiku
4.5: 160 tys.; Haiku 5.5 ma okno 1M i progi domyślne) nie zaczynać nowej. Taki raport walidujesz jak każdy wynik — diff
tego, co zrobione — a resztę zlecasz **świeżemu agentowi tej samej linii**:
pierwotny brief + raport przekazania (decyzje i pułapki dosłownie) + „nie
powtarzaj zrobionego, zacznij od sprawdzenia stanu poleceniem X”. Nie
wznawiasz starego agenta przez `SendMessage` — jego długi kontekst to
właśnie koszt, przed którym chroni strażnik. W ocenie fal liczysz rundy
korekty briefów z kontynuacją osobno od briefów bez niej. Kontynuacja
`wykonawca-opus` to sygnał za dużego briefu: wpisujesz ją w rejestrze
i następny plan dzielisz drobniej (Faza 2, „Brief krótki”). Workerów
zewnętrznych (Muse, Gemini, Codex) strażnik nie widzi — ich pilnuje podział
briefu na jedną warstwę.

Gdy coś wizualnego po korekcie nadal wygląda źle albo jest tylko przybliżone
„na oko" (np. odstęp liczony z tokenu paddingu zamiast z realnego renderu),
**nie zlecasz kolejnej rundy poprawek na oko** — zlecasz research właściwej
techniki (kwalifikacja i wybór modelu/native effort per brief wg Fazy 2)
i dopiero potem brief korekty
z konkretną metodą.

Weryfikacja wizualna zawsze w prawdziwej przeglądarce (dev server), zgodnie
z `AGENTS.md` · FE · Finishing Every Implementation — jsdom/AXE nie dowodzi
kontrastu ani interakcji nakładek.

### Bug: test first — czerwony test przed łatką, ten sam test zielony po niej

Gdy work item to **Bug**, kolejność jest obowiązkowa i niezmienna:

1. **Najpierw test, który udowadnia błąd — osobny brief testowy.**
   Czerwony test Buga pisze zawsze nazwany agent `tester` (reguła 3).
   Recenzenta kwalifikujesz osobno wg Fazy 2. Gdy `tester` jest
   zablokowany, zgłaszasz brak warunku.
   Zautomatyzowany test (spec Vitest / test xunit; **nigdy test E2E
   Playwright w kodzie repo** — w MPLRT nie robimy testów E2E, decyzje
   użytkownika z 2026-10-04 i 2026-12-16; błąd widoczny tylko w przeglądarce → wyjątek niżej) odtwarzający
   dokładnie scenariusz ze zgłoszenia i asertujący **zachowanie poprawne**.
   Tester uruchamia go na kodzie bez poprawki — **musi być czerwony**, i to
   z powodu buga, nie z powodu literówki w teście czy brakującego providera —
   i wkleja wynik (nazwa testu, komunikat asercji) do raportu. Ty sprawdzasz,
   że czerwień pochodzi z buga.
   Po odebraniu czerwieni zapisujesz SHA-256 każdego pliku dowodu
   (`Get-FileHash -Algorithm SHA256`), także nowego, nieśledzonego.
2. **Dopiero potem łatka — osobny brief na linię zakwalifikowaną i wybraną
   wg Fazy 2**, z zachowaniem high-stakes i dostępu do Figmy/narzędzi
   **— z zakazem edycji pliku testu.**
   Zmienia się kod produkcyjny,
   nie test. Jeśli wykonawca zgłosi, że test źle opisał oczekiwane
   zachowanie, wracasz do kroku 1 z poprawionym briefem dla testera **przed**
   łatką — nigdy „dostrajanie” testu pod gotową łatkę.
3. **Ten sam test, bez zmian, ma być zielony** — plus cały pakiet
   (`npm test` / `dotnet test`), żeby łatka niczego nie rozjechała.
   Przed uznaniem zieleni porównujesz SHA-256 każdego pliku dowodu
   ze skrótem zapisanym po odbiorze czerwieni. Zmiana pliku dowodu
   oznacza powrót do kroku 1.
4. Test zostaje w repozytorium na stałe jako test regresyjny, nazwany po
   zachowaniu. Komentarz w teście może podać numer zgłoszenia ADO, który
   trafia też do commita. Zanotuj jego ścieżkę, `describe`/klasę i
   nazwę oraz oba wyniki (czerwony/zielony) — trafią do komentarza
   pieczętującego Buga w ADO (Faza 6, pkt 4).

Nigdy jeden brief „napisz test i napraw" — to dwa briefy do dwóch linii,
a Ty porównujesz oba wyniki, nie deklarację.

**Wyjątek przeglądarkowy.** Błąd, którego nie złapie spec Vitest ani test
xunit (widoczny wyłącznie w prawdziwej przeglądarce), **zgłaszasz
i uzasadniasz** w planie. Dowodem jest wtedy odtworzenie w przeglądarce
Playwrightem — artefakt sesji, nie test w kodzie — z tymi samymi
gwarancjami co test:

- **Dwie ręce.** Dowód BEFORE/AFTER i łatka to osobne briefy dla różnych
  wykonawców; autor łatki nie wykonuje ani nie edytuje dowodu. Łatka powstaje
  dopiero po przyjętym BEFORE.
- **Błąd interaktywny** (nakładka, nawigacja, formularz): scenariusz
  `browser-check` z Fazy 1 z asercją zachowania poprawnego, uruchamiany przez
  Ciebie. Za BEFORE uznajesz wyłącznie `FAIL` / `MAX_STEPS` — niespełnioną
  asercję ze spisanym `actual`; każdy inny status lub powód (`TIMEOUT`,
  `OFF_ORIGIN`, `ACTION_ERROR`, `ERROR`, `NEED_FALLBACK`, `LOOP`), błąd
  logowania i `artifactError` to wada przebiegu, nie dowód.
  AFTER to PASS z `passedWithoutActions: false` na **niezmienionym**
  scenariuszu: skrót (`Get-FileHash -Algorithm SHA256`) zapisujesz przy
  BEFORE i porównujesz przed uznaniem AFTER — rozjazd unieważnia dowód
  i wracasz do BEFORE. Dane z BEFORE nie mogą z góry spełniać asercji AFTER
  (osobne `testData` albo sprzątnięcie).
- **Błąd czysto wizualny** (np. odcień koloru — asercje `browser-check` nie
  sprawdzają stylu): worker przeglądarkowy (narzędzie jak w Fazie 3: CLI
  w linii Muse, MCP w Gemini i Codexie) wykonuje **wyłącznie kroki 3
  (BEFORE) i 6 (AFTER)** procedury `fix-devops-bug-mplrt` — zrzuty na
  trzech ekranach odniesienia (telefon, tablet, HD) × Light i Dark,
  mierzalna asercja przez `--raw eval` w CLI albo `browser_evaluate` w MCP
  (wyliczony styl wobec tokenu), spisane wartości i sparowane zrzuty
  (`screenshot --filename` / `browser_take_screenshot`) — na `baseUrl`
  podanym w briefie, bez
  jej kroków 5, 7 i 8 (`lint:fix`, `format`, commit, deploy); BEFORE i AFTER
  z tymi samymi asercjami.
- Część błędu, którą da się złapać testem jednostkowym, nadal dostaje
  czerwony test w repo.

## SemVer — niezależne wersje FE/BE (od 5.12, korekta 5.13)

Każde zmienione repo aplikacji (`MPLRT_FE`, `MPLRT_BE`) dostaje w tym zadaniu niezależny bump SemVer. Poziom wybierasz Ty na podstawie faktycznego diffa, nigdy wyłącznie po typie work itemu w ADO: `major` — breaking contract / usunięte publiczne zachowanie; `minor` — kompatybilna nowa funkcja; `patch` — fix, security, performance, refaktor/build zmieniający artefakt; `none` — sama dokumentacja/testy bez zmian artefaktu. Z całej zmiany bierzesz najwyższy poziom. Zadanie, które wydaje instrukcję redaktora, podbija wersję FE co najmniej o `patch` — także gdy FE nie miało innych zmian — bo PDF w `public/instrukcja/` zmienia artefakt FE, a link w panelu dokleja `?v=<wersja FE>`. Uzasadnienie (poziom + które zmiany go wymuszają) wpisujesz do planu (Faza 1) i raportu bramy (Faza 5); o decyzję pytasz tylko przy rzeczywiście niejasnej kompatybilności — nigdy rutynowo o numer.

Arytmetykę liczy deterministyczny skrypt stdlib (kwalifikacja semantyczna jest Twoja — skrypt nie wykrywa breaking change z diffa): `scripts/release_version.py` — pełna lokalna ścieżka Windows: `D:\projects\DTCode\Claude_Skills\Implement ADO Feature – MPLRT\scripts\release_version.py` (w briefach i wywołaniach podawaj zawsze pełną, żeby uruchomienie z cwd repo aplikacji nie było niejednoznaczne) — `--repo` absolutny katalog `--work-item` numer `--bump major|minor|patch|none` [`--initial X.Y.Z`] [`--write`]; bez `--write` tylko podgląd, nic nie zmienia.

- Źródło: `version.json` (`{"version":"X.Y.Z","lastRelease":{"workItem":2290,"baseVersion":"X.Y.Z","bump":"minor"}}`; strikt `X.Y.Z` bez zer wiodących, bez prerelease/build). Brak `version.json` w istniejącym repo to jednorazowe ustalenie `--initial` — honoruj już podaną decyzję startową (w MPLRT wersji startowej nie ustalono — przy pierwszym użyciu pytasz właściciela o `--initial`); inicjalizacja zapisuje pierwsze wydanie tego work itemu (`version`=base, `bump:"none"`, `initialized:true`), a powtórzenie tego samego work itemu z dowolnym bumpem zostaje przy tej wersji, bez dodatkowego bumpa. Inny work item gubi `initialized` i bumpuje normalnie od bieżącej wersji.
- Powtórzenie tego samego PBI (poza markerem inicjalizującym) przelicza od `baseVersion` (upgrade patch→minor/major przed wydaniem możliwy, downgrade nigdy); inne PBI startuje od bieżącej wersji. `none` nie rusza markera ani plików. Niespójny lub nieprawidłowy zapis to błąd bez zapisu.
- Idempotencja PBI chroni przygotowanie przed wydaniem: po opublikowaniu wersji każda dalsza zmiana artefaktu wymaga nowego wydania / nowego work itemu, nigdy nadpisania opublikowanego `X.Y.Z`. Przed wydaniem zwaliduj aktualną bazę repo i rozbieżności równoległej pracy — bez automatycznego zgadywania konfliktów. Skrypt nie sprawdza zdalnego opublikowania.
- FE: `package.json` + `package-lock.json` (top `version` i `packages[""].version`); BE: jawny `<Version>X.Y.Z</Version>` w pierwszym `PropertyGroup` w `MPLRTBE/MPLRTBE.csproj`, bez ruszania `PackageReference Version` i reszty XML. Niepoprawny XML, warunkowy pierwszy `PropertyGroup`, warunkowy `<Version>`, wiele `<Version>` albo `<Version>` poza pierwszym `PropertyGroup` to błąd bez zapisu. Repo rozpoznane po plikach; brak albo niejednoznaczność to błąd. Zapis atomowy pojedynczych plików — to nie transakcja FS, więc skrypt weryfikuje każdy plik po zapisie. Bez gita, tagów i `npm`.
- Kolejność: podgląd po stabilizacji zakresu, zapis **przed** quality gates i końcową bramą, przez delegowanego wykonawcę (brief z doborem per brief wg Fazy 2 — sesja główna nie pisze). Wersja, bump, ID PBI i manifesty muszą opisywać ten sam artefakt; pliki wersji wchodzą do commita Fazy 6 jak reszta plików zadania. Brak zgody na commit/push nie blokuje lokalnego przygotowania wersji.
- Deploy/restart/rollback nie robią bumpa; rollback pokazuje wersję obrazu. Numeru tego skilla tym narzędziem nie podbijasz.

## Faza 4 — Audyt SCSS przed zgłoszeniem gotowości

Zanim zgłosisz zadanie jako gotowe do mojej akceptacji, zlecasz przegląd
**wszystkich zmodyfikowanych plików SCSS** wykonawcy audytu dobranemu
wg kroków 1–2 Fazy 2. Muse (Spark 1.3 `max` wg tabeli reguły 8; próba była na Sparku 1.3) pozostaje
preferencją na podstawie dotychczasowej próby, nie wyłącznym przydziałem. Audyt: tylko odczyt,
jeden przebieg bez pominiętego pliku; jawny model/native effort,
uzasadnienie, pewność i alternatywy. Jeśli audyt pełni także rolę recenzji
z Fazy 4b, wymaga innej rodziny niż autor; sam audyt jej nie zastępuje.
Listę plików SCSS zbierasz z `git diff --name-only HEAD` i z nowych,
nieśledzonych wpisów `git status --porcelain -uall`. Brief zawiera tę listę
(Muse nie uruchamia gita), kryteria dosłownie, zakaz modyfikacji
i raport „co zastąpić / co wydzielić / co zostawić i dlaczego” na stdout;
po przebiegu `git status`. Gdy raport pominie plik, audyt nie jest odebrany:
ponownie kwalifikujesz i wybierasz linię do pełnego przeglądu.
Decyzję o wydzieleniu mixinu albo komponentu podejmujesz Ty na podstawie
raportu — nie czytasz sam każdego SCSS. Kryteria:

- Co da się zastąpić już zvendorowanym gridem/klasami Bootstrapa? Sprawdź
  realnie, nie zakładaj — jeśli zamiana rozbija jedną regułę na dwa miejsca
  bez realnego zysku (np. bo klasa której potrzebujesz, jak `.gap-*`, nie jest
  w ogóle zvendorowana), to nie jest to zysk i nie rób tego.
- To, czego nie da się zastąpić, a **powtarza się w kilku komponentach**,
  wydziel do wspólnego, reużywalnego kodu: mixin SCSS jako punkt wyjścia,
  a jeśli duplikacja jest strukturalna (to samo zachowanie/API, nie tylko
  wygląd — np. ta sama nakładka rozwijanej listy) — osobny współdzielony
  komponent Angulara, nie tylko style.

## Faza 4b — Recenzja niezależna (przed bramą)

**Recenzję uruchamiasz od razu po odbiorze jej jednostki** (brief
z plikiem niezmiennika albo ostatni brief danej rodziny w fali), przed
zależną falą i bramą potwierdzenia. Przegląd niescommitowanego diffu
zlecasz recenzentowi **z innej rodziny modeli niż autor diffu** (reguła 13
globalnego `CLAUDE.md`). Po audycie SCSS zachowujesz kontrolę kompletności
recenzji przed bramą. Okresowa ocena routingu nie zastępuje recenzji fali.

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

Ponownej recenzji poprawki nie zlecasz po drobnej korekcie z Fazy 2 (krok 4b),
chyba że poprawka zmienia logikę poza wskazanym miejscem.
Liczby recenzji nie limitujesz. Brief recenzenta wymaga sprawdzenia
zgodności z sekcją „Kod dla człowieka, nie dla agentów” z globalnego
`CLAUDE.md` i zgłaszania jej naruszeń jako znalezisk. Wymaga też
sprawdzenia scenariusza każdego P0/P1 przed zgłoszeniem i dosłownego
cytatu linii, a Ty każde P0/P1 potwierdzasz albo obalasz jednym poleceniem
przed poprawką. Architekt odbiera
rzeczywisty diff, lint, format, testy, build i wymagane dowody po każdej fali;
raport wykonawcy ani recenzenta nie jest sam w sobie dowodem.

**Sol:**

```powershell
& "$env:USERPROFILE\.claude\bin\worker-run.ps1" `
  -Engine codex -Mode review `
  -Repo D:\projects\DTCode\MPLRT_FE `
  -Model gpt-6.2-sol -Effort high `
  -Title "Recenzja PBI #<numer>"
```

(bez `-BriefFile` wrapper sam dokleja `--uncommitted`; dla `MPLRT_BE` `-Repo`
wskazuje na to repo). To przykład wywołania Sola `high`, nie automatyczny
przydział; `-Model` i `-Effort` mają odpowiadać parze wybranej w briefie.
`--uncommitted` obejmuje całe drzewo, więc używasz go tylko wtedy, gdy
w drzewie jest wyłącznie recenzowana praca. Przy recenzji briefu w trakcie
fali, przy mieszanej fali i przy cudzej pracy w drzewie Sol dostaje
`-BriefFile` z listą plików briefu albo autora jako instrukcją przeglądu
(wtedy wrapper nie dokleja `--uncommitted`).
Nie wolno objąć recenzją kodu własnej rodziny.

**Muse:** wrapper nie ma dla niego trybu `review`, a Muse nie uruchamia
gita — diff przydzielonego zbioru plików innej rodziny (`git diff HEAD -- <pliki>`)
i listę nowych plików wklejasz do briefu wg szablonu „Recenzja przez Muse"
z `external-workers`; `-Repo` to repozytorium, więc Muse czyta `AGENTS.md`
i dowolne pliki dla kontekstu. Po przebiegu `git status` — recenzja niczego
nie zmienia.

**Gemini:** `worker-run.ps1 -Engine gemini` z jawną konfiguracją
pary `model/native effort` zapisanej w briefie po kwalifikacji i `-Access read`;
effort musi odpowiadać suffixowi identyfikatora modelu, więc pomiń `-Effort`
albo podaj wartość zgodną z suffixem — nigdy sprzeczną. Brief według
sekcji „Gemini (Antigravity CLI `agy`)” skilla `external-workers`:
wklejony diff przydzielonych plików innej rodziny, **wszystkie ścieżki
bezwzględne**, jawne polecenie przeczytania `AGENTS.md` (w trybie bez
interfejsu nie ładuje się sam) i zakaz poleceń powłoki.
Uprawnienia Antigravity dopuszczają tylko odczyt `D:\projects\DTCode`
i stron WWW, więc recenzja z definicji niczego nie zmienia.
**Konto (od 2026-12-02):** konto B w WSL ma wyłącznie Hydrogen (bez MCP),
więc recenzja Neonem (`-Access read`) idzie bez parametru na konto A —
wrapper sam kieruje tam modele, których B nie ma. Odczyt Hydrogenem idzie
bez parametru na B (ścieżki Windows tłumaczy wrapper, ścieżki bezwzględne
dawaj w backtickach); na A tylko z `-GeminiHost windows -GeminiPowod
"<powód>"`, gdy B jest zablokowane albo brief wymaga MCP. Materiał spoza
`D:\projects\DTCode` (np. `~/.claude/bin`) skopiuj do `_robocze`. Przed
kwalifikacją sprawdź `Gemini: …` w linii `[pule]`: przy `zablokowane do …`
wrapper odmówi startu, więc kwalifikujesz inną linię albo czekasz na reset.

**Lokalny sygnał jakości** wspiera recenzje Spark/Gemini. To preferencja do
weryfikowania w rejestrze, nie wyłączność ani warunek limitu dla Sola.

**Bramka końcowa — `gpt-6.2-sol` `max`, raz na feature wysokiej stawki
(od 2026-10-05; wcześniej Astra).** Lista high-stakes MPLRT jest pusta
(decyzja właściciela, 2026-11-24): logowanie i sesja panelu, przyjmowanie
plików i migracje danych to zwykłe briefy z recenzją innej rodziny, a zmiana
wprowadzająca płatności, konta użytkowników albo role wraca do właściciela
przed planowaniem. Gdy właściciel listę przywróci i feature dotyka jej
pozycji, **po** recenzjach etapów i ich poprawkach, a przed bramą
potwierdzenia, zlecasz recenzję całego niescommitowanego diffu
feature'a (ta sama komenda, `-Model gpt-6.2-sol -Effort max`,
`-Title "Bramka Sol PBI #<numer> FE|BE"`) — osobno na każde repozytorium,
każde w całości w jednym przebiegu. Oba przebiegi puszczasz **równolegle**,
gdy `[pule]` pokazuje zapas okna 5 h Codexa na oba (od 2026-11-16). Przy
sygnale ostrzegawczym albo bez odczytu idą **sekwencyjnie** — dwie równoległe
bramki na dużym diffie potrafią wyczerpać okno Plus. Brief przez
`-BriefFile` (niestandardowe instrukcje; zakres: `git diff HEAD` +
`git status --porcelain -uall`) — sprawdź w nim kontrakt FE ↔ BE z kodem,
bo błędna przesłanka zatrzymuje recenzję na klauzuli STOP. Bramka
**uzupełnia** recenzje etapów, nigdy ich nie zastępuje. Jej niezależność dotyczy plików niosących
niezmiennik high-stakes (pisze je `wykonawca-opus`, w wyjątku CZERWONEGO
Muse Wonder Full `max`, w próbie C2 `wykonawca-sonnet-xhigh`); briefy bez niezmiennika, także pisane przez Codex, mają
niezależność z recenzji fali z rodziny innej niż Codex — bramka czyta
cały diff funkcji w jednym przebiegu (recenzji nie dzielisz na porcje
≤ 5 plików, te dotyczą implementacji/testów Codexa), ale dla nich nie
zastępuje recenzji fali. Wyłącznie `max`, bez obniżania po limicie:
limit Codexa blokuje bramkę do resetu. Darmowy pełny reset Codexa, gdy
`[pule]` go pokazuje, to rezerwa bramki — proponujesz go właścicielowi
zamiast czekania i nie zużywasz go na zwykłe briefy. Bramka raz na feature
łapie defekty, które przeszły recenzje etapów. Znaleziska triażujesz razem
z recenzjami etapów; w raporcie przed bramą zaznaczasz, co znalazła tylko
bramka. Kryterium stawki wpisujesz do planu (Faza 1), nie decydujesz o nim
po fakcie.

**Dlaczego nie Astra (decyzja właściciela 2026-10-05, reguła 6 globalnego
`CLAUDE.md`).** `gpt-6-astra` `max` nie mieści się w ChatGPT Plus (widełki
5–45 wiadomości / 5 h wobec 15–160 Sola 6.1), a 6.1 Sol `max` ma prawie
Intelligence Index Astry `max` (51,8 wobec 52,7) za 4,5× niższy koszt
zadania. Próba Astra/Sol z 2026-09-30 jest zamknięta jako niewykonalna.

Co robisz z wynikiem — **triaż, nie posłuszeństwo** (skill
`superpowers:receiving-code-review` obowiązuje):

1. Każde znalezisko klasyfikujesz: **defekt** (naprawić), **sporne**
   (rozstrzygasz Ty, z uzasadnieniem w raporcie), **fałszywy alarm** (recenzent
   nie zna konwencji repo — np. zgłasza brak `standalone: true`, `p-button`
   zamiast `[pButton]` albo kolor z tokenu jako „błąd"). Fałszywe alarmy
   wypisujesz z jednym zdaniem dlaczego; nie naprawiasz ich.
2. Defekty wracają **do tej samej linii, która pisała kod** (Muse do
   Muse, Gemini do Gemini, `wykonawca` do `wykonawcy`, `wykonawca-opus`
   do `wykonawca-opus`, Codex do wybranej linii Codexa) jako brief korekty
   — nie łatasz sam. Wyjątek to drobna korekta z Fazy 2 (krok 4b): plik bez
   niezmiennika, znana treść, do ~10 linii w ≤ 2 plikach. Po limicie albo rzeczywistym niepowodzeniu ponownie
   kwalifikujesz i wybierasz pary wg Fazy 2; brak bezpiecznej linii oznacza
   zatrzymanie i zgłoszenie blokady.
3. Po korekcie **nie zlecasz drugiej recenzji** — weryfikujesz poprawkę
   dowodem (diff + lint + testy). Druga runda tylko wtedy, gdy korekta
   dotknęła > ~5 plików albo zmieniła kształt API.
4. Do raportu przed bramą dołączasz: liczbę znalezisk w każdej klasie
   i listę spornych z Twoim rozstrzygnięciem.

Diff czysto mechaniczny (i18n, rename, przeniesienie pliku) nie pomija tej
fazy — reguła 13 nie ma wyjątku; kwalifikujesz go jako niską stawkę
i piszesz to wprost w raporcie.

### Rejestr istotnych briefów i okresowa ocena routingu

Po istotnym briefie architekt zapewnia wpis do
`docs/model-routing-evaluation.md` w repozytorium `Claude_Skills`,
zgodnie z kanonicznymi polami wpisu (szablon w sekcji 4 rejestru): neutralny identyfikator lub typ
zadania bez treści biznesowej; archetyp; stawka; niepewność; linia/model/
native effort wykonawcy i recenzenta; dopuszczone alternatywy; powód,
sygnał dostępności i pewność; wynik pierwszego podejścia; liczba rund korekt;
czas do akceptacji; potwierdzone i odrzucone znaleziska z priorytetem;
defekty po odbiorze; wymagane testy i dowody. Wpis obejmuje rzeczywiste
wyniki i zmiany linii; dane jeszcze nieustalone oznaczasz jawnie, zamiast
zgadywać, i uzupełniasz po odbiorze lub wykryciu defektu. Mechaniczne
drobiazgi bez istotnej pracy nie wymagają wpisu.

Rejestr nie zawiera promptów, diffów, danych osobowych, poświadczeń,
tajemnic handlowych ani surowych zestawień tokenów. Nie dubluje
`token-report.py` ani raportu per ADO; Faza 1b i Faza 6 nadal je stosują.

Pierwszy przegląd po **10–15 istotnych briefach**, kolejne po kolejnych
**10–15** albo istotnej zmianie modeli/pomiaru limitów. Istotny błąd lub
kilka kosztownych poprawek uruchamia dodatkowy przegląd. Wyniki oceniasz
per archetyp; mała próbka nie uzasadnia rankingu. To rytm operacyjny,
nie próg statystycznej wystarczalności ani scoring. Recenzja kodu (od razu
po odbiorze jej jednostki) i odbiór dowodów przez architekta (po każdej
fali) obowiązują bez zmian.

## Faza 4c — Przegląd zgodności dokumentacji z implementacją (przed bramą)

Po recenzjach fal, bramce końcowej i wszystkich ich poprawkach — gdy kod jest
w stanie, który pokażesz na bramie — sprawdzasz, czy dokumentacja opisuje to,
co faktycznie zaimplementowano. Dziennik rozbieżności łapie to, co ktoś
zauważył; przegląd łapie to, czego nikt nie zgłosił. Faza obowiązuje w każdym
zadaniu, także w refaktorze i w Bugu — refaktor bez zmiany zachowania kończy
się macierzą bez rozbieżności z uzasadnieniem, nigdy pominięciem fazy.

**Zakres — w obie strony:**

- **dokument → kod:** każde twierdzenie dokumentów z mapy i dokumentów
  zmienionych w tym zadaniu, w zakresie zadania — zachowanie, stany ekranu,
  napisy (tekst dokumentu wobec `pl.json` i komunikatów BE — jedyny język
  to `pl`, bez wyboru języka w interfejsie),
  walidacje i limity, komunikaty błędów, kontrakt API, uprawnienia, przypadki
  brzegowe — ma pokrycie w kodzie;
- **kod → dokument:** każde zachowanie, napis i reguła z diffu, widoczne dla
  użytkownika albo istotne biznesowo, jest opisane w źródle prawdy, nie
  w kopii (§10 i §14 instrukcji repo `Dokumentacja`).

**Wykonawca przeglądu** — kwalifikowany i wybrany wg kroków 1–2 Fazy 2: tylko
odczyt repozytoriów kodu i repo `Dokumentacja`; jawny model/native effort,
uzasadnienie, pewność, alternatywy i status dostępności; inna rodzina niż
autor zmian dokumentacji w tym zadaniu (Fable nie recenzuje). Brief zawiera
mapę dokumentacji i dziennik rozbieżności, listy zmienionych i nowych plików
kodu z obu repo (`git diff --name-only HEAD` + `git status --porcelain -uall`)
oraz plików dokumentacji, kryteria akceptacji PBI/Buga, polecenie
przeczytania `D:\projects\DTCode\Dokumentacja\MPLRT\AGENTS.md`
i stosowania `D:\projects\DTCode\Dokumentacja\MPLRT\INSTRUKCJA-DLA-AI.md`
oraz wymagany format wyniku. Linia bez gita (Muse, Gemini) dostaje te
listy od architekta. Jeden przebieg obejmuje cały zakres; gdy przekracza
budżet briefu (reguła 15), dzielisz po grupach
dokumentów — każda grupa w całości, z całym kodem, który ją realizuje. Przy
diffie do ~5 plików i jednym–dwóch dokumentach przegląd robisz sam (reguła 11),
w tym samym formacie.

**Wynik — macierz zgodności (format obowiązkowy):**

| Dokument › sekcja (id, `status`) | Twierdzenie albo zachowanie | Kod (`plik:linia`) | Werdykt | Proponowana akcja |
| --- | --- | --- | --- | --- |

Werdykty: `zgodne` · `dokument nieaktualny` (kod celowo robi co innego) ·
`kod odbiega` (rację ma dokument) · `brak w dokumencie` · `brak w kodzie`.
Rozbieżność to jeden wiersz; `zgodne` podajesz liczbą per sekcja, żeby było
widać, że każda sekcja mapy została sprawdzona. Każdy werdykt inny niż
`zgodne` recenzent sprawdza w pliku przed zgłoszeniem (jak P0/P1 w Fazie 4b).

**Triaż — Twój, nie recenzenta:**

1. `dokument nieaktualny` / `brak w dokumencie` → wpis do dziennika i brief
   dokumentacji (dokument `zatwierdzony` — datowana rewizja do zatwierdzenia
   na bramie). Gdy rozbieżność dotyczy decyzji produktowej, której właściciel
   nie podjął, to pytanie do właściciela, nie rewizja z domysłu.
2. `kod odbiega` / `brak w kodzie` → defekt: brief korekty do linii autora
   (Faza 4b, pkt 2), potem dowód (diff + lint + testy, przy zmianie UI
   `browser-check`).
3. Sporne (nie wiadomo, czy rację ma kod, czy dokument) → pytanie do
   właściciela w raporcie bramy; sprzeczność między dokumentami →
   `kwestie-otwarte/` (§13).
4. Fałszywy alarm → jedno zdanie dlaczego.

**Instrukcja redaktora** — weryfikacja decyzji z planu na difie zadania.
W katalogu narzędzi instrukcji uruchamiasz (Ty — polecenie czyta lokalne
repozytoria git):

```powershell
cd D:\projects\DTCode\Dokumentacja\MPLRT\instrukcja-redaktora\narzedzia
npm run wplyw -- --fe D:\projects\DTCode\MPLRT_FE --dokumentacja D:\projects\DTCode\Dokumentacja
```

Narzędzie czyta niezatwierdzone zmiany obu repozytoriów i wskazuje
rozdziały do sprawdzenia po identyfikatorach dokumentów interfejsów,
ścieżkach FE i kluczach tłumaczeń (`opisuje` w nagłówku rozdziału);
przy zmianie pliku współdzielonego każe sprawdzić wszystkie rozdziały.
`wplyw` porównuje tylko zmiany w `MPLRT_FE` i w `interfejsy/` — zmiana
w `MPLRT_BE`, `reguly-biznesowe/` albo `procesy-biznesowe/` wymaga
ręcznego porównania z krokami i częściami „Dobrze wiedzieć” rozdziałów.
Wynik dopisujesz do punktu „Instrukcja redaktora” w planie. Gdy wynik
nie zgadza się z decyzją z Fazy 1 (narzędzie wskazuje rozdział, który
plan pominął, albo nic nie wskazuje mimo zmiany opisanego zachowania),
rozstrzygasz na korzyść wydania: brak rozdziału na liście nie zwalnia
z wydania, gdy zmiana dotyka opisanego zachowania.

Gdy `wersja.json` instrukcji ma puste `data`, instrukcja nie była jeszcze
wydana: zadanie jej nie wydaje, tylko zapisuje w planie, które rozdziały
zmieni pierwsze wydanie, i zmienia ich źródła (punkt „Instrukcja redaktora”
w Fazie 1). Wyjątkiem jest PBI linku „Instrukcja”, które robi pierwsze
wydanie: zostawia w `ZMIANY.md` gotową sekcję `## 1.0.0` i kończy
poleceniem `npm run wydaj -- --pierwsze --fe D:\projects\DTCode\MPLRT_FE`
zamiast `--poziom`.

Przy wydaniu brief dokumentacji zmienia tylko źródła instrukcji: tekst
rozdziałów, definicje zrzutów, dane przykładowe i nową sekcję `ZMIANY.md`
z nagłówkiem `## <nowy numer X.Y.Z>` bez daty na górze (numer =
`wersja.json` podbity o wybrany poziom) i punktami `Nowe:`, `Zmienione:`,
`Poprawione:`, `Usunięte:` językiem redaktorki. Resztę robisz Ty, w tej
kolejności: przygotowanie lokalnej kopii (zdanie niżej), `npm run dane`
(zawsze, bez `--rozdzial`: `-NowaBaza` zaczyna od pustej bazy, a rozdziały
wskazują zawody z `00-zawody.yaml`), `npm run zrzuty -- --rozdzial NN-nazwa` dla
każdego zmienionego rozdziału albo `npm run zrzuty` bez `--rozdzial`,
gdy `wplyw` kazał sprawdzić wszystkie, `npm run pdf -- --robocza`
i obejrzenie zmienionych stron, recenzja językowa modelem z innej rodziny
niż autor tekstu (każdy poziom wydania; przy `Z` tylko zmienione strony)
z pytaniem „Co jest niejasne dla osoby bez doświadczenia z komputerem?”,
poprawki, zapisane podbicie wersji FE (sekcja „SemVer”, co najmniej
`patch`; gdy plan przyjął „bez wydania” i FE nie ma jeszcze podbicia w tym
zadaniu, zlecasz je teraz, bo `wydaj` zapisuje w `wersja.json` instrukcji
bieżącą wersję FE), a na końcu `npm run wydaj -- --poziom X|Y|Z
--fe D:\projects\DTCode\MPLRT_FE` i odbiór PDF. Wersja jest podbijana
dopiero przez `wydaj`, więc poprawki po recenzji nie wymagają drugiego
numeru. Zadanie, które zmienia opisane zachowanie bez nowego wydania
instrukcji, nie jest skończone.

Przygotowanie kopii (szczegóły w `README.md` instrukcji
`d:\projects\DTCode\Dokumentacja\MPLRT\instrukcja-redaktora\README.md`):
kopia uruchamia FE z `D:\projects\DTCode\MPLRT_FE` i BE z
`D:\projects\DTCode\MPLRT_BE`, więc zwolnij porty 4201 i 5194 (zatrzymaj
serwer deweloperski z wcześniejszych faz), uruchom
`powershell -NoProfile -File D:\projects\DTCode\Dokumentacja\MPLRT\instrukcja-redaktora\narzedzia\srodowisko.ps1 -NowaBaza`,
ustaw `INSTRUKCJA_EMAIL` i `INSTRUKCJA_HASLO` z konta demo z README BE (bez
wypisywania) oraz `LANGUAGETOOL_DIR`, a po pracy to samo polecenie
z `-Zatrzymaj`.

**Odbiór fazy:** każdy wiersz rozbieżności rozstrzygnięty; w dzienniku
zostają co najwyżej wpisy `czeka na właściciela`; diff repo `Dokumentacja`
przeczytany przez Ciebie (`git diff` i `git status --porcelain` — w tym repo
też bywa cudza praca w toku, więc odbierasz wyłącznie pliki tego zadania,
w tym pliki instrukcji redaktora z tego kroku);
raport zmian dokumentacji w formacie §17 instrukcji repo (zmieniono,
sprawdzono, wpływ, nierozstrzygnięte, decyzje człowieka). Poprawka kodu
z tej fazy, która zmienia zachowanie, wraca do przeglądu — na swojej delcie,
nie na całym feature'ze.

## Faza 5 — Brama potwierdzenia (nie zamykaj ADO sam)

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

Oraz punkt **„Instrukcja redaktora”**: decyzja z planu („bez wydania”
z powodem albo „wydanie X, Y lub Z” z listą rozdziałów), wynik
`npm run wplyw`, numer wydania, recenzja językowa (model z innej rodziny
niż autor tekstu) i odbiór PDF.

Oraz punkt **„SemVer”**: bump z uzasadnieniem i pary stare→nowe per
zmienione repo (z podglądu/zapisu skryptu). Gdy commit/push nie jest autoryzowany, raport
niesie też gotowy tekst komentarza dostępności (wypełniony szablon z Fazy 6,
pkt 5) — bez ogłaszania publikacji. Bez tych punktów brama nie jest gotowa.
Raport potwierdza też recenzję i odbiór dowodów każdej fali, spełnienie
ograniczeń routingu oraz wpisy istotnych briefów do rejestru (albo
uzasadnione mechaniczne pominięcia); gdy lista high-stakes istnieje,
zawiera też aktualny wynik bramki końcowej (`gpt-6.2-sol` `max`).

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

## Faza 6 — Domknięcie po potwierdzeniu

Wykonaj w tej kolejności:

1. **Commit i push** na `main` — numer PBI w branchu i w commicie
   (CLAUDE.md · Git Workflow). Dokumentację produktową commitujesz
   i pushujesz w tym samym kroku w repo `Dokumentacja` — nigdy „później”;
   `git add` tylko pliki dokumentacji z dziennika i z Fazy 4c (w tym repo
   też bywa cudza praca w toku). Przed commitem dziennik rozbieżności ma
   wyłącznie wpisy `zamknięty`.
   Do commita wchodzą jawnie także pliki wersji z procedury SemVer:
   `version.json` oraz manifesty zmienionych repo (FE: `package.json`
   i `package-lock.json`; BE: `MPLRTBE/MPLRTBE.csproj`) — jak reszta
   plików zadania.
   Przy wydaniu instrukcji redaktora do commita FE wchodzi też
   `public/instrukcja/instrukcja-panelu-redaktora.pdf` razem z wersją
   FE, a na commicie instrukcji w repo `Dokumentacja` stawiasz znacznik
   `git tag mplrt-instrukcja-v<wersja>` (np. `mplrt-instrukcja-v1.2.0`)
   i wysyłasz go osobno (`git push origin mplrt-instrukcja-v<wersja>`),
   bo sam push gałęzi znaczników nie wysyła.
   `git add` **jawnie, tylko pliki z briefów
   tego zadania** — w drzewie bywa cudza praca w toku z równoległej sesji,
   nigdy `git add -A`.
   **Wdrożenie na PRE po pushu jest wyłącznie ręczne.** Za zgodą właściciela
   uruchamiasz `.github\workflows\deploy-preprod.yml` przez
   `workflow_dispatch` w każdym zmienionym repo kodu (`MPLRT_FE`,
   `MPLRT_BE`). Czekasz na przebiegi i sprawdzasz wersję na żywo (pkt 5).
   Sam push niczego nie wdraża. Kontenery na `jan211` sprawdzasz przez MCP
   Mikrusa. Nazwy zmiennych kontenera odczytujesz wyłącznie z `.Config.Env`
   przez `docker inspect`: dzielisz każdy wpis przy pierwszym `=` po stronie
   serwera i wypisujesz tylko nazwę. Nigdy nie używasz `printenv`.
2. **Statusy tasków deweloperskich** PBI (FE/BE/DB itd. — nie Manual
   tests, ten zostaje otwarty, zwykle już przypisany do testera):
   `Done` dla zrobionych (z `In Progress` ustawionego w Fazie 1b),
   `Rejected` z komentarzem uzasadniającym dla pominiętych (zwykle już
   ustawione w Fazie 1b — tu tylko te, które wypadły z zakresu później).
   - **Task „Figma” zamykaj tylko wtedy, gdy makiety rzeczywiście istnieją
     — i sprawdź to, zanim ustawisz `Done`.** Plik makiet MPLRT startuje
     pusty, więc task bez linku do makiety w briefie idzie do `Rejected`
     z uzasadnieniem, że ekran opisuje dokumentacja `interfejsy/`. Gdy brief ma link: dowodem jest makieta w pliku
     Figma, nie opis taska ani link w PBI: pobierz metadane wskazanych
     node-id (`mcp__claude_ai_Figma__get_metadata`, ew. `get_screenshot`)
     i potwierdź, że każda kompozycja wymieniona w opisie taska (strony,
     zestawy komponentów, warianty telefon/tablet/HD × Light/Dark
     itp.) faktycznie tam jest. Makiety z Fazy 1 zwykle już to spełniają —
     wtedy Figma idzie do `Done` w tym samym batchu co FE/BE/DB. Jeśli
     opis obiecuje więcej, niż plik zawiera, task zostaje otwarty, a w
     komentarzu wpisz, czego brakuje. PBI bez warstwy UI → `Rejected`
     z uzasadnieniem, jak każdy inny nieadekwatny task.
   - **Gdy work item to Bug**, sub-taski to `Fix` i `Retest` (patrz
     `azure-devops-mplrt`): `Fix` → `Done`, `Retest` zostaje otwarty dla
     testera.
   - **Bug techniczny — retest robi architekt** (decyzja właściciela
     2026-12-07). Dotyczy Buga, który nie zmienia zachowania aplikacji
     widocznego dla testera: przebiegi CI/CD, testy automatyczne,
     środowisko testów, narzędzia. Tester go nie sprawdza. Plan (Faza 1)
     zapisuje to w kroku domknięcia. Po pushu sprawdzasz kryteria
     akceptacji na CI: wynik każdego wymaganego przebiegu, liczby plików
     i testów (bez pominiętych i ponowionych) oraz wymagane braki w logu.
     Wynik wpisujesz w komentarzu do taska `Retest` (tabela kryterium ×
     przebieg). Następnie zapisujesz komentarz pieczętujący w Bugu (pkt 4).
     Po obu komentarzach ustawiasz `Retest` i Bug na `Done` w pkt 8,
     z przypisaniem do `kontakt@DTCode.pl`, a pkt 6 i 7 pomijasz.
     Bug ze zmianą zachowania aplikacji idzie dalej do testera.
3. **Przypadki testowe w QA Sphere — skill `qasphere-test-generator`, po
   pushu, przed przekazaniem testerowi** (decyzja właściciela 2026-10-13).
   Przypadki trafiają do projektu QA Sphere `MPL`.
   To uzgodnienie całego obszaru, nie dopisanie nowych: najpierw przegląd
   przypadków, które już są w QA Sphere (Krok 2b skilla — każdy dostaje
   werdykt zostaje / aktualizacja / `[Removed]`), potem nowe tylko tam, gdzie po
   przeglądzie została luka. **Zakres przeglądu** wskazujesz sam — foldery
   QA Sphere obszaru funkcjonalnego, którego dotyczy zadanie (całe
   poddrzewa), ustalone z drzewa folderów w `context.json` i z mapy
   dokumentacji; trafiają do `qas.py context --review-folder`.
   Wywołaj skill narzędziem `Skill` i przeprowadź go w całości według jego
   sekcji „Podział pracy”; tu jego procedury nie powtarzasz, a ogólny
   routing jej nie nadpisuje (Faza 2). Przypadki pisze do pliku podglądu
   linia autora z tamtej sekcji, recenzuje je inna rodzina, a wysyła,
   poprawia i weryfikuje architekt skryptem `qas.py`. Sesja nie pisze treści
   przypadków i nie woła `create_test_case` / `update_test_case`.
   - **Brief generatora korzysta z tego zadania**, nie ze świeżej analizy:
     numer, tytuł i link work itemu; commity z pkt 1 (bez autoryzacji pushu:
     zakres `git diff` drzewa roboczego); dokumenty `zatwierdzony` z mapy
     dokumentacji i Fazy 4c, w brzmieniu po rewizjach zatwierdzonych na
     bramie; linki do makiet z planu, wyłącznie jako `links` (gdy brief
     miał link — inaczej pomijasz); adres PRE, wymagana rola i sposób
     uzyskania dostępu; znane defekty i świadome pominięcia; zakres
     przeglądu (id i ścieżki folderów) i zmiany zachowania z dziennika
     rozbieżności, które mogą unieważnić istniejące przypadki. Dla Buga:
     przypadek regresji z krokami odtworzenia z planu, opisujący poprawne
     zachowanie, oraz werdykty dla przypadków, których dotyczy łatka.
     Haseł nie wpisujesz do briefów ani przypadków. Dane konta redaktora
     PRE są w `~/.claude/sekrety/mplrt-preprod-redaktor.env`.
   - **Podgląd przypadków to osobna brama** (Krok 5 skilla), której
     potwierdzenie z Fazy 5 nie obejmuje: tabela z `qas.py table` w
     wiadomości `**[Krok X/N]** Przypadki QA Sphere — czeka na Ciebie …`.
     Przed publikacją sprawdzasz plik podglądu od Muse pod kątem
     zepsutych polskich znaków (lint ich nie wykrywa). Przy błędzie plik
     wraca do autora.
     Tabela pokazuje też wynik przeglądu: ile zostaje, co idzie do
     aktualizacji i listę „Do usunięcia — [Removed]” z powodami — każdy taki
     wpis akceptujesz z osobna. Zapis (`qas.py folders` → `push` → `update`
     → `retire`, potem jedno pełne `verify`; pośrednio tylko
     `verify --only`) uruchamiasz dopiero po „ok”;
     poprawki zgłoszone na tej bramie idą briefem korekty do linii autora.
   - **`[Removed]` to oznaczenie, nie usunięcie.** API QA Sphere — REST
     i MCP — nie usuwa ani nie przenosi przypadków (zmierzone 2026-10-13),
     więc `qas.py retire` dodaje tag `[Removed]` i prefiks tytułu
     `[Removed] `, bez folderu „Kosz” (decyzja właściciela 2026-10-13).
     Adresy oznaczonych przypadków podajesz właścicielowi w komunikacie
     końcowym (pkt 9) — usuwa je w UI, jeśli chce; z przekazaniem testerowi
     na to nie czekasz.
   - **Krok pominięty w planie** (Faza 1) oznaczasz w pliku kroków jako
     zrobiony z tym uzasadnieniem. **Blokada** — brak transportu QA Sphere
     albo dopuszczonej linii autora lub recenzenta po ponownej kwalifikacji
     (reguła 2) — daje stan `zablokowane` z brakującym warunkiem;
     `Ready for tests` czeka wtedy na decyzję właściciela.
   - Briefy autora i recenzenta wpisujesz do rejestru jak każdy istotny
     brief. Wynik potwierdzony przez `qas.py verify` (folder, `seq` nowych,
     zaktualizowanych i oznaczonych `[Removed]`, linki z Kroku 7 skilla) trafia
     do komentarza dostępności (pkt 5) i do komunikatu końcowego.
4. **Komentarz pieczętujący Buga — obowiązkowy, przed zmianą stanu.** Dla
   Buga technicznego zapisujesz go po komentarzu z dowodem CI w `Retest`
   (pkt 2), z sekcją dostępności z pkt 5, przed ustawieniem któregokolwiek
   z nich na `Done`. Po naprawieniu buga dodaj komentarz bezpośrednio do
   work itemu Buga (`wit_work_item_comment_write`), z **nazwą i lokalizacją
   testu, który go pieczętuje**, w stałym układzie:
   - **Test pieczętujący:** `<ścieżka pliku od korzenia repo>` ›
     `<describe/klasa>` › `<nazwa testu>` (repo `MPLRT_FE` / `MPLRT_BE`);
   - **Przed łatką:** czerwony — wklej komunikat asercji z przebiegu na
     kodzie bez poprawki;
   - **Po łatce:** zielony, test bez zmian; wynik całego pakietu
     (`npm test` / `dotnet test` — liczby);
   - **Commit:** hash i gałąź z `(Bug #<numer>)`.

   Bez tego komentarza nie przechodzisz do pkt 5 — tester ma wiedzieć, co
   dokładnie chroni tę naprawę i gdzie to znaleźć, bez czytania diffu. Jeśli
   zaszedł wyjątek przeglądarkowy z Fazy 3, komentarz mówi to wprost
   i zamiast testu podaje: kroki odtworzenia, nazwę i skrót SHA-256
   scenariusza albo asercje workera MCP, wartości BEFORE (FAIL) i AFTER
   (PASS), zrzuty BEFORE/AFTER, kto dowodził, a kto łatał, wynik całego
   pakietu (`npm test` / `dotnet test` — liczby) oraz hash commita.

5. **Komentarz dostępności wersji — obowiązkowy, do SAMEGO PBI albo Buga,
   po autoryzowanym commicie/pushu, PRZED zmianą stanu na `Ready for tests`.**
   Dla Buga nie piszesz drugiego komentarza — sekcję dostępności dopisujesz
   do komentarza pieczętującego z pkt 4. Bez autoryzacji commit/push NIE
   ogłaszasz publikacji ani NIE wysyłasz tego komentarza — wypełniony szablon
   odkładasz do raportu bramy (Faza 5). Bram autoryzacji ten punkt nie zmienia.

   Szablon — pola w `<…>` to placeholdery do wypełnienia danymi tego zadania,
   NIE gotowe fakty:

   ```text
   Dostępność funkcji / poprawki:
   - FE: od <SemVer zawierający zmianę>; commit <pełny SHA>.
   - BE: od <SemVer zawierający zmianę>; commit <pełny SHA>.
   Weryfikacja PRE — <czas odczytu UTC>:
   - FE wdrożony: <SemVer + SHA + build/run> albo "niezweryfikowane / niewdrożone".
   - BE wdrożony: <SemVer + SHA + build/run> albo "niezweryfikowane / niewdrożone".
   - Odczyt (hosty według „Environments” w D:\projects\DTCode\MPLRT_FE\AGENTS.md):
     FE — https://pre.mplrt.eu/version.json; BE — metadane z GET
     https://api.pre.mplrt.eu/ (wersja assembly). Dla SHA i run BE
     porównujesz digest obrazu uruchomionego kontenera z digestem
     z przebiegu wdrożenia BE, który wskazuje commit.
   - Warunek rozpoczęcia retestu: live zawiera commit funkcji/fix po obu wymaganych stronach; numer i commit porównane do komentarza; FE w otwartej karcie może być starszy niż aktualny endpoint — odświeżyć i sprawdzić wersję ZAŁADOWANEGO FE.
   Przypadki testowe QA Sphere (projekt <klucz projektu>, folder "<ścieżka od korzenia projektu>"): nowe <seq, …>; zaktualizowane <seq, …>; wycofane — oznaczone [Removed], nie wykonywać <seq, …>; https://dtcode.eu1.qasphere.com/project/<klucz projektu>/tcase/<seq> — albo "brak — <powód pominięcia lub blokady>".
   ```

   Zasady wypełniania:

   - Wersję dostępności bierzesz z `version.json` COMMITOWANEGO/wybudowanego
     artefaktu, nigdy z bieżącego lokalnego HEAD po dalszych zmianach.
     Zmieniona strona dostaje zawsze konkretny nowy numer. Jawnie rozróżniasz
     wersję zawierającą zmianę od wersji LIVE.
   - Strona niezmieniona w tym zadaniu: „bez zmian w tym zadaniu; wymagana
     `<potwierdzona wersja kontraktu>`" — tylko gdy wersja kontraktu jest
     naprawdę ustalona; w przeciwnym razie „bez zmian w tym zadaniu; wersja
     bazowa nieustalona". Nigdy nie wymyślasz nowego numeru ani „dowolna".
   - Samo `SemVer live >= docelowej` to NIE dowód dostępności (inne branche,
     rollback, rebuild, różna historia). Dowodem jest dokładny docelowy SHA
     albo zweryfikowane zawieranie docelowego commita przez live SHA
     (ancestry) + zgodność manifestu z artefaktem. Bez weryfikacji ancestry
     wpisujesz „dostępność niepotwierdzona", nigdy PASS.
   - Brak deployu albo odczyt niepotwierdzający nowej pary NIE blokuje
     `Ready for tests` (po autoryzacji, wg dotychczasowego procesu) — ale
     komentarz mówi wprost, że retest jest zablokowany do wdrożenia.
     Automatycznego deployu nie dodajesz ani nie domagasz się uprawnień do niego.
   - Wersje FE/BE są niezależne i mogą się różnić — tester porównuje
     wymagania osobno, per strona.
   - Linia QA Sphere wymienia wyłącznie przypadki potwierdzone przez
     `qas.py verify` w pkt 3, nie zawartość pliku podglądu. W tekście
     odkładanym do raportu bramy (Faza 5) zostaje placeholderem, bo
     przypadki powstają dopiero po bramie.

6. **Stan PBI / Buga → "Ready for tests"** (Bug techniczny: `Done`, patrz
   pkt 2). Przed zapisem zweryfikuj dokładną
   nazwę stanu dla typu work itemu (`Task`, `Product Backlog Item` i `Bug`
   mogą się różnić) przez `mcp__azure-devops__wit_work_item`
   `action: get_type`, żeby nie trafić błędem API na literówkę w nazwie stanu.
7. **Przypisanie PBI / Buga** (`System.AssignedTo`) na testera — **Piotr
   Tuński**, `Piotr.Tunski@DTCode.pl` (Bug techniczny: `kontakt@DTCode.pl`,
   patrz pkt 2).
8. Przed zapisem stanu i przypisania odczytaj aktualny stan, przypisanie
   (`System.AssignedTo`) i `rev` każdego elementu. Zmiany 2, 6 i 7 rób przez
   `mcp__azure-devops__wit_work_item_write`, `action: update_batch`, jednym
   wywołaniem na wszystkie PBI/taski naraz, gdzie to możliwe. Pierwszą
   operacją zmiany każdego elementu jest `test` na `/rev` z odczytaną
   rewizją. Gdy test nie przejdzie, odczytaj element ponownie i oceń, czy
   przejście jest nadal potrzebne — tester mógł już zamknąć element po
   wdrożeniu. **Zweryfikuj przez zwróconą treść odpowiedzi API** —
   deklaracja sukcesu nie jest dowodem, dopiero zwrócony stan pola jest.
9. **Komunikat końcowy** zaczyna się od `**[Krok N/N]** Domknięcie —
   zrobione · zostało: 0`; plik kroków ma wszystkie kroki `zrobione`.
   Przed jego wysłaniem usuń katalogi robocze zadania
   (`Remove-Item -Recurse -Force D:\projects\DTCode\_robocze\<numer>-*`,
   sekcja „Pliki pracy”) — wyniki są w repo, ADO, QA Sphere i rejestrze
   routingu. Zostawiasz tylko katalog niedokończonego zestawu QA Sphere
   (Krok 7 skilla) i podajesz jego ścieżkę w komunikacie.
   Zawiera wynik pkt 3: projekt i folder QA Sphere, wynik przeglądu
   (zostaje / zaktualizowane / `[Removed]`) i liczbę nowych przypadków z `seq`
   i linkami — albo powód pominięcia — oraz listę adresów przypadków
   oznaczonych `[Removed]` — do usunięcia w UI, jeśli mają zniknąć
   z rejestru.
10. **Raport zużycia tokenów — ostatnia rzecz w komunikacie końcowym.**
    Uruchom `python $env:USERPROFILE\.claude\bin\token-report.py report --task <numer>`
    i wklej obie tabele bez zmian (per silnik → per model → sumy; szczegóły
    per rola/brief) wraz ze stopką. Raport liczy z zapisów na dysku
    (transkrypty Claude'a, rollouty Codexa, sesje muse) — nie szacuj, nie
    pytaj o `/usage`. Ostrzeżenia `⚠` z raportu przepisz dosłownie. Sumy
    pokazują kolumny cache osobno: surowa suma jest w większości odczytem
    cache'u i bez podziału nic nie mówi o koszcie.
