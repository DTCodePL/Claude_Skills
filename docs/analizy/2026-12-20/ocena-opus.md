# Ocena Opusa — analiza instrukcji przez Neon, Astrę i Wondera + research harnessu (2026-12-20)

## Przebiegi

| Linia | Para | Tryb | Czas | Wynik |
|---|---|---|---|---|
| Gemini (konto A) | `gemini-4-neon-high` | odczyt | 315 s | 18 znalezisk (9 × P1), raport ucięty w konsoli o 7 linii planu |
| Codex | `gpt-6.3-astra` `high` (wybór właściciela zamiast Sola) | odczyt | 426 s | 25 znalezisk (17 × P1), sprawdzała też kod (`Program.cs`, `package.json`, `worker-run.ps1`, `fala-odbior.py`) |
| Muse | `muse-wonder-full-1.0-contributor` `max` | odczyt, host Windows | 207 s | 22 znaleziska (5 × P1); Wonder 8/10 w tygodniu |
| Codex | `gpt-6.2-sol` `high` | research, zapis 1 pliku | 898 s | 60 źródeł, `research/raport-harness.md` |

Pula Codexa po Astrze i Solu: okno 5 h 40 %, tydzień 6 % (przed: 0 % / 0 %). Weryfikacja: 2 × `zwiadowca` (Haiku) na ok. 40 twierdzeniach + `web-fetch` na 3 kluczowych liczbach researchu (wszystkie potwierdzone u źródła).

## Porównanie modeli

| | Wonder Full `max` | Neon `high` | Astra `high` |
|---|---|---|---|
| P1 potwierdzone / zgłoszone | 4 / 5 (1 obalone) | 8 / 9 (1 przesadzone) | 15 / 17 (2 częściowo, 0 obalonych) |
| Unikalne potwierdzone | ~3 (alias `opus`, `mechanik` bez zdania raportu, koordynator bez `omitClaudeMd`) | ~7 (nazwy narzędzi MCP w Fix, 5-cyfrowe skrypty, Carbon/G4 w fazach, scratchpad w QAS, architekt Gemini bez zakazu high-stakes, skill KzK globalnie, Haiku 4.5) | ~11 (seedy demo, `var` w przykładzie BE, brak „punktów” w high-stakes, push Buga, sprzątanie `_robocze`, tester łata, `dotnet test` Opusa w fali, Carbon vs Gemini, research na B, audytor naprawia, loader z ruchomego `main`) |
| Rozmiary plików | ±3 %, ale fałszywie „poprawił” brief (54 374 B; faktycznie 52 871 B) | zaniżone o ~20 % (FE `AGENTS.md` ~34 500 wobec 43 880 B) | dokładne |
| Błędy | P1 „Finishing FE każe wykonawcy…” — obalone (`AGENTS.md:315` zwalnia wykonawcę fali) | „recenzja zastępcza zablokowana przez `brief-hook`” — przesadzone (regex `/pliki? niezmiennika/i` łapie frazę w dowolnym miejscu promptu; realna luka: brak agenta Opusa tylko do odczytu) | brak obalonych |
| Zgodność z researchem | dobra synteza („jedno źródło + odsyłacze”) | dobra (ładowanie na żądanie, krótkie opisy) | najbliżej: pomiar po zmianie (`/doctor`, testy wyboru skilla), rejestr pokrycia reguł, generowane kopie |

**Werdykt:** 1. Astra — najgłębsza i jedyna weryfikowała twierdzenia w kodzie; 2. Neon — szeroki zasięg, dobre P1, słabe liczby (bez powłoki); 3. Wonder — najszybszy i najzwięźlejszy, najmniej nowych defektów, dwa błędy faktów. Wszystkie trzy zgodne co do kierunku: globalny `CLAUDE.md` za duży, monolity skilli, za długie opisy, duplikaty reguł, `fix-devops-bug-zebrani` do wycofania. Pewność oceny: średnia (jeden przebieg na model, bez powtórzeń).

Wobec analizy Opusa z 19.12 (wyniesienie routingu z `AGENTS.md`, skrót „Project Facts”): ta runda znalazła głównie defekty treści w skillach, agentach i pamięci, których tamta nie obejmowała.

## Znaleziska po weryfikacji

Kto: W = Wonder, N = Neon, A = Astra, R = research. ✔ potwierdzone, ◐ częściowo, ✖ obalone.

### Sprzeczności i błędne fakty (P1)

| # | Znalezisko | Kto | Werdykt i dowód | Zmiana |
|---|---|---|---|---|
| K1 | `fix-devops-bug-zebrani` przestarzały i z tym samym wyzwalaczem co `implement-ado-feature-zebrani` | W N A | ✔ `FIX:49` „repozytorium jest puste”, `:66` tylko `jan211.mikrus.xyz`, `:108` `Script{NNNNN}` (pliki mają 6 cyfr), `:120` `wit_get_work_item` (MCP ma `wit_work_item`) | wycofać loader; dowód BEFORE/AFTER przenieść do `faza-3-etap.md` |
| K2 | PIN sprzedawcy 6 cyfr w skillu ADO | W N | ✔ `ADO:261` „6-cyfrowym”; prawda = 4 (`format-pinu-personelu.md` zatwierdzony, `PIN_LENGTH = 4`, `StaffPinConstants.Length = 4`, `CHECK` w bazie) | poprawić skill ADO |
| K3 | „punkty” wypadły z listy high-stakes skilla Zebrani | A | ✔ `ZEB/SKILL.md:90` „naliczanie pieczątek i nagród” wobec `AGENTS.md:42` „stamps, points and rewards” | dopisać |
| K4 | Seedy `950000+` „only in Development” | A | ✔ `ZebraniBE/AGENTS.md:245` wobec `Program.cs:122` (`|| demoDataEnabled`) | „Development albo `DemoData:Enabled` (PRE), nigdy prod” |
| K5 | Przykład BE z `var` przy zakazie `var` | A | ✔ `ZebraniBE/AGENTS.md:109` wobec `:279` | jawny typ w przykładzie |
| K6 | Zakaz `async`/`Promise` wobec `submit(form, async () => …)` | N A | ✔ `ZebraniFE/AGENTS.md:81` wobec `:112`; kod używa callbacków zwracających `Promise` bez `async` | wyjątek dla granicy API Signal Forms |
| K7 | Zakaz haseł w fazie 6 wobec szablonu QAS | N A | ✔ `faza-6-domkniecie.md:76` wobec `QAS:189`; **decyzja właściciela 20.12: hasła demo PRE dozwolone** | poprawić `faza-6` (hasła kont demo wolno) |
| K8 | `MEMORY.md` przeczy regule 2 | N W A | ✔ `czerwony-zuzyj-reszte-tygodnia.md` (05.11: `[konieczny]` → `wykonawca-opus` do 100 %) wobec reguły 2 (Wonder Full `max` albo czeka); „Codex normalnie do 30.11” wygasło | decyzja właściciela, potem jedno źródło |
| K9 | Tester może sam łatać | A | ✔ `tester.md:40-41` wobec `faza-3-etap.md:114` | STOP, gdy brief każe łatać |
| K10 | Audytor a11y „naprawia, jeśli brief kazał” | A | ✔ `audytor-a11y.md:60` wobec macierzy („audyt, nie implementacja”) | usunąć sekcję „Zmiany” |
| K11 | Opus/C2 zawsze puszcza `dotnet build/test` w BE | A | ✔ `wykonawca-opus.md:50`, `wykonawca-sonnet-xhigh.md:52` wobec `AGENTS.md:25` | pole briefu „jedyny wykonawca BE: tak/nie” |
| K12 | Sprzątanie `_robocze\<numer>-*` usuwa też katalog, który ma zostać | A | ✔ `faza-6:198` wobec `:201` | usuwać po liście katalogów sesji |
| K13 | Szablon researchu Gemini każe szukać w sieci, a B nie ma WWW | A | ✔ `EW:790` wobec `EW:743` | osobny szablon B (pliki w `_robocze`) |
| K14 | Carbon czyta „cały diff”, ale „nie recenzuje pracy Gemini” | A | ✔ reguła 13 (`CLAUDE.md:289`) | decyzja właściciela |
| K15 | Fazy 2 i 4b pomijają Carbon, G4 i recenzję zastępczą | N | ✔ `faza-2-fale.md:67` „Wonder Full `max`” na sztywno; brak w `faza-4b` | odesłać do reguły 13 |
| K16 | Push Buga: „numer PBI” wobec „numer buga spełnia” | A | ✔ `.claude/CLAUDE.md:70` wobec `FIX:61`; praktyka: commity `(Bug #…)` | „numer work itemu (PBI albo Bug)” |
| K17 | `external-workers` nieaktualny | N A W | ✔ `EW:511` `gemini-3.8-flash-high` wobec `WR:758` `gemini-helium-low`; `WMA:24` host Muse `windows` wobec `WR:211` `wsl` | poprawić |
| K18 | QAS: payloady w scratchpadzie wobec „poza scratchpadem” | N | ✔ `QAS:449` wobec `QAS:152` | ścieżka `_robocze` |
| K19 | Skill ADO: auto-aktualizacja `cp`, „puste ZebraniBE”, „Sprint 1 (bieżąca)” | W N | ✔ `ADO:44`, `:205`, `:71` | usunąć auto-aktualizację, odczyt bieżącej iteracji |
| K20 | Antigravity sam wczytuje `AGENTS.md` jako regułę `always_on` i tnie ją po 24 000 B | R | ✔ u źródła (antigravity.google/docs/rules); FE `AGENTS.md` = 43 880 B; `EW` twierdzi, że się nie ładuje (sonda 23.09, starsza wersja) | sonda na `agy` 1.5.16 |

### Koszt kontekstu i struktura (P2)

| # | Znalezisko | Kto | Werdykt | Zmiana |
|---|---|---|---|---|
| K21 | Globalny `CLAUDE.md` 52 871 B / 51 010 znaków | W N A R | ✔ Anthropic: cel < 200 linii, ostrzeżenie od 40 000 znaków na plik | API AA, pomiary, anegdoty, pełne protokoły prób → archiwum / karty prób; cel ~26–30 KB (W 38–40, A 26, N 20) |
| K22 | `external-workers` 65 KB i QAS 64 KB jako jeden plik | W N A R | ✔ specyfikacja Agent Skills: < 500 linii i < 5 000 tokenów treści | rdzeń + pliki per silnik / rola |
| K23 | Opisy skilli i agentów ~800–1 000 znaków, wyzwalacz na końcu | W N A R | ✔ lista skilli w tej sesji już ucina „…”; budżet 1 % okna, limit 1 536 znaków na wpis | 1–2 zdania, intencja i granica z sąsiadem na początku; KzK do repo KzK |
| K24 | `MEMORY.md` dubluje reguły, liczniki w nawiasach | N A W | ✔ | tylko indeksy |
| K25 | Te same reguły w 3–6 kopiach (lista high-stakes, kontrakt briefu z mylącym „this file”, Krok 0 agentów) | W N A | ✔ `mechanik.md` zgubił zdanie raportu; `WMA:56` „this file” | jedno źródło, kopie generowane + kontrola CI |
| K26 | `wykonawca`/`mechanik`: „typowo `lint:fix`, `format`” | W N | ◐ `AGENTS.md:315` zwalnia wykonawcę fali, ale prompt agenta podpowiada polecenia przepisujące repo | „sprawdzenia własnych plików z briefu” |
| K27 | Odbiór fali = „pełna lista Finishing” (`format` = `prettier --write .`) wobec `fala-odbior` (`format:check`) | A | ◐ | opisać odbiór poleceniem `fala-odbior` |
| K28 | `working-mode-architekt.md` bez zakazu high-stakes dla architekta na Gemini, ręczna kopia routingu | N A | ✔ | dopisać; docelowo generować |
| K29 | Loader procedury pobiera pliki z ruchomego `main`, błąd `curl` → `echo` i dalej | A | ✔ `ZEB/SKILL.md:56-62` | SHA raz, STOP przy błędzie |
| K30 | Koordynator porównuje cały wspólny katalog z listą jednego briefu | A | ◐ linia `koordynator-fali.md:65` jest; scenariusz niesprawdzony | bazowy stan sprzed fali |

### Drobne (P3)

`model: opus` jako alias (W) · `koordynator-fali` bez `omitClaudeMd` — świadomy wyjątek próby E3 (W) · „Haiku 4.5” w `faza-3` (N) · reguły Angulara w `rdzen.md` (N) · `zebrani-design` wymienia 5 layoutów, kod ma 3 shelle (N) · kontrakt wykonawcy w BE `AGENTS.md` podaje polecenia FE (W N).

## Co dodaje research (60 źródeł, `research/raport-harness.md`)

- `/doctor prompt-audit` (od 2.1.283) szuka nieaktualnych i sprzecznych instrukcji — uruchomić po zmianach i okresowo.
- Anthropic, 08.12.2026: po zmianie modelu usuwać sztywne instrukcje, przypomnienia i powtórki (Claude Code skrócił prompt systemowy o ponad 80 % bez straty w evalach).
- Anthropic, 22.10.2026: jedna pętla ze skillami zamiast osobnych agentów tam, gdzie nie daje to izolacji ani równoległości; zespoły agentów 3–7 × droższe (ProgramBench).
- Recenzja innej rodziny nie jest automatycznie lepsza: w jednym badaniu Claude poprawiał szkice Codexa, a Codex pogarszał szkice Claude'a. Mierzyć kierunek na własnych danych (rejestr routingu to umożliwia).
- Skille testować: trafność wywołania i wynik z / bez skilla (w jednym badaniu popularne skille pogorszyły wynik w 18 z 24 par).

## Decyzje właściciela

1. CZERWONY: obowiązuje pamięć z 05.11 (`[konieczny]` → `wykonawca-opus` do 100 %) czy reguła 2 (Wonder Full `max` albo czekanie)?
2. Wycofanie `fix-devops-bug-zebrani` (rekomendują wszystkie trzy modele).
3. Carbon a kod Gemini w funkcji high-stakes: Carbon czyta wszystko poza plikami Gemini (z raportem wyłączeń) czy Gemini nie pisze w takich funkcjach?
4. Reguła pushu: „numer work itemu (PBI albo Bug)” — zgodnie z dzisiejszą praktyką.
5. Cel diety globalnego `CLAUDE.md` (~28 KB) i podział `external-workers` / QAS.
