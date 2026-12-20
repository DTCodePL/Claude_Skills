# Harness agentów do kodu — stan na 20 grudnia 2026

Daty pochodzą ze stron artykułów i wydań lub z cytowanej rewizji badania. Wszystkie omówienia są parafrazami. Pomiary dostawców oznaczam jako oficjalne.

## Najważniejsze wnioski

1. **Utrzymuj krótkie instrukcje startowe.** Claude zaleca mniej niż 200 linii. [oficjalne, brak daty][a1]
2. **Sprawdź, co dociera.** Codex ma domyślnie 32 KiB na instrukcje projektu, Antigravity 24 000 bajtów na regułę. [oficjalne, brak daty][o1] · [oficjalne, brak daty][g2]
3. **Mierz koszt i wynik.** Pliki w jednym badaniu zwiększyły koszt o ponad 20%, w innym zmniejszyły czas o 28,64%. [badanie, 29.09.2026][r1] · [badanie, 30.03.2026][r2]
4. **Procedury ładuj na żądanie.** Osobno testuj wykrywanie skilla i jego wynik. [oficjalne, brak daty][s1] · [oficjalne, brak daty][s2] · [oficjalne, brak daty][s3]
5. **Deleguj dla równoległości, izolacji lub niezależnej kontroli.** Prostą specjalizację może zapewnić skill. [oficjalne, 22.10.2026][a9]
6. **Porównaj z mocnym agentem solo.** W ProgramBench zespoły kosztowały 3–7× więcej. [badanie, 12.10.2026][r7]
7. **Twarde bramki realizuj w hooku lub CI.** Sprawdź ich zachowanie przy awarii. [oficjalne, brak daty][a3] · [oficjalne, 11.02.2026][o4]
8. **Dbaj o kontekst przez cały przebieg.** Pobieraj fragmenty i zapisuj decyzje potrzebne po wznowieniu. [oficjalne, 29.09.2025][a6]
9. **Sprawdź oba kierunki review.** W badaniu Claude poprawiał szkice Codexa, a Codex pogarszał szkice Claude’a. [badanie, 22.07.2026][r8]
10. **Po zmianie modelu przetestuj uproszczenia.** Claude Code skrócił prompt systemowy Opus 5 i Fable 5 o ponad 80% bez mierzalnej straty w swoich evalach kodowania. [oficjalne, 08.12.2026][a10]

## 1. Pliki instrukcji

- **Claude Code.** Na starcie instrukcje zarządzane, `~/.claude/CLAUDE.md` oraz pliki projektu i przodków katalogu startowego. Kolejność od szerszego zakresu do węższego, treść się kumuluje. `CLAUDE.local.md` dochodzi na końcu danego poziomu. Pliki niżej dołączają przy pracy w podkatalogu, reguły `.claude/rules/` z `paths:` przy dopasowaniu. Reguły bez zakresu i importy `@path` ładują się z plikiem nadrzędnym. Import względny liczy się od pliku importującego, do czterech przejść. Zewnętrzny import może wymagać zgody. Zachowaj komendy, pułapki i obowiązujące konwencje. Procedury przenieś do skilli. [oficjalne, brak daty][a1] · [oficjalne, 18.06.2026][a5]
- **Rozmiar Claude.** Cel to mniej niż 200 linii, pomijanie pliku `CLAUDE.md` powyżej 4 MiB. Przy oknie 200K `/status` ostrzega od 40 000 znaków na plik startowy lub przy nadmiernej sumie. Dla plików doczytywanych 40 000 znaków przy 200K to limit treści na plik, przy 1M limit to 200 000 znaków dla Opus/Sonnet 4.6 i 150 000 dla późniejszych modeli. Ponad limit agent dostaje początek z odsyłaczem. [oficjalne, brak daty][a1]
- **Claude i `AGENTS.md`.** Domyślnie od v2.1.277 odczytuje `AGENTS.md`, gdy w katalogu roboczym i wyżej brak projektowego `CLAUDE.md`, `.claude/CLAUDE.md` i `CLAUDE.local.md`. Globalny plik użytkownika tego nie blokuje. `claude-md-and-agents-md` łączy oba i deduplikuje import/symlink. Hook drukujący wspólny plik może dodać kopię. W niektórych sesjach przed v2.1.281 wymagano importu. [oficjalne, 18.09.2026][ac] · [oficjalne, brak daty][a1]
- **Codex.** Raz na start wybiera globalny plik z `CODEX_HOME` i po jednym pliku na poziom od korzenia projektu do katalogu roboczego. Kolejność wyboru w projekcie to `AGENTS.override.md`, `AGENTS.md`, skonfigurowane nazwy rezerwowe. Projektowy `project_doc_max_bytes` domyślnie ma 32 KiB łącznie. Loader przycina ostatni plik do pozostałego budżetu, pomija dalsze. Standard wskazuje bliższy plik. Nie znalazłem automatycznych importów w przewodniku Codexa. [oficjalne, brak daty][o1] · [oficjalne, brak daty][o2] · [oficjalne, brak daty][o3]
- **Gemini CLI.** `~/.gemini/GEMINI.md`, workspace i przodkowie, potem instrukcje odkrywane przy dostępie do pliku aż do zaufanego korzenia. Klient wysyła połączoną treść z każdym promptem. `@file.md` importuje ścieżki względne i bezwzględne. `context.fileName` zmienia nazwy, `/memory show` pokazuje wynik, `/memory reload` go odświeża. Nie znalazłem w tym przewodniku limitu bajtów ani zalecenia linii. [oficjalne, aktualizacja 18.06.2026][g1]
- **Antigravity CLI.** Czyta reguły globalne m.in. z `~/.gemini/` i `~/.gemini/config/`, projektowe `AGENTS.md`, `GEMINI.md`, `.agents/rules/*.md` od katalogu startowego do korzenia repozytorium. Łączy treść. Referencja wyklucza odkrywanie poniżej workspace przy zwykłym dostępie do plików, choć przewodnik migracji ogólnie mówi o identycznych regułach obu CLI. Tnie plik do 24 000 bajtów po dołączeniach `@[etykieta](ścieżka)`. Zapis `@plik` wskazuje ścieżkę bez wklejania treści. Powyżej 20 000 tokenów sumy reguł globalnych i `always_on` największe treści zastępuje odsyłaczami. [oficjalne, brak daty][g2] · [oficjalne, brak daty][g3]
- **Badania.** Gloaguen i in., v3, na SWE-bench Lite i CTXbench nie wykazali istotnej poprawy skuteczności, koszt inferencji wzrósł średnio o ponad 20%. Ogólne opisy repozytorium nie pomagały. Lulla i in., v2, na 124 PR-ach w 10 repozytoriach uzyskali 28,64% krótszą medianę czasu i 16,58% mniej tokenów wyjściowych przy porównywalnym ukończeniu pracy. [badanie, 29.09.2026][r1] · [badanie, 30.03.2026][r2]

## 2. Skille

- **Ładowanie.** Metadane (~100 tokenów) na starcie, treść po aktywacji, materiały przy konkretnym kroku. Przenośna specyfikacja wymaga `name` (do 64 znaków) i `description` (do 1024). Zaleca poniżej 500 linii i 5000 tokenów treści. `scripts/`, `references/`, `assets/` to konwencje. Linkuj bezpośrednio, opisz kiedy doczytać plik, zwracaj ze skryptu krótki weryfikowalny wynik. [oficjalne, 16.10.2025][a7] · [oficjalne, brak daty][s1]
- **Claude Code.** Zacznij opis od celu i konkretnych próśb, dodaj granice pokrewnych procedur. `description` i `when_to_use` mają razem domyślnie 1536 znaków na wpis w katalogu. Budżet listy skaluje się do 1% okna, przy przepełnieniu od najrzadziej używanych wypadają opisy, nazwy zostają. Sprawdź `/context`, `/doctor`, `/skill-doctor`, `name-only` i ręczne wyzwalanie z `disable-model-invocation`. Nie znalazłem jednolitego twardego limitu bajtów treści skilla. Po kompakcji wraca do 5000 tokenów na ostatnią aktywację i 25 000 łącznie, od najnowszych. `skills:` w subagencie wstępnie ładuje pełne treści do 32 nazw, a `context: fork` w skillu pozwala uruchomić zadanie w osobnym kontekście. [oficjalne, brak daty][a2] · [oficjalne, brak daty][a4]
- **Testy.** Mierz trafienia i fałszywe aktywacje, następnie na tych samych zadaniach porównaj jakość, koszt i czas ze skillem i bez. SkillsBench v4 uzyskał 33,9% → 50,5% na 87 zadaniach i 18 konfiguracjach. Lepiej wypadały pakiety do trzech modułów. RELAI na 15 poprawkach uzyskał mniej rozwiązań gotowych do scalenia w 18 z 24 par popularny skill–agent. Badano inne typy instrukcji i zadania. [oficjalne, brak daty][s2] · [oficjalne, brak daty][s3] · [badanie, 14.06.2026][r5] · [praktyk, 17.12.2026][p1]
- **Wybór.** Stała konwencja → instrukcja, lokalna → reguła ścieżkowa, procedura → skill, izolowana praca → subagent, obowiązkowa kontrola → hook/CI, dostęp do zewnętrznych systemów → MCP. MCP może dostarczyć narzędzie i skill uczący jego użycia. [oficjalne, 18.06.2026][a5] · [oficjalne, 09.10.2025][b3] · [oficjalne, 18.12.2026][am]

## 3. Subagenci i układy wieloagentowe

- **Brief i izolacja.** Zwykły subagent ma świeże okno, własny prompt i brief. Może przejąć instrukcje projektu/użytkownika i skille. Wbudowane role mogą je pomijać, własne mają `omitClaudeMd`. Fork może dziedziczyć historię. Definicja może określić model, effort, narzędzia i uprawnienia. Brief przekazuje cel, wejścia i rewizję, odpowiedzialność, limity, kryterium zakończenia i format odpowiedzi z dowodem. Rodzic dostaje wynik, więc nazwij oczekiwane pliki, testy i niewiadome. [oficjalne, brak daty][a4] · [oficjalne, 13.06.2025][a8] · [oficjalne, brak daty][o6]
- **Równoległość i koszt.** Równolegle prowadź niezależne rozpoznanie lub rozłączne zmiany z właścicielami obszarów i osobnymi kopiami roboczymi. Gdy kroki współdzielą stan, sprawdź jedną pętlę ze skillami. Anthropic zaobserwował kolizje pracy i kaskady błędnych informacji. W Research z 2025 wynik układu względem Opus 4 solo wzrósł o 90,2%. Około 4× tokenów dla agentów i 15× dla multi-agentów odnoszą się do zwykłych interakcji czatowych. W ProgramBench zespoły kosztowały 3–7× względem solo. Delegowanie planowania utrzymało wynik pełnej delegacji za połowę jej kosztu w jednym porównaniu. Tani planiści pomagali, tani implementatorzy pogarszali wynik. [oficjalne, 13.06.2025][a8] · [oficjalne, 22.10.2026][a9] · [oficjalne, 09.12.2026][a11] · [badanie, 12.10.2026][r7]
- **Długa praca.** Inicjalizator tworzy listę funkcji z kryteriami i dziennik postępu. Kolejna sesja odczytuje stan, sprawdza działanie, wykonuje mały ukończalny krok i zapisuje dowód oraz następny krok. [oficjalne, 26.11.2025][a12]

## 4. Hooki i egzekwowanie deterministyczne

- **Przed wykonaniem.** Uprawnienia i izolacja ograniczają proces, `PreToolUse` może zablokować wywołanie na podstawie ścieżki lub danych. `exit 2` blokuje tylko na obsługiwanych zdarzeniach. Przetestuj odmowę, timeout, brak skryptu, błąd formatu i osobny proces CLI. Formuła w instrukcji sama nie blokuje działania. [oficjalne, brak daty][a3] · [oficjalne, 18.06.2026][a5] · [oficjalne, brak daty][o7]
- **Po wykonaniu.** Formatowanie, walidacja briefu, kompilacja, test lub kontrola zależności powinny mieć powtarzalny skrypt. `PostToolUse` reaguje po operacji. `Stop`/`SubagentStop` mogą wymusić kontynuację. Ogranicz ponowienia, zwróć krótki błąd i log, w CI egzekwuj przekrojowe bramki. Hook `prompt`/`agent` odpala zdarzenie deterministycznie, wynik ocenia model. [oficjalne, brak daty][a3] · [oficjalne, 16.12.2026][a14] · [oficjalne, 11.02.2026][o4]

## 5. Context engineering

- **Budżet.** Mierz stałe instrukcje i katalogi, historię, wyniki narzędzi i rezerwę na zakończenie. IFScale uzyskał najwyżej 68% przy 500 syntetycznych instrukcjach. W NoLiMa przy 32K tokenów 11 z 13 modeli spadło poniżej połowy własnego wyniku krótkiego kontekstu. [oficjalne, 29.09.2025][a6] · [badanie, 15.07.2025][r6] · [badanie, 09.07.2025][r4]
- **Pobieranie i czyszczenie.** Udostępniaj ścieżki i symbole, dociągaj fragmenty. Messages API może usuwać stare wyniki narzędzi po progu, z opcją usunięcia też ich wejść. Mierz tokeny przed i po. Memory tool może zachować szczegóły. W preprincie o harnessie, przy oknie 20 480 tokenów, skracanie wyników wraz z reakcją na utknięcie dało 43 → 72 pełnych rozwiązań na 169 zadaniach SWE-bench Verified. [oficjalne, 29.09.2025][a6] · [oficjalne, brak daty][ap2] · [oficjalne, brak daty][ap3] · [badanie, 26.08.2026][r11]
- **Kompakcja i pamięć.** Testuj, czy po streszczeniu pozostają cel, decyzje, blokady i dowody. Claude Code wczytuje ponownie instrukcje projektu, reguły ścieżkowe ładuje na żądanie. Auto memory ładuje do 200 linii lub 25 KB indeksu `MEMORY.md`, co nastąpi pierwsze. API obsługuje kompakcję po progu lub na żądanie, warianty zachowania ostatnich tur i pracy w tle. Długotrwałe notatki powinny wskazywać źródło, datę i warunki unieważnienia. [oficjalne, brak daty][a1] · [oficjalne, brak daty][a15] · [oficjalne, brak daty][ap1] · [oficjalne, 06.11.2026][a16]

## 6. Wiele modeli i dostawców

- **Routing.** Mierz model, klienta, effort i koszty poprawek. Grudniowy preprint pokazuje, że dokładanie kandydatów przy stałej liczbie prób może pogorszyć routing. Losuj część tras, by zmierzyć wynik zwykle pomijanych modeli. [badanie, 16.12.2026][r13] · [oficjalne, 17.12.2026][a17]
- **Review.** W 116 zadaniach LiveCodeBench recenzent widział opis i szkic, bez uruchamiania testów. GPT‑5.5 miał 71,6% solo, 84,5% z recenzentem GPT‑5.5, 89,7% z Opus 4.7. Opus miał 91,4% solo i po autorecenzji, 82,8% po review Codexa. Sam Opus był też w tej próbie tańszy i szybszy niż Codex → Opus. Mierz na własnym kodzie trafność uwag oraz wynik patcha. Eksperyment Adversarial Review wskazuje wartość sprawdzania konkretnych zarzutów i ryzyko niepopartej dowodami zgody. [badanie, 22.07.2026][r8] · [badanie, 16.08.2026][r9]
- **Stronniczość.** GPT‑4 preferował własne odpowiedzi w ocenie tekstu, w badaniu powiązano to ze znajomym stylem. W review kodu sprawdź wpływ rodziny na własnych danych. Użyj świeżego kontekstu, tej samej rubryki, ukrycia autora, losowej kolejności patchy i niezależnej weryfikacji testem lub przez człowieka. [badanie, 21.06.2025][r14] · [badanie, 22.07.2026][r8] · [oficjalne, 09.01.2026][a18]

## 7. Jak oceniać harness

1. **Zbiór zadań.** Próbki FE/BE, poprawki i zadania wieloplikowe, długie sesje, przypadki wymagające określonej reguły. Określ oczekiwany stan kodu i testy, odłóż próbkę poza strojenie. [oficjalne, 09.01.2026][a18] · [oficjalne, 17.12.2026][a17]
2. **Próba A/B.** Ta sama rewizja, model, uprawnienia i środowisko. Zmieniaj jedną rzecz, powtarzaj w losowej kolejności, raportuj liczebność i rozrzut. Osobno pełny i skrócony plik, skill aktywny i wyłączony, solo i delegacja, review każdej fali i końcowe. Zmierz wrażliwość na infrastrukturę oraz zmianę modelu. [oficjalne, 09.01.2026][a18] · [oficjalne, 05.02.2026][a19] · [badanie, 12.10.2026][r7]
3. **Metryki.** Gotowość do scalenia, naruszenia, testy, koszt na przyjętą zmianę, tokeny/cache, czas, ponowienia i trafność uwag. W rozbieżnych transkryptach sprawdź odczyt reguły, aktywację skilla, rewizję i przebieg hooka. [oficjalne, 09.01.2026][a18] · [badanie, 06.11.2026][r3]
4. **Claude Code.** `/doctor` diagnozuje konfigurację i koszt listy skilli, `/doctor prompt-audit` od v2.1.283 szuka starych i sprzecznych instrukcji. `/claude-api harness-audit` ocenia kod własnej pętli. `/context` pokazuje zużycie, `/context all` pliki, `/memory` pamięć, `/tasks` faktyczny model i effort subagenta, `/insights` tworzy lokalny raport HTML z niedawnych sesji. [oficjalne, brak daty][a20] · [oficjalne, brak daty][a15] · [oficjalne, brak daty][a4] · [oficjalne, 08.12.2026][a10]

## 8. Co się zmieniło w 2026

| Data | Zmiana i znaczenie |
|---|---|
| 26.01 i 11.02.2026 | Anthropic przeniósł utrzymywane best practices z wpisu 18.04.2025 do dokumentacji. OpenAI opisał krótki `AGENTS.md` oraz architekturę egzekwowaną mechanicznie. [oficjalne, 18.04.2025, aktualizacja 26.01.2026][a22] · [oficjalne, 11.02.2026][o4] |
| 18.06.2026 | Gemini CLI zakończył obsługę logowań konsumenckich Gemini Code Assist, w tym Google AI Pro i Ultra. Migracja do Antigravity wymaga sprawdzenia ścieżek skilli i odkrywania reguł. [oficjalne, 19.05.2026][g4] · [oficjalne, brak daty][g3] · [oficjalne, aktualizacja 05.12.2026][g5] |
| 06.07 i 12.08.2026 | Claude Code v2.1.202 przywrócił szybki `/review`, wieloagentowe review kieruje do `/code-review`. Dodał doradczy rozmiar dynamicznego workflow i atrybuty OTel przebiegu. Google dodał Custom Agents. [oficjalne, 06.07.2026][ac] · [oficjalne, 12.08.2026][g6] |
| 11 i 18.09.2026 | OpenAI dla GPT-6 Astra zaleca odchudzanie opisów i rezygnację z obowiązku czytania kompletu dokumentacji przed każdą zmianą. Claude Code v2.1.277 zaczął natywnie odkrywać `AGENTS.md`, w tym trybie hook drukujący plik może dublować treść. [oficjalne, 11.09.2026][o9] · [oficjalne, 18.09.2026][ac] · [oficjalne, brak daty][a1] |
| 22.10.2026 | Claude Platform opisał konsolidację routerów, planerów i agentów domenowych w jedną pętlę ze skillami. Porównaj z Research z 2025, gdzie niezależne gałęzie uzasadniały delegację. [oficjalne, 22.10.2026][a9] · [oficjalne, 13.06.2025][a8] |
| 12.11 i 03.12.2026 | Claude Code v2.1.323 wprowadził eksperymentalny Code Mode do składania wywołań narzędzi w JS. v2.1.335 dodał audyt harnessu przez `/claude-api`. [oficjalne, 12.11 i 03.12.2026][ac] |
| 08 i 16.12.2026 | Anthropic opisał przeniesienie ewaluatora pośrednich etapów (Opus 4.5) na odbiór końcowy (Opus 4.6) oraz usuwanie sztywnych instrukcji rozumowania, przypomnień i powtórek. Grudniowy poradnik Claude Code kładzie nacisk na środowisko, test końcowy w hooku i review według ryzyka. [oficjalne, 08.12.2026][a10] · [oficjalne, 16.12.2026][a14] |
| 15–18.12.2026 | Codex CLI 0.178.0 uzupełnił `exec --json` o zdarzenia narzędzi, hooków i subagentów. Claude Code 2.1.353 udostępnił skille z MCP w GA, domyślnie na Pro/Max/Ultra. Antigravity dodał Gemini Helium jako wykonawcę Orchestratora przy cięższym modelu planującym. [oficjalne, 15.12.2026][oc] · [oficjalne, 18.12.2026][am] · [oficjalne, 18.12.2026][g7] |

W API Anthropic zaleca kompakcję serwerową. `compaction_control` jest deprecated w SDK TypeScript/Ruby, z Pythona usunięto je w 1.0. Kompakcja na żądanie używa m.in. nagłówka `compact-2026-09-04`. [oficjalne, brak daty][ap1] · [oficjalne, brak daty][ap2]

## Implikacje dla opisanego układu

- [ ] **Co widzi Opus przy starcie i po kompakcji?** Sprawdź faktyczną obecność reguł, niezależnie od tego, kiedy plik odczytano. [oficjalne, brak daty][a1]
- [ ] **Co musi pozostać w globalnym pliku?** Zasada minimum na starcie przemawia za pobieraniem tabel i decyzji dopiero przy wyborze trasy. [oficjalne, 29.09.2025][a6]
- [ ] **Czy końcówki standardu FE/BE docierają?** Porównaj rzeczywisty łańcuch z limitem Codexa i limitem na plik w Antigravity. [oficjalne, brak daty][o1] · [oficjalne, brak daty][g2]
- [ ] **Czy Claude ładuje oba pliki zgodnie z zamiarem?** Zweryfikuj ustawienie i ewentualne duplikaty w `/memory` i `/context all`. [oficjalne, brak daty][a1]
- [ ] **Czy agent dostaje regułę właściwego katalogu?** Mechanika odkrywania lokalnych reguł zależy od klienta i katalogu startowego. [oficjalne, brak daty][a1] · [oficjalne, brak daty][g2]
- [ ] **Czy treść długiego skilla jest osiągalna po kompakcji?** Instrukcje potrzebne na start trzymaj krótko, szczegóły kieruj do plików. [oficjalne, brak daty][s1] · [oficjalne, brak daty][a2]
- [ ] **Czy opisy rozróżniają polskie prośby?** Testuj pominięcia i zbędne aktywacje, kontroluj budżet listy. [oficjalne, brak daty][s2] · [oficjalne, brak daty][a2]
- [ ] **Które role potrzebują izolacji lub równoległości?** Gdy wartość daje sama procedura, sprawdź wariant ze skillem. [oficjalne, 22.10.2026][a9]
- [ ] **Czy modele i effort zgadzają się z profilem?** Zapisuj parametry faktycznego wykonania z dziedziczeniem i nadpisaniami. [oficjalne, brak daty][a4]
- [ ] **Czy brief wystarczy bez historii?** Przekaż rewizję, odpowiedzialność, warunek stopu i dowód wykonania. [oficjalne, 13.06.2025][a8]
- [ ] **Czy hooki obejmują zewnętrzne CLI i błędy skryptów?** Zweryfikuj egzekwowanie także w CI i przy awarii. [oficjalne, brak daty][a3] · [oficjalne, brak daty][o7]
- [ ] **Czy prace równoległe mają rozłączną odpowiedzialność?** Wyznacz właściciela kontraktu i kolejność integracji. [oficjalne, 09.12.2026][a11]
- [ ] **Ile daje review każdej fali?** Porównaj odbiór końcowy, osobną sesję w tej samej rodzinie i oba kierunki krzyżowe. [badanie, 22.07.2026][r8] · [oficjalne, 16.12.2026][a14]
- [ ] **Czy rejestr briefów pokazuje alternatywne trasy?** Sparuj próby tych samych zadań, wlicz nieudane realizacje. [badanie, 16.12.2026][r13] · [oficjalne, 09.01.2026][a18]
- [ ] **Czy da się wznowić pracę z artefaktów?** Zapisz stan, dowód z testów i najbliższy krok poza historią czatu. [oficjalne, 26.11.2025][a12]
- [ ] **Kto usuwa stare reguły?** Po zmianie modelu porównaj jakość i koszt przed i po uproszczeniu. [oficjalne, 08.12.2026][a10] · [badanie, 06.11.2026][r3]

## Źródła

Przejrzałem widoczny indeks Engineering za 2025 i 2026 oraz listę claude.dev. `claude.com/blog` przekierował do Claude Resources. W odczycie widziałem pierwszą partię i listy kategorii, bez pełnego archiwum rocznego. Dalsza paginacja i sitemap były niedostępne w narzędziu, a bezpośrednia próba HTTP zakończyła się błędem uwierzytelnienia transportu. Starsze wpisy sprawdziłem przez wyszukiwanie domenowe z zakresami dat. Dla Engineering przy rozbieżności indeksu z datą w artykule użyłem pola „Published” z artykułu. [oficjalne, brak daty][b1] · [oficjalne, brak daty][b2] · [oficjalne, brak daty][b4]

„Tak” dotyczy tekstu głównego. „Nie” oznacza odczyt wybranych sekcji, wpisów wydania lub abstraktu. Daty z gwiazdką to aktualizacje lub rewizje. Otwarte, nieużyte wyniki wyszukiwania nie wchodzą do tabeli.

| Adres | Tytuł | Data | Rodzaj | Całość? |
|---|---|---|---|---|
| [URL][b1] | Engineering | brak daty | [oficjalne] | nie, indeks |
| [URL][b2] | Claude Resources · Articles | brak daty | [oficjalne] | nie, częściowa lista |
| [URL][b4] | claude.dev Blog | brak daty | [oficjalne] | nie, indeks |
| [URL][a1] | How Claude remembers your project | brak daty | [oficjalne] | nie |
| [URL][a2] | Extend Claude with skills | brak daty | [oficjalne] | nie |
| [URL][a3] | Hooks reference | brak daty | [oficjalne] | nie |
| [URL][a4] | Create custom subagents | brak daty | [oficjalne] | nie |
| [URL][a5] | Steering Claude Code | 18.06.2026 | [oficjalne] | nie |
| [URL][a6] | Effective context engineering for AI agents | 29.09.2025 | [oficjalne] | nie |
| [URL][a7] | Equipping agents for the real world with Agent Skills | 16.10.2025 | [oficjalne] | nie |
| [URL][a8] | How we built our multi-agent research system | 13.06.2025 | [oficjalne] | nie |
| [URL][a9] | Building agents: When to fold subagents into your main agent loop | 22.10.2026 | [oficjalne] | nie |
| [URL][a10] | Unhobbling agent harnesses | 08.12.2026 | [oficjalne] | nie |
| [URL][a11] | The political economy of multi-agent governance | 09.12.2026 | [oficjalne] | nie |
| [URL][a12] | Effective harnesses for long-running agents | 26.11.2025 | [oficjalne] | nie |
| [URL][a14] | Rethinking Claude Code best practices | 16.12.2026 | [oficjalne] | nie |
| [URL][a15] | Explore the context window | brak daty | [oficjalne] | nie |
| [URL][a16] | The components of agent memory | 06.11.2026 | [oficjalne] | nie |
| [URL][a17] | How to evaluate new models: four best practices from six teams | 17.12.2026 | [oficjalne] | nie |
| [URL][a18] | Demystifying evals for AI agents | 09.01.2026 | [oficjalne] | nie |
| [URL][a19] | Quantifying infrastructure noise in agentic coding evals | 05.02.2026 | [oficjalne] | nie |
| [URL][a20] | Commands | brak daty | [oficjalne] | nie |
| [URL][a22] | Claude Code: Best practices for agentic coding | 18.04.2025; 26.01.2026* | [oficjalne] | nie |
| [URL][ac] | Claude Code changelog | daty wydań w §8 | [oficjalne] | nie |
| [URL][am] | Skills from MCP servers are now generally available | 18.12.2026 | [oficjalne] | tak |
| [URL][b3] | Customize Claude Code with plugins | 09.10.2025 | [oficjalne] | nie |
| [URL][ap1] | Compaction overview | brak daty | [oficjalne] | nie |
| [URL][ap2] | Context editing | brak daty | [oficjalne] | nie |
| [URL][ap3] | Memory tool | brak daty | [oficjalne] | nie |
| [URL][s1] | Agent Skills specification | brak daty | [oficjalne] | nie |
| [URL][s2] | Optimizing skill descriptions | brak daty | [oficjalne] | nie |
| [URL][s3] | Evaluating skill output quality | brak daty | [oficjalne] | nie |
| [URL][o1] | Custom instructions with AGENTS.md | brak daty | [oficjalne] | nie |
| [URL][o2] | AGENTS.md | brak daty | [oficjalne] | nie |
| [URL][o3] | Codex, `agents_md.rs` | brak daty | [oficjalne] | nie |
| [URL][o4] | Harness engineering: leveraging Codex in an agent-first world | 11.02.2026 | [oficjalne] | nie |
| [URL][o6] | Subagents | brak daty | [oficjalne] | nie |
| [URL][o7] | Hooks | brak daty | [oficjalne] | nie |
| [URL][o9] | Rethinking skills and prompts for GPT-6 Astra | 11.09.2026 | [oficjalne] | tak |
| [URL][oc] | ChatGPT & Codex changelog | 15.12.2026, 0.178.0 | [oficjalne] | nie |
| [URL][g1] | Provide context with GEMINI.md files | 18.06.2026* | [oficjalne] | tak |
| [URL][g2] | Rules · Google Antigravity | brak daty | [oficjalne] | nie |
| [URL][g3] | Migration · Antigravity CLI | brak daty | [oficjalne] | nie |
| [URL][g4] | An important update: Transitioning Gemini CLI to Antigravity CLI | 19.05.2026 | [oficjalne] | nie |
| [URL][g5] | Gemini Code Assist consumer accounts | 05.12.2026* | [oficjalne] | tak |
| [URL][g6] | Introducing custom agents | 12.08.2026 | [oficjalne] | nie |
| [URL][g7] | Gemini Helium in Google Antigravity | 18.12.2026 | [oficjalne] | tak |
| [URL][r1] | Evaluating AGENTS.md: Are Repository-Level Context Files Helpful for Coding Agents? | 29.09.2026* | [badanie] | nie |
| [URL][r2] | On the Impact of AGENTS.md Files on the Efficiency of AI Coding Agents | 30.03.2026* | [badanie] | nie |
| [URL][r3] | When Instruction Files Go Stale | 06.11.2026 | [badanie] | nie |
| [URL][r4] | NoLiMa: Long-Context Evaluation Beyond Literal Matching | 09.07.2025* | [badanie] | nie |
| [URL][r5] | SkillsBench | 14.06.2026* | [badanie] | nie |
| [URL][r6] | How Many Instructions Can LLMs Follow at Once? | 15.07.2025 | [badanie] | nie |
| [URL][r7] | Scaling Inference-Time Compute with Teams of Coding Agents | 12.10.2026 | [badanie] | nie |
| [URL][r8] | Cross-Model LLM Code Review: Should you use Claude to review Codex or vice versa? | 22.07.2026 | [badanie] | nie |
| [URL][r9] | Adversarial Review: Structured Disagreement for Grounded Agentic Code Review | 16.08.2026 | [badanie] | nie |
| [URL][r11] | Same Model, Different Harness: Different Coding-Agent Results | 26.08.2026 | [badanie] | nie |
| [URL][r13] | Why LLM Routing Is Hard | 16.12.2026 | [badanie] | nie |
| [URL][r14] | Self-Preference Bias in LLM-as-a-Judge | 21.06.2025* | [badanie] | nie |
| [URL][p1] | 1.2M GitHub stars, 6 skills: most made Claude Code, Codex and Antigravity worse | 17.12.2026 | [praktyk] | nie |

## Co uważasz za błędne w tym briefie?

- „Czytany w każdej turze” opisuje ekspozycję w kontekście tylko w przybliżeniu. Claude dokumentuje odczyt na starcie i ponowne ładowanie przy kompakcji. Nie zakładałem odczytu z dysku w każdej turze ani konkretnej konfiguracji zespołu. [oficjalne, brak daty][a1]
- Bajty pliku nie wyznaczają uniwersalnej granicy. Istnieją osobne zalecenia objętości i limity ładowania. [oficjalne, brak daty][a1] · [oficjalne, brak daty][o1] · [oficjalne, brak daty][g2]
- Inna rodzina recenzenta nie gwarantuje lepszego wyniku. Na wynik wpływają kierunek i konkretna para. Gemini CLI i Antigravity także wymagają oddzielnego porównania zachowania. [badanie, 22.07.2026][r8] · [oficjalne, brak daty][g2] · [oficjalne, aktualizacja 05.12.2026][g5]

[a1]: https://code.claude.com/docs/en/memory
[a2]: https://code.claude.com/docs/en/skills
[a3]: https://code.claude.com/docs/en/hooks
[a4]: https://code.claude.com/docs/en/sub-agents
[a5]: https://claude.com/resources/articles/steering-claude-code-skills-hooks-rules-subagents-and-more
[a6]: https://www.anthropic.com/research/effective-context-engineering-for-ai-agents
[a7]: https://www.anthropic.com/research/equipping-agents-for-the-real-world-with-agent-skills
[a8]: https://www.anthropic.com/research/multi-agent-research-system
[a9]: https://claude.com/resources/articles/building-agents-when-to-fold-subagents-into-your-main-agent-loop
[a10]: https://claude.dev/blog/unhobbling-agent-harnesses/
[a11]: https://www.anthropic.com/research/multi-agent-governance
[a12]: https://www.anthropic.com/research/effective-harnesses-for-long-running-agents
[a14]: https://claude.dev/blog/rethinking-claude-code-best-practices/
[a15]: https://code.claude.com/docs/en/context-window
[a16]: https://www.anthropic.com/research/components-of-agent-memory
[a17]: https://claude.com/resources/articles/how-teams-evaluate-new-models
[a18]: https://www.anthropic.com/research/demystifying-evals-for-ai-agents
[a19]: https://www.anthropic.com/research/infrastructure-noise
[a20]: https://code.claude.com/docs/en/commands
[a22]: https://www.anthropic.com/research/claude-code-best-practices
[ac]: https://code.claude.com/docs/en/changelog
[am]: https://claude.com/changelog/skills-from-mcp-servers-are-generally-available
[ap1]: https://platform.claude.com/docs/en/build-with-claude/compaction
[ap2]: https://platform.claude.com/docs/en/build-with-claude/context-editing
[ap3]: https://platform.claude.com/docs/en/agents-and-tools/tool-use/memory-tool
[b1]: https://www.anthropic.com/engineering
[b2]: https://claude.com/resources/articles
[b3]: https://claude.com/resources/articles/claude-code-plugins
[b4]: https://claude.dev/
[s1]: https://agentskills.io/specification
[s2]: https://agentskills.io/skill-creation/optimizing-descriptions
[s3]: https://agentskills.io/skill-creation/evaluating-skills
[o1]: https://learn.chatgpt.com/docs/agent-configuration/agents-md
[o2]: https://agents.md/
[o3]: https://github.com/openai/codex/blob/main/codex-rs/core/src/agents_md.rs
[o4]: https://openai.com/index/harness-engineering/
[o6]: https://learn.chatgpt.com/docs/agent-configuration/subagents
[o7]: https://learn.chatgpt.com/docs/hooks
[o9]: https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra
[oc]: https://learn.chatgpt.com/docs/changelog
[g1]: https://geminicli.com/docs/cli/gemini-md/
[g2]: https://antigravity.google/docs/rules/
[g3]: https://antigravity.google/docs/cli/gcli-migration/
[g4]: https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/
[g5]: https://developers.google.com/gemini-code-assist/docs/deprecations/code-assist-individuals
[g6]: https://antigravity.google/blog/introducing-custom-agents/
[g7]: https://antigravity.google/blog/gemini-helium-in-google-antigravity/
[r1]: https://arxiv.org/html/2602.11988v3
[r2]: https://arxiv.org/html/2601.20404v2
[r3]: https://arxiv.org/abs/2611.09802
[r4]: https://arxiv.org/abs/2502.05167v3
[r5]: https://arxiv.org/abs/2602.12670v4
[r6]: https://arxiv.org/abs/2507.11538
[r7]: https://arxiv.org/abs/2610.17471
[r8]: https://arxiv.org/html/2607.21656v1
[r9]: https://arxiv.org/abs/2608.18167
[r11]: https://arxiv.org/abs/2608.26218
[r13]: https://arxiv.org/abs/2612.26120
[r14]: https://arxiv.org/abs/2410.21819v2
[p1]: https://relai.ai/blog/1-2m-github-stars-6-skills-most-made-claude-code-codex-and-antigravity-worse
