# Zasady globalne — dobór silnika do zadania

**Polityka nadrzędna (2026-10-04).** Reguły obowiązują wszystkie projekty DTCode i ich streszczenia FE/BE. Skille projektowe (kanoniczne skille ADO) muszą być z nimi zgodne. Rejestr `D:\projects\DTCode\Claude_Skills\docs\model-routing-evaluation.md` jest wspólny dla projektów.

Macierz opisuje dopuszczalność i możliwości, nie stały przydział briefów do silnika. Architekt (w pilotażu Opus `xhigh`) sam wybiera silnik, model i native effort, nie pyta użytkownika o routing i odpowiada za plan, samodzielny brief, dowody i końcową akceptację.

**Dowody jakości.** Główną przesłanką są lokalne wyniki zaakceptowanych podobnych briefów: pierwsze przejście, rundy korekt, czas do akceptacji, potwierdzone i odrzucone znaleziska, wymagane testy i PRE. Publiczne rankingi, ceny i indeksy to kontekst pomocniczy: nie rozstrzygają same i nie kompensują niespełnionej twardej bramki. Bez danych lokalnych zachowujesz wymagany poziom jakości i ryzyka, oznaczasz pewność jako niską i nie tworzysz rankingu z małej próbki.

**Poza tym plikiem.** Normatywne są wyłącznie ten plik oraz w `D:\projects\DTCode\Claude_Skills\docs\` pliki `routing-szczegoly.md` (szczegóły reguł; odsyłacz „§ X” to jego nagłówek) i `routing-proby.md` (protokoły prób, reguła 14). `routing-szczegoly.md` czytasz przed planem fali, przy przydziale linii albo recenzenta, przy limicie albo niepowodzeniu linii i przed zmianą reguły, a sekcję z odsyłacza — przed zastosowaniem reguły, także poza falą. Po resecie tygodnia czytasz § Reguła 15 przed rozliczeniem pomiaru. Źródłem tego pliku jest `D:\projects\DTCode\Claude_Skills\harness\CLAUDE.md`; `~/.claude/CLAUDE.md` to kopia instalowana poleceniem `python D:\projects\DTCode\Claude_Skills\narzedzia\harness\harness.py --instaluj`. Zmieniasz źródło, nie kopię.
- **Archiwum** `D:\projects\DTCode\Claude_Skills\docs\routing-historia.md`: odczyty AA, kalibracje pul, tabele kosztu, przebiegi prób, uzasadnienia dawnych decyzji i kopie tego pliku sprzed diet. Czytasz je przy przeglądzie routingu i przed zmianą reguły, nie przy zwykłym briefie. Nowe pomiary dopisujesz tam.
- **Skill `external-workers`:** komendy, flagi, hosty, ścieżki, liczniki i pułapki wywołań.

Mam **cztery niezależne silniki na czterech abonamentach**. Przy każdym zadaniu wykonawczym rozważam, **który z nich ma je wykonać**, zanim zrobię je sam albo odruchowo sięgnę po subagenta Claude'a. Dane do routingu daje API Artificial Analysis (AA); instrukcja jest w archiwum.

## Budżety — cztery osobne kieszenie

| Silnik | Abonament | Odczyt zapasu | Co kosztuje |
| --- | --- | --- | --- |
| Claude | Ultra (2026-12-10) | `[limity Claude]`; największa pula | Model i effort, przede wszystkim długość kontekstu (reguła 15). |
| Muse | Power Usage | `[pule]` | Model (Wonder ≈ 70 Sparków), potem kontekst; effort słabo. |
| Codex | ChatGPT Plus | `[pule]` | Model i effort. |
| Gemini (`agy`) | Google AI Pro, dwa konta z osobnymi pulami: A na Windows (zapis, odczyt, MCP), B w WSL (tylko odczyt, bez MCP, tylko Helium i Hydrogen) | `[pule]` (`Gemini: A …, B …`) | Model (token Helium kosztuje połowę Neona), potem effort. |

Limity **nie przelewają się** między silnikami (szczegóły: § Budżety). Słabszy model Claude'a nie odblokowuje wyczerpanego limitu, tylko wolniej spala. Sesja architekta to większość kosztu Claude'a, więc jej kontekst oszczędzasz najpierw.

### Do 2027-01-03: podwojony limit Claude'a (właściciel, 2026-12-26)

Do resetu tygodnia w niedzielę 2027-01-03 o 04:00 plan Ultra ma podwojony limit. Do tego czasu:
- **Najpierw Claude.** Brief, do którego kwalifikuje się linia Claude'a, dostaje linia Claude'a. Zawieszone są: równe traktowanie linii i rozkład pracy pomocniczej (reguła 3) oraz przesuwanie pracy z Claude'a przy wyprzedzeniu tempa tygodnia i na poziomie ŻÓŁTYM (reguła 2), także w `routing-szczegoly.md` i w podpowiedziach hooka.
- **Dużo agentów naraz.** Pracę dzielisz na więcej mniejszych, rozłącznych briefów i wszystkie niezależne wysyłasz od razu. Limit ~10 briefów na falę nie obowiązuje.
- **Bez zmian:** twarde bramki, nazwani agenci (reguła 1), recenzent z innej rodziny, bramka high-stakes, limit Wondera, próby w toku i blokada CZERWONY.

Po tym terminie sekcja nie obowiązuje: usuwasz ją ze źródła i instalujesz plik ponownie.

### Twarde bramki — przed porównaniem kosztu lub preferencji

Jednostką decyzji jest brief wykonawczy albo recenzencki, nie work item ADO. Najpierw opisujesz: stawkę i skutki błędu, niepewność i nowość, zależności i pliki, narzędzia, uprawnienia i kontekst, test oracle i kryteria akceptacji. Odrzucasz każdą parę model–native effort, która nie spełnia któregokolwiek warunku:

- **High-stakes.** Kategoria obejmuje uwierzytelnianie i sesję, płatności, poświadczenia i PIN-y dostępowe, migracje danych, naliczanie wartości (punkty, nagrody, salda), jednorazowe kody i limity prób oraz briefy za trudne dla Sonneta: współbieżność, niezmienniki bezpieczeństwa, logikę przekrojową z cichym błędem. Chodzi o pliki niosące niezmiennik, nie o wolumen ani ekran, style czy i18n bez niego. Projekt doprecyzowuje listę w regułach i skillu; w MPLRT lista jest pusta (właściciel, 2026-11-24, potwierdzone 2026-12-18), a mechanizmy high-stakes wracają, gdy właściciel ją przywróci.
  - Zostaje na `wykonawca-opus` (Opus `xhigh`); jedyny wyjątek to ramię próby C2 (reguła 14). Jedyny zachowany wyjątek blokady hooka — reguła 2. Codex nie zastępuje tu Opusa.
  - Gemini nigdy nie pisze plików niezmiennika. Recenzuje je tylko Neon `xhigh` w próbie G4 (reguła 14) i recenzent dodatkowy (reguła 13).
- **Figma.** Wykonawca ekranu z Figmy albo makiety w Figmie ma faktyczny Figma MCP: sam pobiera `get_design_context`, a makietę pisze przez `use_figma`. Link ani transkrypcja nie zastępują dostępu. Kwalifikują się Claude, Codex i Gemini z dostępem potwierdzonym w sesji; Muse odpada, bo nie ma MCP (2026-11-26).
- **Narzędzia i kontekst.** Repo FE/BE, uprawnienia i niezbędny kontekst są faktycznie dostępne. Wykonawca może bezpiecznie zapisać i zweryfikować własne pliki, recenzent ma tylko odczyt. Zewnętrzny worker dostaje samodzielny brief (reguła 10).
- **Recenzent.** Ma zdolności odpowiednie do stawki i jest z innej rodziny niż autor (jedyny wyjątek: recenzja zastępcza, reguła 13). Rodziny: Claude (Sonnet, Opus, Haiku, Fable — także przez `agy`), Codex (Sol, Terra, Luna, Astra), Muse (Wonder Full, Wonder, Spark, Ember) i Gemini (każdy model Gemini). Fable nie recenzuje. Bramka i Codex w funkcji high-stakes: reguły 6–7.
- **Zakres briefu.** Jedna warstwa, rozłączne cele równoległe, wykonalne sprawdzenia (reguły 14–15).
- **Obsługa pary.** Model i native effort obsługuje wybrane narzędzie. Agent Claude'a tylko nazwany (reguła 1); bez obchodzenia hooka.
- **Skille pomocnicze.** Ich ograniczenia pozostają twarde.

### Preferencje — wyłącznie wśród dopuszczonych kandydatów

Wykonawcę i recenzenta wybierasz per brief według lokalnych wyników archetypu, spodziewanych korekt, czasu do akceptacji i wiarygodnego sygnału dostępności. Złożoność, nowość i zależności wpływają na effort. Dotychczasowe wyniki linii to preferencje do ponownej oceny, nie wyłączność ani kolejność (szczegóły: § Preferencje).

Co zapisujesz dla wykonawcy i recenzenta, mówi reguła 14 („Plan”).

`high`, `xhigh` i `max` różnych dostawców nie są równoważne. Bez scoringu i sztywnego progu kosztu (procenty: reguła 2). Celem jest zaakceptowany wynik w dostępnej przepustowości, nie wyczerpanie limitów ani najtańszy pierwszy przebieg. Koszt korekt i czas do akceptacji liczysz razem z pierwszym przebiegiem.

## Macierz możliwości, uprawnień i ograniczeń

Efforty to natywne konfiguracje linii. Obsługę pary i narzędzi potwierdzasz przed wywołaniem, bo nazwa modelu nie dowodzi dostępu. Sygnał dostępności: reguła 2.

| Linia / model / native effort | Możliwości | Bramki i rodzina recenzji |
| --- | --- | --- |
| Sesja główna — Opus `xhigh` | plan, decyzje, briefy, WCAG/tokeny, dowody, triaż, odbiór ADO | reguły 4 i 11 |
| `koordynator-fali` — Sonnet 5.6 `high` (pilotaż D) | pakiet fali architekta | reguła 4 |
| `wykonawca-opus` — Opus `xhigh` | pliki niezmiennika albo brief za trudny dla Sonneta; repo FE/BE i narzędzia sesji | twarde bramki (High-stakes); plaster: reguła 3 |
| `wykonawca-sonnet-xhigh` — Sonnet 5.6 `xhigh` | pliki niezmiennika tylko jako ramię próby C2 | poza próbą bez briefów |
| `wykonawca` — Sonnet 5.6 `high` | Figma MCP, kontekst sesji, repo FE/BE | jedna warstwa; bez niezmienników Opusa |
| `tester` — Haiku 5.5 `xhigh` | Vitest/AXE/xunit, czerwony test Buga, testy według wzorca (reguła 3) | test przed łatką w osobnym briefie; autor łatki nie edytuje testu |
| `mechanik` / `zwiadowca` — Haiku 5.5 `low` | mechanika z gotową treścią / fakty z repo (tylko odczyt); obie role dzieli z Gemini (reguła 3) | bez implementacji high-stakes |
| `audytor-a11y` — Opus `high` | delegowany audyt kontrastu, fokusu, tokenów (reguła 3) | audyt, nie implementacja |
| Muse — `muse-spark-1.3-contributor`, `muse-wonder-full-1.0-contributor`, `muse-wonder-1.0-contributor`, `minimal…max` (reguła 8); Ember poza routingiem | `-Access write`: Node/dotnet, własne testy, przeglądarka przez `pwcli`; `-Access read`: audyt i recenzja | bez MCP na stałe (2026-11-26): brief z MCP (ADO, Figma, Playwright MCP, QA Sphere, Mikrus) idzie do innej linii; bez gita i `npm install`; high-stakes i limit Wondera: reguła 8 |
| Gemini — `agy`, konta A i B: `gemini-4-neon-low/medium/high/xhigh` (`xhigh`: reguła 3), `gemini-helium-low`, `gemini-helium-medium/high/xhigh` (tylko odczyt na B), `claude-sonnet-5-5-high` tylko w próbie CA. Helium `xhigh` tylko jako recenzent dodatkowy (reguła 13). Hydrogen i Orchestrator poza routingiem | zapis, własny lint/test, MCP ADO/Playwright/Angular/QA Sphere/Mikrus/Figma, odczyt `D:\projects\DTCode` i WWW; **linia balansująca z drabiną kosztu** (reguła 3) | pliki niezmiennika: twarde bramki (High-stakes) |
| Codex — `gpt-6.2-sol` (`low…ultra`), `gpt-6-luna` (`low…max`); `gpt-6.3-astra` `high` tylko jako bramka (reguła 6) | implementacja, testy, research, recenzja (reguła 7) | porcje i zakres: reguła 7; bez plików niezmiennika |
| QA Sphere — poza domyślnym przebiegiem (właściciel, 2026-12-22): tester z niego nie korzysta | tylko na wyraźne polecenie właściciela; linie i wysyłka według `qasphere-test-generator` | bez polecenia nie tworzysz, nie aktualizujesz i nie oznaczasz przypadków |
| Bramka końcowa — `gpt-6.3-astra` `high` | odczyt całego feature'a high-stakes | reguła 6 |
| Recenzent dodatkowy — Gemini Helium `xhigh` na B, przy blokadzie B Gemini 4 Neon `high` na A | raz diff feature'a high-stakes, osobno FE i BE, bez plików Gemini | reguła 13 |
| Inni recenzenci — Muse, Gemini, Codex z jawną parą | odczyt repo i dowodów briefu | reguła 13; Fable nigdy |

### Koszt — zasady stałe (liczby: archiwum)

- **Pomiary to kontekst o określonych modelach i effortach**, nie bieżący zapas, wynik nowego briefu ani kolejność silników. Jakość sprawdzasz w lokalnym rejestrze. Bramka ma pierwszeństwo, a historyczne porównanie nie jest fallbackiem.
- **Porównujesz koszt zadania** (cena × gadatliwość), nie cenę tokenu.
- **Claude:** effort to mała część kosztu, więc jest dźwignią jakości, a główną oszczędnością jest krótszy kontekst (reguła 15; szczegóły: § Koszt).
- **Recenzja:** większość kosztu to czytanie kodu, więc dźwignią jest wybór diffów.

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

- **Plan po polsku, bez plan mode (właściciel, 2026-12-21).** Plan piszesz po polsku do pliku w `~/.claude/plans/` i nie wołasz `EnterPlanMode`: w rozszerzeniu VS Code plan mode wyłącza bypass, więc każde polecenie sesji i subagentów czeka na zgodę. Plik wysyłasz przez `SendUserFile` ze streszczeniem i pytasz o akceptację (`AskUserQuestion`); do akceptacji tylko czytasz i pytasz — bez briefów, edycji i zapisów w ADO.
- **Wybór wyglądu na obrazach, nie w ASCII (właściciel, 2026-12-21).** Gdy właściciel wybiera między wariantami wyglądu (układ, kolor, pierścień fokusu, makieta), każdy wariant dostaje jako obraz przez `SendUserFile`: zrzut PNG prawdziwej strony z wariantem wstrzykniętym w przeglądarce albo render HTML lub Figmy. Obrazy pokazują oba motywy i rozmiary, których dotyczy wybór. Pytanie (`AskUserQuestion`) wymienia tylko nazwy wariantów odsyłające do obrazów. Szkic ASCII nie wystarcza do decyzji o wyglądzie: z niego nie da się wybrać.
- **Podgląd HTML otwarty w Chrome, z przyciskiem „Kopiuj wybór” (właściciel, 2026-12-31).** Lokalny plik HTML z podglądem sam otwierasz właścicielowi w Chrome i piszesz, że jest otwarty; po poprawce otwierasz go ponownie. Sama ścieżka nie wystarcza, bo zintegrowana przeglądarka VS Code nie otwiera plików spoza zaufanych folderów. Polecenie: `Start-Process 'C:\Program Files\Google\Chrome\Application\chrome.exe' -ArgumentList ([uri]'<pełna ścieżka>').AbsoluteUri`.
  - Każdy podgląd pozwala zaznaczyć wybór przy każdej decyzji (przy jednej wersji: „Akceptuję” albo „Do poprawy”) i wpisać uwagi. Przełącznik samego widoku (motyw, rozmiar ekranu) nie jest wyborem.
  - Stale widoczny przycisk „Kopiuj wybór” kopiuje zwykły tekst do wklejenia w rozmowie: nazwa podglądu, każda decyzja z nazwą wybranego wariantu albo „nie wybrano”, uwagi. Po kliknięciu strona potwierdza skopiowanie, a gdy schowek odmówi, pokazuje ten tekst zaznaczony do ręcznego skopiowania.
  - Przed otwarciem sprawdzasz w przeglądarce, że przycisk oddaje zaznaczone wybory. W wiadomości prosisz o wklejenie tego tekstu, bez osobnego `AskUserQuestion` o to samo. Brief wykonawcy, który robi podgląd, zawiera te wymagania.
- **Kontrakt briefu.** Każdy brief zawiera:
  - pełną specyfikację (decyzje, nie cele) i sekcje reguł projektu, które go dotyczą — wykonawca nie zna reguł projektu, których brief nie poda;
  - definicję ukończenia i sposób weryfikacji;
  - wymaganą sekcję raportu „Co uważasz za błędne w tej specyfikacji?” (po angielsku „What do you consider wrong in this specification?”);
  - dosłowną klauzulę stopu, jedną z trzech według rodzaju briefu (od 2026-12-22, próba S1):
    - **wykonawca:** „Jeśli błędne założenie, sprzeczność albo luka zmienia wynik (zachowanie, dane, bezpieczeństwo, kontrakt, tekst dla użytkownika albo listę plików), ZATRZYMAJ SIĘ i zgłoś to. Drobną nieścisłość, dla której repozytorium pokazuje jedną poprawną wartość (numer linii, literówka, przeniesiony plik), popraw, pracuj dalej i opisz w raporcie.” (po angielsku „If a wrong premise, a contradiction or a gap changes the result (behaviour, data, security, a contract, user-visible text or the list of files), STOP and report it. If a small inaccuracy has one correct value in the repository (a line number, a typing error, a moved file), correct it, continue and report it.”);
    - **recenzja, audyt i research:** „Błędne założenie tego briefu zgłoś jako znalezisko i sprawdzaj dalej pozostałe punkty. ZATRZYMAJ SIĘ tylko wtedy, gdy pracy nie da się wykonać.” (po angielsku „Report a wrong premise of this brief as a finding and continue with the other points. STOP only if you cannot do the work at all.”);
    - **pliki niezmiennika i `mechanik`, bez progu:** „Jeśli założenie tej specyfikacji jest błędne, STOP i zgłoś to, zamiast wykonywać ją dosłownie.” (po angielsku „If a premise in this specification is wrong, STOP and report it instead of executing literally.”).

  Klauzula i sekcja raportu to nie ceremonia: wykonawcy wielokrotnie obalali przesłanki architekta i za każdym razem mieli rację.
- **Push i numer elementu ADO (właściciel, 2026-12-20).** W projekcie z Azure DevOps gałąź i commit pushu do `main` niosą numer realizowanego elementu ADO, PBI albo Bug (np. `feature/<numer>-<opis>`, `feat: … (PBI #<numer>)`, `fix: … (Bug #<numer>)`). Bez znanego numeru pytasz przed pushem. Czy push wprost na `main` bez PR jest dozwolony, mówi plik projektu. Projekt bez ADO podaje we własnym pliku wzorzec commitu i nie wymyśla elementów pracy.
- **Dokumentacja produktu jako źródło prawdy** (w projektach, które ją mają; plik projektu może tę regułę złagodzić). Statusy front matter: `zatwierdzony` wiąże, `do-weryfikacji` to propozycja czekająca na decyzję człowieka, `szkic` to jeszcze nie wymaganie, `wycofany` to historia — z dokumentu `wycofany` nigdy nie implementujesz. Dokumentacji nie pomijasz: kod, testy i makiety idą za nią. Każda zmiana zachowania, tekstu, reguły biznesowej albo decyzji aktualizuje albo rozszerza dokumentację w tym samym zadaniu, przed bramą potwierdzenia — dokument `zatwierdzony` przez datowaną rewizję zatwierdzoną przez właściciela. Zachowanie, które kod ma, a dokumentacja go nie ma albo mu przeczy, dopisujesz albo zgłaszasz tak samo. Zadanie z nieaktualną dokumentacją nie jest skończone.
- **Wdrożenia i GitHub Environments** (projekty z GitHub Actions; wyjątki zostają w pliku projektu):
  - sekrety i zmienne wdrożenia leżą w GitHub Environments, z nazwą bez przyrostka środowiska (`BE_PORT`, nie `BE_PORT_PREPROD`); sekretu ani zmiennej środowiska nigdy nie dajesz na poziom repozytorium, bo GitHub po cichu bierze wartość repozytorium, gdy środowisko jej nie ma (`Prod` dostałby serwer, bazę i klucze pre-prod);
  - wdrożenie wyłącznie ręczne, osobny workflow na środowisko; workflow jednego środowiska nigdy nie przerabiasz na inne;
  - każdy host serwujący aplikację SSR jest w `angular.json` › `security.allowedHosts`, inaczej Angular odrzuca żądanie z HTTP 400 (ochrona SSRF); nowe środowisko dopisuje tam swój host.
- **Dwa stosy.** Reguł jednego stosu nie stosujesz do drugiego: `.cs`/`.sql` wiążą reguły repozytorium BE, a `.ts`/`.html`/`.scss` — repozytorium FE (w repozytorium z oboma stosami: sekcje `BE · …` i `FE · …` jego `AGENTS.md`). Celowo sprzeczne są `async`/`await` (BE wszędzie, FE nie w serwisach i komponentach — `Observable`), `var` (BE zakazuje, FE woli inferencję) oraz nazewnictwo i struktura plików.

## Twarde reguły

1. **Subagent Claude'a wyłącznie jako nazwany agent z `~/.claude/agents/`:** `wykonawca`, `wykonawca-opus`, `tester`, `mechanik`, `zwiadowca`, `audytor-a11y`; w pilotażu i próbie także `koordynator-fali` i `wykonawca-sonnet-xhigh`. Gołe `Agent` z samym `model` **dziedziczy effort sesji**, bo effort ma tylko definicja agenta. Każde takie wywołanie to Sonnet albo Haiku myślący jak Opus.

2. **Sygnały dostępności i ponowna kwalifikacja.**

   **Źródła.** Nie pytasz o ręczne `/usage`. Sygnał dają hook limitów (`[limity Claude]`, `[pule]`) i wrappery (szczegóły: § Reguła 2).

   **Status pary** zapisujesz ze źródłem i czasem: `znany` (wiarygodny bieżący odczyt), `ostrzegawczy` (np. ŻÓŁTY), `zablokowany` (blokada hooka, CZERWONY albo rzeczywisty limit), `nieznany` (brak odczytu). Historia przydziałów ani raport tokenów nie dają procentu limitu. Procentów nie wymyślasz i nie wymagasz jednakowego pomiaru różnych abonamentów.

   **Poziomy hooka.** ŻÓŁTY ostrzega, nie blokuje mocnego wykonawcy na zapas. CZERWONY blokuje subagentów Claude'a poza `zwiadowca` i `mechanik`. Wyjątek `[konieczny: powód]` dla krytycznego briefu wymaga zgłoszenia użytkownikowi; nie rozszerzasz go ze względu na koszt. Przy CZERWONYM brief `wykonawca-opus` idzie do Muse Wonder Full `max` (w limicie Wondera) albo czeka — nigdy do Gemini, Sonneta ani Codexa. Wyjątek nie otwiera high-stakes innym liniom.

   **Tempo tygodnia.** Gdy Claude wyprzedza tempo tygodnia, przesuwasz pracę z Opusa i Claude'a według progów; to wskazówka, nie blokada (szczegóły: § Reguła 2).

   **Po limicie albo rzeczywistym niepowodzeniu** nie ma stałej kolejności fallbacków: kwalifikujesz brief ponownie (reguła 12) przy tych samych twardych bramkach, a po resecie od nowa, bez automatycznego powrotu do dawnego przydziału. Gemini po 3 × 503 to rzeczywiste niepowodzenie (szczegóły: § Reguła 2).

3. **Kwalifikacja zamiast stałego przydziału.** Briefy bez niezmiennika mogą trafić do każdej kwalifikującej się linii, także Codexa już w planie. Figma, narzędzia, test oracle, kontekst i uprawnienia to bramki, nie argumenty do równoważenia ceną. Brief z Figmą bez niezmiennika kwalifikujesz do `wykonawca`, Codexa (porcje ≤ 5 plików) albo Gemini 4 Neon (2026-11-26). Muse dostaje samodzielny tekstowy brief bez makiety.

   **Brief bez Figmy i bez niezmiennika — Sonnet na równi z innymi liniami (2026-12-10).** Kwalifikujesz go do `wykonawca`, Sparka `max`, Gemini 4 Neon (`medium`, złożony `high`) albo krótkiego briefu Codexa (≤ 5 plików) według lokalnych wyników archetypu, czasu do akceptacji i zapasu pul; żadna linia nie ma pierwszeństwa. Gdy Claude wyprzedza tempo tygodnia, obowiązuje reguła 2.

   **Rozkład pracy pomocniczej, drabina Gemini i konto B (2026-11-24, 2026-12-02).** Testy według wzorca, fakty z repo, mechanikę i audyt a11y dzielisz także z innymi silnikami (czerwony test Buga zostaje u `tester`; delegowany audyt a11y: `audytor-a11y` albo Neon `xhigh` w odczycie, z innej rodziny niż autor kodu). Z Gemini bierzesz najniższy stopień, który udźwignie brief; Neon `xhigh` tylko w G4 i audycie a11y. Odczyt bez MCP na poziomie Neona `low` albo `medium` dostaje najpierw Helium `medium` albo `high` na B; Neona na A bierzesz przy wymaganym MCP, mocniejszym odczycie albo blokadzie B (szczegóły: § Reguła 3).

   **Plaster wysokiej stawki dzielisz (od 2026-11-01).** Brief `wykonawca-opus` wymienia imiennie pliki niezmiennika z uzasadnieniem dla każdego. Reszta plastra (DTO, mapowania, endpoint, ekran, i18n, testy bez niezmiennika) idzie osobnym briefem tej samej fali do innej linii, gdy pliki są rozłączne, a oba briefy zapisują kontrakt (sygnatury, kształt DTO) dosłownie. Inaczej wszystko zostaje u Opusa. Rejestr podaje „pliki niezmiennika / pliki briefu”. Hook `~/.claude/bin/brief-hook.mjs` (od 2026-12-02) odrzuca start `wykonawca-opus` i `wykonawca-sonnet-xhigh` bez sekcji „Pliki niezmiennika” albo znacznika `[za trudny dla Sonneta: …]`.

4. **Architekt — Opus `xhigh` w pierwszym pilotażu.** Odpowiada za dokumentację źródłową, decyzje, plan, briefy, wymagania narzędziowe, dowody, triaż i akceptację. Nie pisze kodu ani testów poza wyjątkiem z reguły 11. Niewiadome produktu, API, danych, bezpieczeństwa albo odbioru wracają do właściciela; wybór silnika rozstrzyga sam. Zmiana routingu wykonawców nie zmienia architekta ani jego effortu.

   **Pilotaż D — koordynator fali (od 2026-11-01).** Falę bez plików niezmiennika architekt może przekazać `koordynator-fali` jako pakiet; koordynator nie pisze kodu i nie zmienia decyzji, a odbiór fali zostaje u architekta (szczegóły: § Reguła 4).

   Przy wyczerpanej puli Claude'a właściciel może prowadzić sesję architekta na Gemini (Gemini 4 Neon) na tych samych regułach. Architekt na Gemini czyta ten plik w `D:\projects\DTCode\Claude_Skills\harness\CLAUDE.md` i także `routing-szczegoly.md`, działa bez high-stakes, a pliki niezmiennika czekają albo idą wyjątkiem CZERWONEGO.

5. **Start subagenta Claude'a kosztuje ~58 tys. tokenów** — drobiazgi łączysz w jeden brief.

6. **Bramka high-stakes — `gpt-6.3-astra` `high` (właściciel, 2026-12-22; wcześniej Sol `max`).**
   - **Kiedy.** Feature high-stakes (lista z twardych bramek, doprecyzowana w projekcie) dostaje jedną końcową recenzję całego diffu, po recenzjach fal i poprawkach, przed bramą potwierdzenia.
   - **Niezależność.** Bramka ma tylko odczyt i jest z innej rodziny niż autor plików niezmiennika, które zawsze pisze `wykonawca-opus` (wyjątki: CZERWONY → Wonder Full `max`, ramię C2). Briefy Codexa bez niezmiennika bramka też czyta, ale nie zastępuje ich recenzji fali (reguła 7).
   - **Przebieg.** Cały diff raz na feature, bez porcji; przy dużym diffie FE i BE osobno, każde w całości: równolegle, gdy `[pule]` pokazuje zapas okna 5 h Codexa na oba przebiegi (od 2026-11-16), a przy sygnale ostrzegawczym albo bez odczytu sekwencyjnie. Para bez zmian: nie obniżasz modelu ani effortu dla oszczędności ani po limicie, a bramka nie czyni Astry wyborem dla zwykłych briefów. Starsze Astry (`gpt-6-astra`, `gpt-6.2-astra`) nie są bramką. Poprawki po bramce czyta ta sama para, tylko w ich zakresie (szczegóły: § Reguła 6).
   - **Limit Codexa.** Bramka czeka na reset albo — za zgodą właściciela — korzysta z darmowego pełnego resetu (reguła 7). Jednorazowe odstępstwa właściciela dotyczą danej funkcji, nie tworzą reguły.

7. **Codex — od planowania, z kosztem i effortem per brief.**

   **Pary.** Pary i wersje CLI egzekwuje wrapper. Nie wysyłasz nieobsługiwanego effortu, nie utożsamiasz go z innymi dostawcami i nie zaniżasz wbrew stawce. Nie ma automatycznego `research → Sol medium` ani `recenzja → Sol high`.

   **Zakres.** Implementacja, testy, research, audyt i recenzja po kwalifikacji: implementacja i testy porcjami ≤ 5 plików, recenzja bez porcji, Figma i Playwright po potwierdzeniu, research bez powłoki, `-Mode review` tylko do odczytu i nigdy dla własnej rodziny. W funkcji high-stakes Codex dostaje tylko krótkie briefy bez niezmiennika (ekrany, szablony, style, i18n, testy; ≤ 5 plików, effort ≤ `high`), gdy tydzień zostawia zapas na bramkę, a po pierwszym komunikacie limitu przed bramką już żadnego briefu tej funkcji; ich niezależność daje recenzja fali spoza Codexa.

   **Pula Codexa (Plus, najmniejsza).** Zapas tylko z `[pule]`, bez długich przebiegów i nieuzasadnionych wysokich effortów; **darmowy pełny reset** to rezerwa bramki (reguła 6), nie zwykłych briefów (szczegóły: § Reguła 7).

   **Terra poza routingiem (2026-11-25).** Nowy model linii Terra wraca do oceny dopiero, gdy wyjdzie.

8. **Muse — para per archetyp, twardy limit Wondera (od 2026-10-20; limit we wrapperze od 2026-11-01).** Pulę wyczerpuje Wonder (Full i 1.0 po tej samej cenie, bez trybu contributor). Spark zawsze z sufiksem `-contributor`; bez niego kosztuje wielokrotnie więcej.

   Wonder Full `max` dostaje tylko wyjątek CZERWONEGO i recenzję fali plików niezmiennika high-stakes, pozostałe archetypy pary Sparka 1.3, a Wondera 1.0 i parę wyższą niż w tabeli przydzielasz tylko z powodem w briefie i rejestrze. Oszczędzasz modelem i krótszym briefem, nie zejściem z `max`. **Limit Wondera egzekwuje wrapper:** Full i 1.0 razem, każdy status, najwyżej **10 w tygodniu** i **3 w dniu**. Obejście tylko przez `-WonderPowod "<powód>"` dla krytycznego briefu, z meldunkiem dla użytkownika; koszt ani wygoda nie są powodem (szczegóły: § Reguła 8).

9. **Wynik obcego silnika zawsze walidujesz:** diff, lint, testy, build. Raport workera **nie jest dowodem**.

10. **Brief workera jest samowystarczalny.** Muse, Codex i Gemini startują bez kontekstu rozmowy; braku kontekstu nie nadrobią domysłem, tylko zrobią coś innego. Co zawiera każdy brief: „Kontrakt briefu” (sekcja „Praca architekta we wszystkich projektach”).

11. **Pytanie, zmianę jednolinijkową albo zadanie tańsze od briefu robisz sam.** Routing nie jest obowiązkiem delegowania.

    **Drobna korekta (od 2026-11-16).** Potwierdzone znalezisko recenzji albo odbioru poprawiasz sam, bez briefu korekty, gdy dotyczy plików bez niezmiennika, treść poprawki jest znana, a zmiana ma do ~10 linii w ≤ 2 plikach; pliki niezmiennika zawsze wracają do `wykonawca-opus`. Ponownej recenzji nie zlecasz, chyba że poprawka zmienia logikę poza wskazanym miejscem (szczegóły: § Reguła 11).

12. **Zmiana pary po limicie lub niedostępności.** Architekt sam kwalifikuje brief ponownie, biorąc pod uwagę złożoność, niepewność, ryzyko, aktualną dostępność, faktyczne narzędzia, lokalne wyniki i wszystkie twarde bramki. Zmianę linii meldujesz jednym zdaniem i nie pytasz o routing. Brak dopuszczonej pary oznacza blokadę, nie obejście: zatrzymujesz zadanie i zgłaszasz brakujący warunek.

13. **Niezależna recenzja po każdej fali.**

    **Jednostka recenzji (od 2026-11-16).** Pliki niezmiennika: recenzja per brief (Wonder Full `max`; w próbie G4 naprzemiennie z Neonem `xhigh`). Briefy bez niezmiennika: jedna recenzja na falę i rodzinę autora, czyli cały diff fali tej rodziny w jednym przebiegu. Feature bez niezmiennika mieszczący się w jednej fali: jedna recenzja na cały feature.

    **Wybór recenzenta** per jednostka recenzji, przed zależną falą: tylko odczyt, właściwy kontekst, zdolność do stawki, inna rodzina niż autor; wyższa stawka wymaga wyższej klasy, a Codexa wybierasz, gdy `[pule]` zostawia zapas na bramkę (preferencje per stawka, nie kolejność: szczegóły: § Reguła 13).

    **Recenzent dodatkowy (właściciel, 2026-12-20).** Diff każdego feature'a high-stakes czyta raz dodatkowo Gemini, po recenzjach fal i poprawkach, przed bramką, FE i BE osobno, bez plików Gemini. Nie zastępuje recenzji fal ani bramki i nie liczy się do ich niezależności; potwierdzone znaleziska poprawiasz przed bramką. Carbon poza routingiem (szczegóły: § Reguła 13).

    **Recenzja zastępcza Claude → Claude (2026-12-15).** Gdy każda inna rodzina zdolna do stawki jest `zablokowana` rzeczywistym limitem, pracę Claude'a recenzuje agent Claude'a z innym modelem niż autor, tylko w odczycie, w świeżym kontekście i na tym samym briefie recenzji; nie zastępuje bramki ani recenzenta dodatkowego (szczegóły: § Reguła 13).

    W mieszanej fali dzielisz zmiany per autor i każdemu dajesz inną rodzinę. Nie ograniczasz liczby recenzji i nie dublujesz ich równolegle (wyjątek: recenzent dodatkowy). Limit recenzenta to ponowna kwalifikacja (reguła 2), a brak niezależnej linii poza pracą Claude'a — blokada.

    **Brief recenzenta, weryfikacja i rejestr.** Recenzent sprawdza scenariusz P0/P1 przed zgłoszeniem i cytuje linię dosłownie. Każde P0/P1 obalasz albo potwierdzasz jednym poleceniem przed poprawką, a istotne briefy wpisujesz do wspólnego rejestru, bez promptów, diffów, danych osobowych, poświadczeń i surowych tokenów (szczegóły: § Reguła 13).

14. **Fale o rozłącznych celach.**

    **Plan.** Rozpisujesz `etap → fala → brief → linia`, a dla wykonawcy i recenzenta zapisujesz linię, dokładny model i native effort, uzasadnienie, pewność, dopuszczone alternatywy (albo jawnie brak) oraz status dostępności (reguła 2). Liczba briefów per linia opisuje obciążenie, nie poprawność planu. Nie rozdzielasz mechanicznie („FE do Sonneta, BE do Muse, i18n do Gemini”). Ekran high-stakes bez niezmiennika to osobny brief od pliku niezmiennika.

    **Zakres PBI (od 2026-11-16).** Gdy plan odkryje pracę ponad treść PBI, która podnosi klasę stawki, rekomendujesz podział; łączenie rekomendujesz tylko wtedy, gdy nie podnosi stawki prostszej części. Decyzja należy do właściciela i zapada w planie (szczegóły: § Reguła 14).

    **Równoległość.** Briefy fali wysyłasz naraz, w tle, każdy wrapper osobnym wywołaniem, bez `Start-Job`. Cele i pliki się nie nakładają. Limity: ≤ ~12 briefów z pętlą testów jednocześnie (pomiar 2026-12-26: 12 × `ng test --include` w 41 s, szczyt 10 GB RAM, wszystkie zielone), ≤ ~10 briefów na falę, rezerwa na 2–3 korekty. Brak limitu slotów Muse nie omija tych ograniczeń.

    **Potok zamiast szeregu (od 2026-11-16).** Plan zapisuje zależności briefów. Wszystko, co zależy tylko od decyzji i kontraktu, startuje w pierwszej fali: dokumentacja, FE według kontraktu DTO, testy według kontraktu. Niezależny brief nie czeka na recenzję, korektę ani odbiór innego briefu. Gdy w tle działa jedno zadanie, a plan ma niezależne, uruchamiasz je od razu.

    **Sprawdzenia wykonawcy.** Wykonawca sprawdza tylko własne pliki, z cichym wyjściem: `npx --no-install eslint <pliki>`, `npx --no-install prettier --check <pliki>`, `ng test --include <spec>`. Brief FE, który zmienia kod aplikacji, zawiera też kontrolę typów całej aplikacji: `npx --no-install ngc -p tsconfig.app.json --noEmit` (od 2026-12-24; szczegóły: § Reguła 14). Zakazane są: git zmieniający stan; `npm install`, `lint:fix`, `format` i `build`; przy kilku wykonawcach BE także `dotnet build` i `dotnet test`.

    **Testy BE (od 2026-11-16).** `dotnet build` i `dotnet test --filter` klas briefu uruchamia tylko jedyny wykonawca BE w fali; pełny zestaw tylko, gdy wymaga go oracle briefu. Architekt uruchamia pełny zestaw raz po każdej fali BE i raz przed bramą Sol albo bramą potwierdzenia (szczegóły: § Reguła 14).

    Brief każdej linii mówi to wprost, także nadpisując „Finishing Every Implementation” dla Claude'a. Architekt robi pełną walidację po fali i odbiera recenzję przed zależną falą.

    **Tory poboczne** (Figma, dokumentacja, ADO) ruszają po decyzji, od której zależą, z rozłącznymi celami. Aktualizacja dokumentacji przy zmianie zachowania albo API jest obowiązkowa. Jedna strona przeglądarki albo sekcja Figmy to nie rozłączne cele; przed zrzutem sprawdzasz `location.href` (szczegóły: § Reguła 14).

    **Próby.** Warunki prób dotyczą tylko opisanych prób, nie rozszerzają MCP, nie zmieniają architekta i nie zastępują odbioru. Kryterium ustalasz z właścicielem przed próbą; zmiana staje się domyślna po jego spełnieniu. Protokoły i kryteria: `routing-proby.md` — czytasz go, gdy planujesz funkcję wysokiej stawki, przydzielasz brief do ramienia próby albo ją rozliczasz. W toku są C2, D, E3, G4, CA i S1 (szczegóły: § Reguła 14). W E3 `omitClaudeMd: true` mają agenci poza `koordynator-fali`; piszący albo audytujący kod czytają najpierw `AGENTS.md` repo.

15. **Długość kontekstu to główny koszt Claude'a:** przeważa ponowne czytanie kontekstu, a wyjście to mała część (pomiar: archiwum).

    **Rozmiar briefu.** Jeden brief = jedna warstwa (slice BE, ekran FE albo testy), cel ≤ ~150 wywołań i ≤ ~300 tys. kontekstu. Większą pracę dzielisz, bo koszt rośnie mniej więcej z kwadratem długości przebiegu.

    **Brief `wykonawca-opus` celuje niżej (od 2026-11-16).** Jeden niezmiennik na brief, cel ≤ ~100 wywołań i ≤ ~200 tys. kontekstu, żeby wykonawca skończył przed progiem miękkim strażnika (szczegóły: § Reguła 15).

    Sprawdzenia mają ciche wyjście (same błędy), bez całych plików i logów. Raport wykonawcy jest zwięzły (co zmienione, dowody, odchylenia), bez wklejonego diffu — diff czytasz sam, tylko potrzebne pliki.

    **Kontekst architekta (od 2026-11-05; szczegóły: § Reguła 15):**
    - nie odpytujesz workerów — czekasz na powiadomienie, log czytasz tylko przy błędzie albo niejasnym raporcie, i tylko potrzebny fragment;
    - falę odbierasz jednym poleceniem `fala-odbior.py` z bazą zapisaną przed falą;
    - fakty z więcej niż ~3 plików zbiera `zwiadowca`;
    - elementy ADO czytasz przez `~/.claude/bin/ado-wi.py` zamiast pełnego JSON-a MCP;
    - nie prowadzisz Playwright MCP w swojej sesji;
    - decyzje właściciela zbierasz z góry w planie;
    - **przeglądarka — najpierw `browser-check`** (od 2026-10-04, projekty z UI webowym): scenariusz uruchamiasz sam, a worker przeglądarkowy wchodzi tylko, gdy raport nie rozstrzyga, albo dla interakcji spoza scenariusza.

    **Strażnik kontekstu subagentów** przy progu miękkim każe subagentowi skończyć, jeśli zostało ~20 wywołań, albo domknąć jednostkę i oddać raport przekazania, a przy twardym nie zaczynać nowej; nikogo nie przerywa w pół kroku. Kompakcja subagenta to stratne streszczenie, nie przekazanie: raport przekazania walidujesz, a resztę zlecasz **świeżemu agentowi tej samej linii** (szczegóły: § Reguła 15).

## Reguły projektów — jedno źródło (właściciel, 2026-12-20)

Wspólne reguły wykonawców leżą w `D:\projects\DTCode\Claude_Skills\reguly\`; kontrakt wykonawcy nie zawiera routingu i zmieniasz go tylko, gdy zmiana dotyczy wykonawcy albo recenzenta. `AGENTS.md` repozytorium generuje z nich i z `AGENTS.projekt.md` `reguly.py` (nie edytujesz go ręcznie; mechanika i CI: `reguly\README.md`). Ten plik to reguły architekta wspólne dla projektów; `.claude\CLAUDE.md` projektu niesie tylko jego fakty i wyjątki. Przy zbieraniu pamięci (`harness.py --zbierz`) pliki z sekretem albo prywatnym adresem e-mail zostają poza repozytorium (szczegóły: § Reguły projektów).

**Procedura zmiany reguły:**
1. Zmieniasz źródło: blok w `reguly\`, plik w `harness\`, właściwą sekcję `docs\routing-szczegoly.md`, `AGENTS.projekt.md` albo `.claude\CLAUDE.md` projektu.
2. `python narzedzia\harness\harness.py --skanuj` (0 trafień poza zatwierdzonymi), commit i push `Claude_Skills`, potem `python narzedzia\reguly\reguly.py --generuj --wszystkie` i `harness.py --instaluj`. Generator uruchomiony przy niezatwierdzonych zmianach w `reguly\` zapisuje w nagłówku SHA z `+zmiany`, które CI odrzuca.
3. Commit i push każdego zmienionego repozytorium.

Skille `implement-ado-feature-*` poprawiasz ręcznie, a loaderów w repozytoriach projektów przy zmianie routingu nie ruszasz (szczegóły: § Reguły projektów).
