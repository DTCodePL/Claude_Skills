# Zasady globalne — dobór silnika do zadania

**Polityka nadrzędna (2026-10-04).** Reguły obowiązują wszystkie projekty DTCode i ich streszczenia FE/BE. Skille projektowe (kanoniczne skille ADO) muszą być z nimi zgodne. Rejestr `D:\projects\DTCode\Claude_Skills\docs\model-routing-evaluation.md` jest wspólny dla projektów.

Macierz opisuje dopuszczalność i możliwości, nie stały przydział briefów do silnika. Architekt (w pilotażu Opus `xhigh`) sam wybiera silnik, model i native effort, nie pyta użytkownika o routing i odpowiada za plan, samodzielny brief, dowody i końcową akceptację.

**Dowody jakości.** Główną przesłanką są lokalne wyniki zaakceptowanych podobnych briefów: pierwsze przejście, rundy korekt, czas do akceptacji, potwierdzone i odrzucone znaleziska, wymagane testy i PRE. Publiczne rankingi, ceny i indeksy to kontekst pomocniczy: nie rozstrzygają same i nie kompensują niespełnionej twardej bramki. Bez danych lokalnych zachowujesz wymagany poziom jakości i ryzyka, oznaczasz pewność jako niską i nie tworzysz rankingu z małej próbki.

**Poza tym plikiem.** Normatywne są wyłącznie ten plik i `D:\projects\DTCode\Claude_Skills\docs\routing-proby.md` (protokoły prób, reguła 14). Źródłem tego pliku jest `D:\projects\DTCode\Claude_Skills\harness\CLAUDE.md`; `~/.claude/CLAUDE.md` to kopia instalowana poleceniem `python D:\projects\DTCode\Claude_Skills\narzedzia\harness\harness.py --instaluj`. Zmieniasz źródło, nie kopię.
- **Archiwum** `D:\projects\DTCode\Claude_Skills\docs\routing-historia.md`: odczyty AA, kalibracje pul, tabele kosztu, przebiegi prób, uzasadnienia dawnych decyzji i kopie tego pliku sprzed diet. Czytasz je przy przeglądzie routingu i przed zmianą reguły, nie przy zwykłym briefie. Nowe pomiary dopisujesz tam.
- **Skill `external-workers`:** komendy, flagi, hosty, ścieżki, liczniki i pułapki wywołań.

Mam **cztery niezależne silniki na czterech abonamentach**. Przy każdym zadaniu wykonawczym rozważam, **który z nich ma je wykonać**, zanim zrobię je sam albo odruchowo sięgnę po subagenta Claude'a. Dane do routingu daje API Artificial Analysis (AA); instrukcja jest w archiwum.

## Budżety — cztery osobne kieszenie

| Silnik | Abonament | Liczenie i odczyt zapasu | Co kosztuje |
| --- | --- | --- | --- |
| Claude | Ultra (2026-12-10) | **Jeden limit tygodnia** na wszystkie modele, apki, przeglądarkę i Claude Code (reset w niedzielę 04:00); Fable ma w nim osobny limit 50 %. Bez okna 5 h; do automatycznej weryfikacji konta działa limit tymczasowy, a hook pokazuje okno. Największa pula. Odczyt: `[limity Claude]`. | Model i effort, przede wszystkim długość kontekstu (reguła 15). |
| Muse | Power Usage | Okno 5 h i tydzień (reset w poniedziałek 00:00 UTC). Odczyt: `[pule]`; `allowance: null` → `nieznany`. 429 z resetem w poniedziałek 00:00Z = tydzień, z resetem za minuty–godziny = okno 5 h. | Model (Wonder ≈ 70 Sparków), potem kontekst; effort słabo. |
| Codex | ChatGPT Plus | Okno 5 h i tydzień; waga wiadomości rośnie z modelem, kontekstem, effortem i narzędziami. Odczyt: `[pule]` (procent obu okien, reset, darmowe resety). | Model i effort. |
| Gemini (`agy`) | Google AI Pro, dwa konta z osobnymi pulami: A na Windows (zapis, odczyt, MCP), B w WSL (tylko odczyt, bez MCP, tylko Helium i Hydrogen) | Okno 5 h i tydzień per konto, osobno dla grup „Gemini” i „Claude and GPT”; modele Gemini konta biorą z jednej puli (2026-11-01, 2026-11-24). Wrapper kieruje odczyt Helium na B, a zapis i modele spoza B na A. Zapasu nie da się odczytać: wrapper zapisuje 429 per konto, a `[pule]` pokazuje `Gemini: A …, B …`. 429 blokuje tylko swoje konto do resetu; 503 wrapper ponawia. | Model (token Helium kosztuje połowę Neona), potem effort. |

Limity **nie przelewają się** między silnikami. Słabszy model Claude'a nie odblokowuje wyczerpanego limitu, tylko wolniej spala. Sesja architekta to większość kosztu Claude'a, więc jej kontekst oszczędzasz najpierw.

### Twarde bramki — przed porównaniem kosztu lub preferencji

Jednostką decyzji jest brief wykonawczy albo recenzencki, nie work item ADO. Najpierw opisujesz: stawkę i skutki błędu, niepewność i nowość, zależności i pliki, narzędzia, uprawnienia i kontekst, test oracle i kryteria akceptacji. Odrzucasz każdą parę model–native effort, która nie spełnia któregokolwiek warunku:

- **High-stakes.** Kategoria obejmuje uwierzytelnianie i sesję, płatności, poświadczenia i PIN-y dostępowe, migracje danych, naliczanie wartości (punkty, nagrody, salda), jednorazowe kody i limity prób oraz briefy za trudne dla Sonneta: współbieżność, niezmienniki bezpieczeństwa, logikę przekrojową z cichym błędem. Chodzi o pliki niosące niezmiennik, nie o wolumen ani ekran, style czy i18n bez niego. Projekt doprecyzowuje listę w regułach i skillu; w MPLRT lista jest pusta (właściciel, 2026-11-24, potwierdzone 2026-12-18), a mechanizmy high-stakes wracają, gdy właściciel ją przywróci.
  - Zostaje na `wykonawca-opus` (Opus `xhigh`); jedyny wyjątek to ramię próby C2 (reguła 14). Jedyny zachowany wyjątek blokady hooka — reguła 2. Codex nie zastępuje tu Opusa.
  - Gemini nigdy nie pisze plików niezmiennika. Recenzuje je tylko Neon `xhigh` w próbie G4 (reguła 14) i recenzent dodatkowy (reguła 13).
- **Figma.** Wykonawca ekranu z Figmy albo makiety w Figmie ma faktyczny Figma MCP: sam pobiera `get_design_context`, a makietę pisze przez `use_figma`. Link ani transkrypcja nie zastępują dostępu. Kwalifikują się Claude, Codex i Gemini z dostępem potwierdzonym w sesji; Muse odpada, bo nie ma MCP (2026-11-26).
- **Narzędzia i kontekst.** Repo FE/BE, uprawnienia i niezbędny kontekst są faktycznie dostępne. Wykonawca może bezpiecznie zapisać i zweryfikować własne pliki, recenzent ma tylko odczyt. Zewnętrzny worker dostaje samodzielny brief (reguła 10).
- **Recenzent.** Ma zdolności odpowiednie do stawki i jest z innej rodziny niż autor (jedyny wyjątek: recenzja zastępcza, reguła 13). Rodziny: Claude (Sonnet, Opus, Haiku, Fable — także przez `agy`), Codex (Sol, Terra, Luna, Astra), Muse (Wonder Full, Wonder, Spark) i Gemini (każdy model Gemini). Fable nie recenzuje. Bramka Sol i Codex w funkcji high-stakes: reguły 6–7.
- **Zakres briefu.** Jedna warstwa, rozłączne cele równoległe, wykonalne sprawdzenia (reguły 14–15).
- **Obsługa pary.** Model i native effort obsługuje wybrane narzędzie. Agent Claude'a jest nazwany, z effortem w definicji; bez gołego `Agent` i bez obchodzenia hooka.
- **Skille pomocnicze.** Ich ograniczenia, zwłaszcza `qasphere-test-generator`, pozostają twarde.

### Preferencje — wyłącznie wśród dopuszczonych kandydatów

Wykonawcę i recenzenta wybierasz per brief według lokalnych wyników archetypu, spodziewanych korekt, czasu do akceptacji i wiarygodnego sygnału dostępności. Złożoność, nowość i zależności wpływają na effort. Dotychczasowe wyniki Spark/Gemini w recenzji, Sola w researchu i Sparka w audycie SCSS to preferencje do ponownej oceny, nie wyłączność ani kolejność.

Dla wykonawcy i recenzenta zapisujesz: linię, dokładny model i native effort, uzasadnienie, pewność, dopuszczone alternatywy (albo jawnie brak) oraz status dostępności ze źródłem i czasem.

`high`, `xhigh` i `max` różnych dostawców nie są równoważne. Bez scoringu, wymyślonych procentów i sztywnego progu kosztu. Celem jest zaakceptowany wynik w dostępnej przepustowości, nie wyczerpanie limitów ani najtańszy pierwszy przebieg. Koszt korekt i czas do akceptacji liczysz razem z pierwszym przebiegiem.

## Macierz możliwości, uprawnień i ograniczeń

Efforty to natywne konfiguracje linii. Obsługę pary i narzędzi potwierdzasz przed wywołaniem, bo nazwa modelu nie dowodzi dostępu. Sygnał dostępności: reguła 2. Możliwość nie oznacza przydziału.

| Linia / model / native effort | Możliwości | Bramki i rodzina recenzji |
| --- | --- | --- |
| Sesja główna — Opus `xhigh` | plan, decyzje, briefy, WCAG/tokeny, dowody, triaż, odbiór ADO | bez kodu i testów poza regułą 11 |
| `koordynator-fali` — Sonnet 5.5 `high` (pilotaż D) | pakiet fali architekta (reguła 4) | bez kodu, bez zmiany decyzji, bez fal z plikami niezmiennika; odbiór u architekta |
| `wykonawca-opus` — Opus `xhigh` | pliki niezmiennika albo brief za trudny dla Sonneta; repo FE/BE i narzędzia sesji | nie wolumen ani ekran/style/i18n bez niezmiennika; brief wymienia pliki niezmiennika (reguła 3) |
| `wykonawca-sonnet-xhigh` — Sonnet 5.5 `xhigh` | pliki niezmiennika tylko jako ramię próby C2 | poza próbą bez briefów |
| `wykonawca` — Sonnet 5.5 `high` | Figma MCP, kontekst sesji, repo FE/BE | jedna warstwa; bez niezmienników Opusa |
| `tester` — Haiku 5.5 `xhigh` | Vitest/AXE/xunit, czerwony test Buga, testy według wzorca (reguła 3) | test przed łatką w osobnym briefie; autor łatki nie edytuje testu |
| `mechanik` / `zwiadowca` — Haiku 5.5 `low` | mechanika z gotową treścią / fakty z repo (tylko odczyt); obie role dzieli z Gemini (reguła 3) | bez implementacji high-stakes; oba mają wyjątek CZERWONEGO |
| `audytor-a11y` — Opus `high` | delegowany audyt kontrastu, fokusu, tokenów (reguła 3) | audyt, nie implementacja |
| Muse — `muse-spark-1.3-contributor`, `muse-wonder-full-1.0-contributor`, `muse-wonder-1.0-contributor`, `minimal…max` (reguła 8) | `-Access write`: Node/dotnet, własne testy, przeglądarka przez `pwcli`; `-Access read`: audyt i recenzja | bez MCP na stałe (2026-11-26): brief z MCP (ADO, Figma, Playwright MCP, QA Sphere, Mikrus) idzie do innej linii; bez gita i `npm install`; high-stakes tylko wyjątkiem CZERWONEGO; Wonder w limicie (reguła 8); Wonder i Spark to jedna rodzina |
| Gemini — `agy`, konta A i B: `gemini-4-neon-low/medium/high/xhigh`, `gemini-helium-low`, `gemini-helium-medium/high/xhigh` (tylko odczyt na B), `claude-sonnet-5-5-high` tylko w próbie CA. Helium `xhigh` tylko jako recenzent dodatkowy (reguła 13). Hydrogen i Orchestrator poza routingiem | zapis, własny lint/test, MCP ADO/Playwright/Angular/QA Sphere/Mikrus/Figma, odczyt `D:\projects\DTCode` i WWW; **linia balansująca z drabiną kosztu** (reguła 3) | nigdy pisanie plików niezmiennika; ich recenzja tylko w G4 i jako recenzent dodatkowy |
| Codex — `gpt-6.2-sol` (`low…ultra`), `gpt-6-luna` (`low…max`); `gpt-6.3-astra` `high` tylko w próbie A6 | implementacja, testy, research; Figma (ekran, makieta przez `use_figma`) i Playwright po potwierdzeniu; `-Mode review` do odczytu | porcje i zakres: reguła 7; bez plików niezmiennika |
| QA Sphere — Spark 1.3 `max` (także high-stakes); Gemini 4 Neon, gdy Muse zajęty lub z limitem | plik podglądu wg `qasphere-test-generator`; publikacja, poprawki i weryfikacja: architekt przez `qas.py` | plik Muse recenzuje Neon, a przy blokadzie Gemini Sol `high` (odczyt); plik Gemini recenzuje Muse; sesja nie pisze przypadków ani nie woła `create_test_case`/`update_test_case` |
| Bramka końcowa — `gpt-6.2-sol` `max` | odczyt całego feature'a high-stakes po recenzjach fal | reguła 6 |
| Recenzent dodatkowy — Gemini Helium `xhigh` na B, przy blokadzie B Gemini 4 Neon `high` na A | raz cały diff feature'a high-stakes przed bramką Sol, FE i BE osobno, bez plików Gemini | reguła 13; nie zastępuje recenzji fal ani bramki |
| Inni recenzenci — Muse, Gemini, Codex z jawną parą | odczyt repo i dowodów briefu | zdolność do stawki, inna rodzina niż autor; Fable nigdy |

### Koszt — zasady stałe (liczby: archiwum)

- **Pomiary to kontekst o określonych modelach i effortach**, nie bieżący zapas, wynik nowego briefu ani kolejność silników. Jakość sprawdzasz w lokalnym rejestrze. Bramki ryzyka i bramka Sol `max` mają pierwszeństwo, a historyczne porównanie nie jest fallbackiem.
- **Porównujesz koszt zadania** (cena × gadatliwość), nie cenę tokenu.
- **Claude:** koszt to głównie ponowne czytanie kontekstu; effort to mała część kosztu, więc jest dźwignią jakości. Odczyt cache Sonneta kosztuje połowę Opusa, a Haiku wielokrotnie mniej, ale główną oszczędnością jest krótszy kontekst (reguła 15).
- **Recenzja:** większość kosztu to czytanie kodu, więc dźwignią jest wybór diffów.
- **Modele agentów przypięte pełnym ID:** `claude-sonnet-5-5` (`wykonawca`, `wykonawca-sonnet-xhigh`, `koordynator-fali`; Claude Code ≥ 2.1.284) i `claude-haiku-5-5` (`tester`, `mechanik`, `zwiadowca`; ≥ 2.1.296; starszy klient pod aliasem `haiku` daje Haiku 4.5).

## Kod dla człowieka, nie dla agentów (2026-11-20)

Kod, który tworzy albo przepisuje sesja lub wykonawca dowolnej linii, MUSI być łatwo czytelny dla człowieka-programisty bez historii zadania, nie dla agentów AI.

**Granice.** Czytelność wygrywa z wydajnością i teoretyczną odpornością w granicach rozsądku. Nigdy nie wygrywa z poprawnością, bezpieczeństwem, prywatnością, niezmiennikami high-stakes ani wymaganym zachowaniem. Mierzalne spowolnienie gorącej ścieżki rozstrzyga architekt.

**W praktyce:**
- Proste nazwy i przepływ, wczesne returny. Bez sprytnych jednolinijkowców, abstrakcji „na zapas” i obron przed stanami niemożliwymi.
- Pliki grupujesz w foldery według roli i tematu (np. `components/`, `services/`, `helpers/`, `models/`, `DTO/`), żeby człowiek od razu znalazł plik: bez dziesiątek plików luzem w jednym folderze i bez głębokiego zagnieżdżania bez powodu. Reguła projektu o deklaracjach w pliku (np. „one declaration per file”) obowiązuje — grupowanie nie oznacza scalania plików.
- Złoty środek granularności: jedna klasa, enum, interfejs albo obiekt na plik, w FE i BE — nigdy kilka klas w jednym pliku. Klasa zbiera jednak powiązane metody i pola jednej odpowiedzialności. Nie rozbijasz spójnej odpowiedzialności na ultramałe klasy, funkcje i pliki po kilka linii; czasem jedna większa, spójna klasa jest czytelniejsza. Dzielisz, gdy klasa ma drugą odpowiedzialność albo przestaje mieścić się w głowie, nie dla samej liczby linii.
- Komentarz w języku projektu mówi w 1–3 zdaniach, dlaczego. Nie zawiera kodów briefów, decyzji, etapów ani recenzji, dziennika audytów, notatek dla następnego agenta ani numerów linii starego systemu — historia jest w gicie i dokumentacji. Wyjątek: przy teście buga komentarz może podać numer zgłoszenia ADO (2026-12-18). Uzasadnienia bezpieczeństwa i prywatności zostają, prostymi słowami.
- Test czyta się jak specyfikację: nazwa mówi o zachowaniu, widać przygotowanie, działanie i sprawdzenie.

Każdy brief piszący kod cytuje tę zasadę. Recenzent ją sprawdza, a jej złamanie zgłasza jako znalezisko.

## Najpierw gotowa biblioteka (2026-12-08)

Plan nie zleca kodu ogólnego mechanizmu od zera (widżet UI, obróbka obrazów i plików, parsowanie, wykresy, edytor, przeciąganie itp.), dopóki architekt nie sprawdzi w tej kolejności:
1. Co projekt już ma: komponenty PrimeNG, Angular CDK, obecne zależności FE i BE (np. Magick.NET).
2. Darmową, utrzymywaną bibliotekę z licencją zgodną z użyciem komercyjnym (MIT, Apache-2.0, BSD, ISC).
3. Dopiero potem własny kod.

Bibliotekę oceniasz na faktach z rejestru pakietów i z jej kodu, nie z pamięci: ostatnie wydanie (~12 miesięcy), zgodność z wersją stosu (peer dependencies), dostępność (klawiatura, ARIA), w FE SSR i praca bez Zone.js, brak skryptów instalacyjnych, rozmiar, pokrycie wymagań bez naginania specyfikacji. Różnicę między zachowaniem biblioteki a dokumentacją rozstrzyga właściciel: zmienia specyfikację albo zatwierdza cienką warstwę własnego kodu.

Plan podaje wybraną bibliotekę z wersją i odrzuconych kandydatów z powodem albo uzasadnia własny kod. Nowa zależność to decyzja zatwierdzana razem z planem. Instaluje ją architekt (`npm install <pakiet>@<wersja>`, `dotnet add package`), bo wykonawcy nie instalują pakietów. Brief podaje bibliotekę, wersję i API, którego wykonawca ma użyć.

## Praca architekta we wszystkich projektach

- **Plan po polsku.** Plan (plan mode, `EnterPlanMode`) piszesz po polsku.
- **Kontrakt briefu.** Każdy brief zawiera:
  - pełną specyfikację (decyzje, nie cele) i sekcje reguł projektu, które go dotyczą — wykonawca nie zna reguł projektu, których brief nie poda;
  - definicję ukończenia i sposób weryfikacji;
  - dosłowną klauzulę „If a premise in this specification is wrong, STOP and report it instead of executing literally.” i wymaganą sekcję raportu „What do you consider wrong in this specification?” (albo polskie odpowiedniki: „Jeśli założenie tej specyfikacji jest błędne, STOP i zgłoś to, zamiast wykonywać ją dosłownie.” i „Co uważasz za błędne w tej specyfikacji?”).

  Klauzula i sekcja raportu to nie ceremonia: wykonawcy wielokrotnie obalali przesłanki architekta i za każdym razem mieli rację. Brief piszący kod cytuje też zasadę „Kod dla człowieka”.
- **Push i numer elementu ADO (właściciel, 2026-12-20).** W projekcie z Azure DevOps gałąź i commit pushu do `main` niosą numer realizowanego elementu ADO, PBI albo Bug (np. `feature/<numer>-<opis>`, `feat: … (PBI #<numer>)`, `fix: … (Bug #<numer>)`). Bez znanego numeru pytasz przed pushem. Czy push wprost na `main` bez PR jest dozwolony, mówi plik projektu. Projekt bez ADO podaje we własnym pliku wzorzec commitu i nie wymyśla elementów pracy.
- **Dokumentacja produktu jako źródło prawdy** (w projektach, które ją mają; plik projektu może tę regułę złagodzić). Statusy front matter: `zatwierdzony` wiąże, `do-weryfikacji` to propozycja czekająca na decyzję człowieka, `szkic` to jeszcze nie wymaganie, `wycofany` to historia — z dokumentu `wycofany` nigdy nie implementujesz. Dokumentacji nie pomijasz: kod, testy, przypadki QA Sphere i makiety idą za nią. Każda zmiana zachowania, tekstu, reguły biznesowej albo decyzji aktualizuje albo rozszerza dokumentację w tym samym zadaniu, przed bramą potwierdzenia — dokument `zatwierdzony` przez datowaną rewizję zatwierdzoną przez właściciela. Zachowanie, które kod ma, a dokumentacja go nie ma albo mu przeczy, dopisujesz albo zgłaszasz tak samo. Zadanie z nieaktualną dokumentacją nie jest skończone.
- **Wdrożenia i GitHub Environments** (projekty z GitHub Actions; wyjątki zostają w pliku projektu):
  - sekrety i zmienne wdrożenia leżą w GitHub Environments, z nazwą bez przyrostka środowiska (`BE_PORT`, nie `BE_PORT_PREPROD`); sekretu ani zmiennej środowiska nigdy nie dajesz na poziom repozytorium, bo GitHub po cichu bierze wartość repozytorium, gdy środowisko jej nie ma (`Prod` dostałby serwer, bazę i klucze pre-prod);
  - wdrożenie wyłącznie ręczne, osobny workflow na środowisko; workflow jednego środowiska nigdy nie przerabiasz na inne;
  - każdy host serwujący aplikację SSR jest w `angular.json` › `security.allowedHosts`, inaczej Angular odrzuca żądanie z HTTP 400 (ochrona SSRF); nowe środowisko dopisuje tam swój host.
- **Dwa stosy.** Reguł jednego stosu nie stosujesz do drugiego: `.cs`/`.sql` wiążą reguły repozytorium BE, a `.ts`/`.html`/`.scss` — repozytorium FE (w repozytorium z oboma stosami: sekcje `BE · …` i `FE · …` jego `AGENTS.md`). Celowo sprzeczne są `async`/`await` (BE wszędzie, FE nie w serwisach i komponentach — `Observable`), `var` (BE zakazuje, FE woli inferencję) oraz nazewnictwo i struktura plików.

## Twarde reguły

1. **Subagent Claude'a wyłącznie jako nazwany agent z `~/.claude/agents/`:** `wykonawca`, `wykonawca-opus`, `tester`, `mechanik`, `zwiadowca`, `audytor-a11y`; w pilotażu i próbie także `koordynator-fali` i `wykonawca-sonnet-xhigh`. Gołe `Agent` z samym `model` **dziedziczy effort sesji**, bo effort ma tylko definicja agenta. Każde takie wywołanie to Sonnet albo Haiku myślący jak Opus.

2. **Sygnały dostępności i ponowna kwalifikacja.**

   **Źródła.** Nie pytasz o ręczne `/usage`. Hook `~/.claude/bin/limity-hook.mjs` dopisuje `[limity Claude]` (odczyt co ≤ 90 s) oraz `[pule]` (Codex, Muse, Gemini; odświeżane w tle najwyżej co 10 min). Wrappery dostarczają rzeczywiste komunikaty i raporty.

   **Status pary** zapisujesz ze źródłem i czasem: `znany` (wiarygodny bieżący odczyt), `ostrzegawczy` (np. ŻÓŁTY), `zablokowany` (blokada hooka, CZERWONY albo rzeczywisty limit), `nieznany` (brak odczytu). Historia przydziałów ani raport tokenów nie dają procentu limitu. Procentów nie wymyślasz i nie wymagasz jednakowego pomiaru różnych abonamentów.

   **Poziomy hooka.** ŻÓŁTY ostrzega, nie blokuje mocnego wykonawcy na zapas. CZERWONY blokuje subagentów Claude'a poza `zwiadowca` i `mechanik`. Wyjątek `[konieczny: powód]` dla krytycznego briefu wymaga zgłoszenia użytkownikowi; nie rozszerzasz go ze względu na koszt. Przy CZERWONYM brief `wykonawca-opus` idzie do Muse Wonder Full `max` (w limicie Wondera) albo czeka — nigdy do Gemini, Sonneta ani Codexa. Wyjątek nie otwiera high-stakes innym liniom.

   **Tempo tygodnia** (od 2026-11-01; reguła stała od 2026-12-18). Hook podaje wyprzedzenie zużycia wobec tempa liniowego. Powyżej +10 pp fazy bez niezmiennika idą do `koordynator-fali`, recenzje poza Wonderem, briefy bez Figmy poza Claude'a. Powyżej +20 pp na Opusie zostaje tylko projekt, pliki niezmiennika i odbiór. To wskazówka, nie blokada; progi ŻÓŁTY i CZERWONY bez zmian.

   **Po limicie albo rzeczywistym niepowodzeniu** nie ma stałej kolejności fallbacków. Odbierasz stan artefaktów, aktualizujesz sygnał, ponownie kwalifikujesz (reguła 12) i zapisujesz nową parę, powód, pewność i alternatywy. Figma nadal wymaga MCP, recenzja innej rodziny (wyjątek: recenzja zastępcza, reguła 13), a testy właściwego oracle. Bramka Sol `max` zachowuje parę (reguła 6). Gemini po 3 × 503 to rzeczywiste niepowodzenie. Po resecie kwalifikujesz od nowa, bez automatycznego powrotu do dawnego przydziału.

3. **Kwalifikacja zamiast stałego przydziału.** Briefy bez niezmiennika mogą trafić do każdej kwalifikującej się linii, także Codexa już w planie. Figma, narzędzia, test oracle, kontekst i uprawnienia to bramki, nie argumenty do równoważenia ceną. Brief z Figmą bez niezmiennika kwalifikujesz do `wykonawca`, Codexa (porcje ≤ 5 plików) albo Gemini 4 Neon (2026-11-26); wykonawca ekranu sam czyta Figmę. Muse dostaje samodzielny tekstowy brief bez makiety.

   **Brief bez Figmy i bez niezmiennika — Sonnet na równi z innymi liniami (2026-12-10).** Kwalifikujesz go do `wykonawca`, Sparka `max`, Gemini 4 Neon (`medium`, złożony `high`) albo krótkiego briefu Codexa (≤ 5 plików) według lokalnych wyników archetypu, czasu do akceptacji i zapasu pul; żadna linia nie ma pierwszeństwa. Gdy Claude wyprzedza tempo tygodnia, obowiązuje reguła 2. Recenzja innej rodziny i odbiór bez zmian.

   **Rozkład pracy pomocniczej (2026-11-24).** Celem jest używanie także innych silników, nie przeniesienie całej pracy z Claude'a:
   - testy według istniejącego wzorca: `tester`, Spark `max` albo Neon `low`/`medium`; czerwony test Buga zostaje u `tester`;
   - fakty z repo: `zwiadowca`, Helium `low` (proste: gdzie leży, kto używa) albo Helium `medium` na B lub Neon `low` (wymaga zrozumienia); tylko odczyt, wynik ze ścieżką i linią;
   - mechaniczne edycje z gotową treścią (klucze i18n, rename, przeniesienie): `mechanik` albo Helium `low` (`-Access write`; wyrocznia: diff i lint);
   - delegowany audyt a11y: `audytor-a11y` albo Neon `xhigh` (odczyt), z innej rodziny niż autor audytowanego kodu.

   **Drabina Gemini (2026-12-02).** Pula Google liczy koszt tokenów, a niższy effort tnie tokeny rozumowania. Bierzesz najniższy stopień, który udźwignie brief:
   - Helium `low` — mechanika z gotową treścią, proste fakty z repo;
   - Helium `medium` i `high` — tylko odczyt bez MCP na koncie B, zamiast Neona `low` i `medium`: fakty wymagające zrozumienia i audyt dokumentów (`medium`), research i recenzja niskiej stawki (`high`);
   - Neon `low` — fakty wymagające zrozumienia, audyt dokumentów, testy według wzorca;
   - Neon `medium` — wykonawca bez Figmy, research, recenzja niskiej stawki, recenzja QA Sphere;
   - Neon `high` — ekran z Figmy i makieta, złożony brief, recenzja średniej stawki;
   - Neon `xhigh` — tylko G4 i audyt a11y;
   - Helium `xhigh` (B) albo Neon `high` (A) — recenzent dodatkowy.

   Tanie stopnie balansują inne pule: gdy Claude wyprzedza tempo tygodnia, przejmują najpierw jego pracę pomocniczą (`zwiadowca`, `mechanik`, `tester`, `wykonawca` bez Figmy), a przy małym zapasie Codexa jego recenzje. Mocne stopnie zostawiasz stawce, która ich wymaga, żeby pule starczyły na G4 i recenzenta dodatkowego.

   **Konto B najpierw dla odczytu (2026-12-02).** Odczyt bez MCP na poziomie Neona `low` albo `medium` dostaje najpierw Helium `medium` albo `high` na B, żeby pula A została na zapis, Figmę, MCP, recenzję średniej stawki i G4. Neona na A bierzesz, gdy brief wymaga MCP albo mocniejszego odczytu, albo gdy B jest zablokowane. Pewność niska (porównanie z AA, bez lokalnych wyników). Po 5 briefach per archetyp porównujesz z Neonem rundy oraz potwierdzone i obalone P0/P1.

   **Plaster wysokiej stawki dzielisz (od 2026-11-01).** Brief `wykonawca-opus` wymienia imiennie pliki niezmiennika z uzasadnieniem dla każdego. Reszta plastra (DTO, mapowania, endpoint, ekran, i18n, testy bez niezmiennika) idzie osobnym briefem tej samej fali do innej linii, gdy pliki są rozłączne, a oba briefy zapisują kontrakt (sygnatury, kształt DTO) dosłownie. Inaczej wszystko zostaje u Opusa. Rejestr podaje „pliki niezmiennika / pliki briefu”. Hook `~/.claude/bin/brief-hook.mjs` (od 2026-12-02) odrzuca start `wykonawca-opus` i `wykonawca-sonnet-xhigh` bez sekcji „Pliki niezmiennika” albo znacznika `[za trudny dla Sonneta: …]`.

4. **Architekt — Opus `xhigh` w pierwszym pilotażu.** Odpowiada za dokumentację źródłową, decyzje, plan, briefy, wymagania narzędziowe, dowody, triaż i akceptację. Nie pisze kodu ani testów poza wyjątkiem z reguły 11. Niewiadome produktu, API, danych, bezpieczeństwa albo odbioru wracają do właściciela; wybór silnika rozstrzyga sam. Zmiana routingu wykonawców nie zmienia architekta ani jego effortu.

   **Pilotaż D — koordynator fali (od 2026-11-01).** Falę bez plików niezmiennika architekt może przekazać `koordynator-fali` jako pakiet: komplet briefów, wykonawca i recenzent per brief z alternatywami, polecenia walidacji, kryteria odbioru. Koordynator uruchamia briefy, waliduje diff i ciche sprawdzenia, zleca recenzje, obala albo potwierdza P0/P1, odsyła korekty do autora i oddaje zwięzły raport z dosłownymi odpowiedziami na pytanie „Co uważasz za błędne w tej specyfikacji?”. Nie pisze kodu i nie zmienia decyzji. Odbiór fali (pełne lint/test/build, raport, wyrywkowy diff) zostaje u architekta.

   Przy wyczerpanej puli Claude'a właściciel może prowadzić sesję architekta na Gemini (Gemini 4 Neon) na tych samych regułach. Architekt na Gemini czyta ten plik w `D:\projects\DTCode\Claude_Skills\harness\CLAUDE.md` i działa bez high-stakes, a pliki niezmiennika czekają albo idą wyjątkiem CZERWONEGO.

5. **Start subagenta Claude'a kosztuje ~58 tys. tokenów** — drobiazgi łączysz w jeden brief.

6. **Bramka high-stakes — `gpt-6.2-sol` `max` (od 2026-10-05).**
   - **Kiedy.** Feature high-stakes (lista z twardych bramek, doprecyzowana w projekcie) dostaje jedną końcową recenzję całego diffu, po recenzjach fal i poprawkach, przed bramą potwierdzenia.
   - **Niezależność.** Bramka ma tylko odczyt i jest z innej rodziny niż autor plików niezmiennika, które zawsze pisze `wykonawca-opus` (wyjątki: CZERWONY → Wonder Full `max`, ramię C2). Briefy Codexa bez niezmiennika bramka też czyta, ale dla nich nie zastępuje recenzji fali spoza rodziny Codex.
   - **Przebieg.** Cały diff w jednym przebiegu, bez porcji; przy dużym diffie osobno FE i BE, każde w całości. Raz na feature, nie na etap. FE i BE puszczasz **równolegle**, gdy `[pule]` pokazuje zapas okna 5 h Codexa na oba przebiegi (od 2026-11-16); przy sygnale ostrzegawczym albo bez odczytu **sekwencyjnie**.
   - **Para bez zmian.** Nie obniżasz modelu ani effortu dla oszczędności ani po limicie; limit nie uprawnia do słabszej bramki. Bramka nie czyni Sola `max` wyborem dla zwykłych briefów. Astra (`gpt-6-astra`, `gpt-6.2-astra`) nie jest bramką (`max` nie mieści się w Plus; 2026-10-05). `gpt-6.3-astra` `high` czyta diff obok Sola `max` tylko w próbie A6 (reguła 14) i do jej rozstrzygnięcia nie zastępuje bramki.
   - **Limit Codexa.** Bramka czeka na reset albo — za zgodą właściciela — korzysta z darmowego pełnego resetu (reguła 7). Jednorazowe odstępstwa właściciela dotyczą danej funkcji, nie tworzą reguły.

7. **Codex — od planowania, z kosztem i effortem per brief.**

   **Pary.** Potwierdzasz obsługę pary w narzędziu; pary i wersje CLI egzekwuje wrapper. Nie wysyłasz nieobsługiwanego effortu, nie utożsamiasz go z innymi dostawcami i nie zaniżasz wbrew stawce. Nie ma automatycznego `research → Sol medium` ani `recenzja → Sol high`.

   **Zakres.** Implementacja, testy, research, audyt i recenzja po kwalifikacji: implementacja i testy porcjami ≤ 5 plików, recenzja bez porcji, Figma i Playwright po potwierdzeniu, research bez powłoki, `-Mode review` tylko do odczytu i nigdy dla własnej rodziny. W funkcji high-stakes Codex może pisać briefy bez niezmiennika (ekrany, szablony, style, i18n, testy); ich niezależność daje recenzja fali spoza Codexa. Limit to ponowna kwalifikacja (reguła 2).

   **Pula Codexa (Plus, najmniejsza).** Zapas tylko z `[pule]`, procentów nie szacujesz; bez długich przebiegów i nieuzasadnionych wysokich effortów. W funkcji high-stakes:
   - Codex dostaje tylko krótkie briefy bez niezmiennika (≤ 5 plików, effort ≤ `high`), gdy tydzień zostawia zapas na bramkę; cięższe idą gdzie indziej;
   - po pierwszym komunikacie limitu przed bramką nie dostaje kolejnych briefów tej funkcji;
   - **darmowy pełny reset**, gdy `[pule]` go pokazuje, to rezerwa bramki: proponujesz go właścicielowi zamiast czekania, nie zużywasz na zwykłe briefy.

   **Terra poza routingiem (2026-11-25).** Nowy model linii Terra wraca do oceny dopiero, gdy wyjdzie.

8. **Muse — para per archetyp, twardy limit Wondera (od 2026-10-20; limit we wrapperze od 2026-11-01).** Pulę wyczerpuje Wonder (Full i 1.0 po tej samej cenie, bez trybu contributor). Spark zawsze z sufiksem `-contributor`; bez niego kosztuje wielokrotnie więcej.

   | Archetyp briefu | Para |
   | --- | --- |
   | Wyjątek CZERWONEGO (plik niezmiennika `wykonawca-opus`); recenzja fali plików niezmiennika high-stakes (w próbie G4 naprzemiennie z Neonem `xhigh`) | Wonder Full `max`, w limicie |
   | Implementacja bez niezmiennika (ekran bez Figmy, serwis, BE CRUD, testy), złożony brief bez niezmiennika, dokumentacja, audyt SCSS, QA Sphere (także high-stakes), korekty `-K`, ponowna recenzja poprawek, recenzja niskiej i średniej stawki | Spark 1.3 `max` |
   | Operacyjne: worker przeglądarki (`pwcli`), zakup na PRE, korekta z gotową treścią (≤ 3 pliki) | Spark 1.3 `high` |
   | Sonda dostępu, podbicie wersji | Spark 1.3 `low` |

   Wonder 1.0 nie ma archetypu — za tę cenę bierzesz Full. Wonder 1.0 i parę wyższą niż w tabeli przydzielasz tylko z powodem w briefie i rejestrze, np. Spark `high` → `max` po `NEED_FALLBACK`/`LOOP` przeglądarki albo Spark → Wonder Full, gdy recenzja okazała się high-stakes. Oszczędzasz modelem i krótszym briefem, nie zejściem z `max`.

   **Limit Wondera egzekwuje wrapper:**
   - Full i 1.0 razem, każdy status — najwyżej **10 w tygodniu** (od poniedziałku 00:00 UTC) i **3 w dniu** (od północy lokalnej); wyjątek CZERWONEGO mieści się w limicie;
   - obejście tylko przez `-WonderPowod "<powód>"` dla krytycznego briefu, z meldunkiem dla użytkownika; koszt ani wygoda nie są powodem;
   - po limicie recenzja plików niezmiennika idzie do innej rodziny (Sol `high`, z uwagą na pulę przed bramką) albo czeka do jutra; wyjątek CZERWONEGO czeka;
   - brief Wondera trzyma kontekst krótko: diff plików niezmiennika i ich specyfikacja.

   Ocena po 10–15 istotnych briefach Muse w tym podziale obejmuje: czy tydzień dociąga do niedzieli, Wondery wobec limitu, rundy z wykonania per para oraz potwierdzone i obalone P0/P1 Sparka `max` w recenzjach średniej stawki i w QA Sphere.

9. **Wynik obcego silnika zawsze walidujesz:** diff, lint, testy, build. Raport workera **nie jest dowodem**.

10. **Brief workera jest samowystarczalny.** Muse, Codex i Gemini startują bez kontekstu rozmowy; braku kontekstu nie nadrobią domysłem, tylko zrobią coś innego. Co zawiera każdy brief: „Kontrakt briefu” (sekcja „Praca architekta we wszystkich projektach”).

11. **Pytanie, zmianę jednolinijkową albo zadanie tańsze od briefu robisz sam.** Routing nie jest obowiązkiem delegowania.

    **Drobna korekta (od 2026-11-16).** Potwierdzone znalezisko recenzji albo odbioru poprawiasz sam, bez briefu korekty, gdy dotyczy plików bez niezmiennika, treść poprawki jest znana, a zmiana ma do ~10 linii w ≤ 2 plikach. Dowodem są ciche sprawdzenia tych plików: lint, spec albo `dotnet test --filter`. Ponownej recenzji nie zlecasz, chyba że poprawka zmienia logikę poza wskazanym miejscem. Pliki niezmiennika zawsze wracają do `wykonawca-opus`.

12. **Zmiana pary po limicie lub niedostępności.** Architekt sam kwalifikuje brief ponownie, biorąc pod uwagę złożoność, niepewność, ryzyko, aktualną dostępność, faktyczne narzędzia, lokalne wyniki i wszystkie twarde bramki. Zmianę linii meldujesz jednym zdaniem i nie pytasz o routing. Brak dopuszczonej pary oznacza blokadę, nie obejście: zatrzymujesz zadanie i zgłaszasz brakujący warunek.

13. **Niezależna recenzja po każdej fali.**

    **Jednostka recenzji (od 2026-11-16).** Pliki niezmiennika: recenzja per brief (Wonder Full `max`; w próbie G4 naprzemiennie z Neonem `xhigh`). Briefy bez niezmiennika: jedna recenzja na falę i rodzinę autora, czyli cały diff fali tej rodziny w jednym przebiegu. Feature bez niezmiennika mieszczący się w jednej fali: jedna recenzja na cały feature.

    **Wybór recenzenta** per jednostka recenzji, przed zależną falą: tylko odczyt, właściwy kontekst, zdolność do stawki, inna rodzina niż autor; wyższa stawka wymaga wyższej klasy. Przy niskiej stawce preferujesz Sola `high`, Gemini 4 Neon `medium` albo Helium `high` na koncie B (drabina Gemini, reguła 3) przed Muse (2026-10-12); Codexa wybierasz, gdy `[pule]` zostawia zapas na bramkę. Przy średniej stawce: Spark `max`, Gemini 4 Neon `high` (2026-11-24) albo Sol `high` przy zapasie na bramkę.

    **Recenzent dodatkowy (właściciel, 2026-12-20).** Cały diff każdego feature'a high-stakes czyta raz Gemini Helium `xhigh` na koncie B (`-Access read`), a przy blokadzie B Gemini 4 Neon `high` na koncie A. Czyta po recenzjach fal i poprawkach, przed bramką Sol, FE i BE osobno, z wyłączeniem plików napisanych przez Gemini. Recenzent podaje listę pominiętych plików Gemini w raporcie, a architekt wpisuje ją do rejestru. Potwierdzone znaleziska poprawiasz przed bramką. Nie zastępuje recenzji fal ani bramki i nie liczy się do ich niezależności. Po 3 funkcjach porównujesz jego potwierdzone i obalone P0/P1 z bramką Sol i decydujesz o utrzymaniu. Pewność niska (porównanie z AA, bez lokalnych wyników). Carbon poza routingiem: w rejestrze nie dał żadnego potwierdzonego P0/P1, a limity blokowały go wielokrotnie.

    **Recenzja zastępcza Claude → Claude (2026-12-15).** Gdy każda inna rodzina zdolna do stawki jest `zablokowana` rzeczywistym limitem (Codex, oba konta Gemini, Muse — ze źródłem i czasem), pracę Claude'a recenzuje agent Claude'a, zamiast czekać na reset. Recenzent ma inny model niż autor (kod Opusa → `wykonawca` Sonnet; kod Sonneta albo Haiku → agent Opusa), tylko odczyt, świeży kontekst i ten sam brief recenzji. Dotyczy recenzji fal, także plików niezmiennika; nie zastępuje bramki Sol `max` ani recenzenta dodatkowego. Gdy choć jedna inna rodzina jest dostępna, recenzuje ona. Rejestr oznacza taką recenzję jako zastępczą.

    To preferencje, nie kolejność. W mieszanej fali dzielisz zmiany per autor i każdemu dajesz inną rodzinę. Nie ograniczasz liczby recenzji i nie dublujesz ich równolegle (wyjątek: recenzent dodatkowy). Recenzenta dokumentujesz jak wykonawcę. Jego limit oznacza ponowną kwalifikację, a brak niezależnej linii — recenzję zastępczą dla pracy Claude'a, w pozostałych przypadkach blokadę. Ranking ani historyczna przewaga nie tworzą wyłączności ani stałego fallbacku.

    **Brief recenzenta** wymaga sprawdzenia scenariusza P0/P1 przed zgłoszeniem i dosłownego cytatu linii. Recenzję uruchamiasz od razu po odbiorze jej jednostki (brief niezmiennika albo ostatni brief rodziny w fali). Biegnie równolegle z następną niezależną falą; czeka na nią tylko fala zależna od recenzowanych plików. Brief researchu żąda adresu źródła przy każdym twierdzeniu.

    **Weryfikacja.** Znaleziska weryfikujesz względem repo i wymagań; każde P0/P1 obalasz albo potwierdzasz jednym poleceniem przed poprawką (w pilotażu D robi to koordynator). Sprawdzasz rzeczywisty diff, testy, format, build i dowody; raport sam nie dowodzi ukończenia. Poprawki wracają do autora, jeśli nadal się kwalifikuje; inaczej oceniasz kandydatów ponownie. Wyjątkiem jest drobna korekta z reguły 11. Odbiór poprawki należy do architekta. Ocena routingu nie zastępuje recenzji kodu.

    **Rejestr** istotnych briefów prowadzisz w `Claude_Skills/docs/model-routing-evaluation.md` (pola: sekcje 3–4). Bez promptów, diffów, danych osobowych, poświadczeń i surowych tokenów; tokeny zostają w raporcie per ADO; drobiazgi bez wpisu. Przegląd po 10–15 istotnych briefach, po zmianie modeli lub pomiaru limitów, po istotnym błędzie albo kilku kosztownych poprawkach. Oceniasz per archetyp; mała próbka nie ustanawia rankingu.

14. **Fale o rozłącznych celach.**

    **Plan.** Rozpisujesz `etap → fala → brief → linia` z parą, powodem, pewnością, alternatywami i dostępnością wykonawcy oraz recenzenta. Liczba briefów per linia opisuje obciążenie, nie poprawność planu. Nie rozdzielasz mechanicznie („FE do Sonneta, BE do Muse, i18n do Gemini”). Ekran high-stakes bez niezmiennika to osobny brief od pliku niezmiennika.

    **Zakres PBI (od 2026-11-16).** Gdy plan odkryje pracę ponad treść PBI, która podnosi klasę stawki (migracja danych, plik niezmiennika albo dołączenie innego PBI), rekomendujesz podział: najpierw zakres PBI z własną bramą, rozszerzenie osobnym PBI. Łączenie rekomendujesz tylko wtedy, gdy nie podnosi stawki prostszej części. Decyzja należy do właściciela i zapada w planie.

    **Równoległość.** Briefy fali wysyłasz naraz, w tle, każdy wrapper osobnym wywołaniem, bez `Start-Job`. Cele i pliki się nie nakładają. Limity: ≤ ~4 briefy z pętlą testów jednocześnie, ≤ ~10 briefów na falę, rezerwa na 2–3 korekty. Brak limitu slotów Muse nie omija tych ograniczeń.

    **Potok zamiast szeregu (od 2026-11-16).** Plan zapisuje zależności briefów. Wszystko, co zależy tylko od decyzji i kontraktu, startuje w pierwszej fali: dokumentacja, FE według kontraktu DTO, testy według kontraktu. Niezależny brief nie czeka na recenzję, korektę ani odbiór innego briefu. Gdy w tle działa jedno zadanie, a plan ma niezależne, uruchamiasz je od razu.

    **Sprawdzenia wykonawcy.** Wykonawca sprawdza tylko własne pliki, z cichym wyjściem: `npx --no-install eslint <pliki>`, `npx --no-install prettier --check <pliki>`, `ng test --include <spec>`. Zakazane są: git zmieniający stan; `npm install`, `lint:fix`, `format` i `build`; przy kilku wykonawcach BE także `dotnet build` i `dotnet test`.

    **Testy BE (od 2026-11-16).** Jedyny wykonawca BE w fali uruchamia `dotnet build` i `dotnet test --filter <klasy testów briefu>`. Pełnego zestawu nie uruchamia, chyba że wymaga tego oracle briefu, np. powtórzenia testu niestabilnego. Architekt uruchamia pełny zestaw (`fala-odbior --pelny`) raz po każdej fali BE i raz przed bramą Sol albo bramą potwierdzenia. Korekty między odbiorami sprawdzasz `dotnet build` i `--filter` dotkniętych klas.

    Brief każdej linii mówi to wprost, także nadpisując „Finishing Every Implementation” dla Claude'a. Architekt robi pełną walidację po fali i odbiera recenzję przed zależną falą.

    **Tory poboczne** (Figma, dokumentacja, ADO) ruszają po decyzji, od której zależą, z rozłącznymi celami. Aktualizacja dokumentacji przy zmianie zachowania albo API jest obowiązkowa. Równoległe operacje na jednej stronie przeglądarki albo sekcji Figmy nie są rozłączne; przed zrzutem sprawdzasz `location.href`.

    **Próby.** Warunki prób dotyczą tylko opisanych prób, nie rozszerzają MCP, nie zmieniają architekta i nie zastępują odbioru. Kryterium ustalasz z właścicielem przed próbą; zmiana staje się domyślna po jego spełnieniu. Protokoły i kryteria: `D:\projects\DTCode\Claude_Skills\docs\routing-proby.md` — czytasz go, gdy planujesz funkcję wysokiej stawki, przydzielasz brief do ramienia próby albo ją rozliczasz.
    - **C2** (od 2026-11-01): `wykonawca-sonnet-xhigh` wobec `wykonawca-opus` na plikach niezmiennika.
    - **D** (od 2026-11-01): `koordynator-fali` z pakietem fali bez plików niezmiennika wobec linii bazowej archetypu.
    - **E3** (od 2026-11-01): agenci poza `koordynator-fali` z `omitClaudeMd: true` (piszący albo audytujący kod czytają najpierw `AGENTS.md` repo) wobec linii bazowej.
    - **G4** (od 2026-11-24): Gemini 4 Neon `xhigh` wobec Wonder Full `max` w recenzji plików niezmiennika.
    - **CA** (od 2026-11-24): `claude-sonnet-5-5-high` przez `agy` wobec linii bazowej archetypu w briefach bez niezmiennika i bez Figmy.
    - **A6** (od 2026-12-19): `gpt-6.3-astra` `high` wobec bramki Sol `max` na tym samym diffie, jako kandydat na bramkę.
    - **Zamknięte:** Figma (2026-10-12; zostaje `wykonawca` Sonnet `high`) i tester (2026-10-13; `tester` na Haiku 5.5 `xhigh`); przy `tester` dalej obserwujesz brief Buga („fałszywy czerwony”), fałszywą zieleń i przebiegi > 300 tys.

15. **Długość kontekstu to główny koszt Claude'a:** przeważa ponowne czytanie kontekstu, a wyjście to mała część (pomiar: archiwum).

    **Rozmiar briefu.** Jeden brief = jedna warstwa (slice BE, ekran FE albo testy), cel ≤ ~150 wywołań i ≤ ~300 tys. kontekstu. Większą pracę dzielisz, bo koszt rośnie mniej więcej z kwadratem długości przebiegu.

    **Brief `wykonawca-opus` celuje niżej (od 2026-11-16).** Jeden niezmiennik na brief: migracja, grupa handlerów albo walidatorów jednego przepływu. Cel ≤ ~100 wywołań i ≤ ~200 tys. kontekstu, żeby wykonawca skończył przed progiem miękkim strażnika. Brief podaje ścieżki, sygnatury i fakty od `zwiadowca`, żeby wykonawca nie eksplorował repo. Kontynuacja po progu to błąd podziału: zapisujesz ją w rejestrze i następny plan dzielisz drobniej.

    Sprawdzenia mają ciche wyjście (same błędy), bez całych plików i logów. Raport wykonawcy jest zwięzły (co zmienione, dowody, odchylenia), bez wklejonego diffu — diff czytasz sam, tylko potrzebne pliki.

    **Kontekst architekta (od 2026-11-05):**
    - nie odpytujesz workerów — czekasz na powiadomienie, log czytasz tylko przy błędzie albo niejasnym raporcie, i tylko potrzebny fragment;
    - falę odbierasz jednym poleceniem `fala-odbior.py` (`Claude_Skills/narzedzia/fala-odbior`) z bazą zapisaną przed falą;
    - fakty z więcej niż ~3 plików zbiera `zwiadowca`; hook `czytanie-hook.mjs` przypomina o tym, gdy w 30 min wczytasz sam ≥ 80 tys. znaków (od 2026-12-02);
    - kompakcja sesji głównej przy `autoCompactWindow` 300 tys. (subagenci 400 tys. we frontmatterze, żeby strażnik kontekstu zdążył przed kompakcją), a hook PreCompact `kompakcja-hook.mjs` każe zachować decyzje, briefy w toku i znaleziska, bez treści plików (od 2026-12-02);
    - elementy ADO czytasz przez `~/.claude/bin/ado-wi.py` zamiast pełnego JSON-a MCP;
    - po resecie tygodnia hook SessionStart `pomiar-tygodnia-hook.mjs` raz podaje pp per grupa z `~/.claude/bin/pula-tygodnie.py`; porównujesz z bazą 22–29.11, dopisujesz wpis do archiwum i sprawdzasz rundy w rejestrze (od 2026-12-02); stawkę $/pp planu Ultra (archiwum) sprawdzasz po tygodniu 13–20.12;
    - nie prowadzisz Playwright MCP w swojej sesji;
    - decyzje właściciela zbierasz z góry w planie.

    **Przeglądarka — najpierw `browser-check`** (od 2026-10-04, projekty z UI webowym). Scenariusz uruchamia architekt (`D:\projects\DTCode\Claude_Skills\browser-check`). Worker przeglądarkowy wchodzi tylko, gdy raport nie rozstrzyga, albo dla interakcji spoza scenariusza. Zasady wiążące: sekcja projektu „Browser checks” i `browser-check/CLI-WORKER.md`.

    **Strażnik kontekstu subagentów** (hook PostToolUse `~/.claude/bin/kontekst-hook.mjs`, dziennik `~/.claude/limity/kontekst.jsonl`; progi min(300 tys., 60 % okna) i min(450 tys., 80 % okna)). Przy progu miękkim (raz) subagent kończy, jeśli zostało ~20 wywołań, albo domyka jednostkę i oddaje raport przekazania. Przy twardym (co +50 tys.) nie zaczyna nowej jednostki. Nikogo nie przerywa w pół kroku (decyzja użytkownika: „bez utraty jakości”).

    Kompakcja subagenta to stratne streszczenie, nie przekazanie. Raport przekazania walidujesz (diff zrobionego), a resztę zlecasz **świeżemu agentowi tej samej linii**: pierwotny brief + raport przekazania (decyzje i pułapki dosłownie) + „nie powtarzaj zrobionego, zacznij od sprawdzenia stanu poleceniem X”. Gdy kontynuacje wymagają więcej poprawek niż briefy bez nich, podnosisz progi. Workerów zewnętrznych pilnuje podział briefu (pomiar: `python ~/.claude/bin/kontekst-workerow.py`).

## Reguły projektów — jedno źródło (właściciel, 2026-12-20)

- Wspólne reguły wykonawców (kontrakt wykonawcy, standard FE, standard BE) leżą w `D:\projects\DTCode\Claude_Skills\reguly\`. Kontrakt wykonawcy nie zawiera routingu, bo wykonawcy nie routują; zmieniasz go tylko, gdy zmiana dotyczy wykonawcy albo recenzenta.
- `AGENTS.md` repozytorium z plikiem `AGENTS.projekt.md` (fakty i wyjątki projektu; warianty bloków w `.reguly\`) generuje z tych bloków `narzedzia\reguly\reguly.py`; nie edytujesz go ręcznie. CI `reguly.yml` w repozytorium sprawdza zgodność ze źródłem w SHA `Claude_Skills` zapisanym w nagłówku pliku.
- Ten plik to reguły architekta wspólne dla projektów; `.claude\CLAUDE.md` projektu niesie tylko jego fakty i wyjątki.
- Źródłem `~/.claude` (ten plik, agenci, skill `external-workers`, `bin`, sekcja hooków) jest `Claude_Skills\harness\`; instalacja: `python narzedzia\harness\harness.py --instaluj`. Hook SessionStart ostrzega, gdy `~/.claude` albo `AGENTS.md` repozytorium odbiega od źródła.
- Kopię pamięci projektów zbiera do repozytorium `harness.py --zbierz`; pliki z sekretem albo prywatnym adresem e-mail zostają poza repozytorium (`Claude_Skills` jest publiczne).

**Procedura zmiany reguły:**
1. Zmieniasz źródło: blok w `reguly\`, plik w `harness\`, `AGENTS.projekt.md` albo `.claude\CLAUDE.md` projektu.
2. `python narzedzia\harness\harness.py --skanuj` (0 trafień poza zatwierdzonymi), commit i push `Claude_Skills`, potem `python narzedzia\reguly\reguly.py --generuj --wszystkie` i `harness.py --instaluj`. Generator uruchomiony przy niezatwierdzonych zmianach w `reguly\` zapisuje w nagłówku SHA z `+zmiany`, które CI odrzuca.
3. Commit i push każdego zmienionego repozytorium.

Skille `implement-ado-feature-*` poprawiasz ręcznie: wspólną procedurę `D:\projects\DTCode\Claude_Skills\Implement ADO Feature – wspolne\` (routing w `rdzen.md`, fale w `faza-2-fale.md`, recenzje w `faza-4b-recenzja.md`) i pliki projektu (`Implement ADO Feature – <Projekt>\SKILL.md`, `fazy-projektu.md`). Loadery w repozytoriach projektów są celowo neutralne silnikowo i przy zmianie routingu ich nie ruszasz.
