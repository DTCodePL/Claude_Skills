# Historia routingu — archiwum globalnego CLAUDE.md

> **Nie jest to plik normatywny.** Obowiązują wyłącznie reguły w `~/.claude/CLAUDE.md`
> i protokoły prób w `routing-proby.md` (oraz kontrakt wykonawcy „Working Mode — Executor Contract”
> w plikach reguł projektów; streszczenie dla architekta `working-mode-architekt.md` wycofano
> 2026-12-20, architekt spoza Claude Code czyta `harness\CLAUDE.md`). Tutaj leżą dane
> historyczne, które wcześniej zajmowały większość globalnego pliku: datowane
> odczyty Artificial Analysis, tabele i porównania kosztu, przebiegi prób,
> uzasadnienia dawnych decyzji i kalibracje pul. Czytasz je przy przeglądzie
> routingu (reguła 13) i przed zmianą reguły — nie przy zwykłym briefie.
>
> **Część 1** to dosłowna kopia globalnego `CLAUDE.md` z 2026-11-01 sprzed diety
> instrukcji (67 188 B, kopia też w `~/.claude/kopie/2026-11-01/CLAUDE.md`).
> Reguły w niej zapisane są nieaktualne tam, gdzie nowy plik je zmienił —
> rozstrzyga zawsze plik normatywny. Nowe pomiary i odczyty dopisujesz na końcu
> pliku (datowane), nie w pliku normatywnym.
>
> **Część 3** to dosłowna kopia globalnego `CLAUDE.md` z 2026-11-05 sprzed drugiej diety
> (47 147 B; klucz API zamaskowany; kopia też w `~/.claude/kopie/2026-11-05/`). Druga dieta
> przeniosła mechanikę wywołań do skilla `external-workers`, a pomiary i kalibracje — tutaj.

## Część 2 — pomiary i odczyty od 2026-11-01 (tu tylko wpisy z 2026-11-01 i 2026-11-05, najnowsze na górze; późniejsze wpisy dopisywano od najstarszego: do 2026-12-19 po części 1, od 2026-12-20 na końcu pliku)

### 2026-11-05 — koszt i czas sesji architekta (analiza 25.10–4.11)

- **Koszt:** 59 sesji głównych, ≈ 1 499 $ po cenniku API, 13 723 kroków po ~0,10 $, mediana kontekstu 259 tys., 162 kompakcje przy ~368 tys. (~3,4 min każda). Składowe: odczyt cache 46 %, zapis cache 35 % (TTL 1 h), wyjście 19 %. Kroki wg narzędzia: czytanie plików 37 %, git 10 %, odpytywanie logów workerów 8 % (1 226 kroków), python 6 %, ADO 4 % kosztu, ale 15 % objętości kontekstu.
- **Podłoga świeżej sesji:** ~114 tys. tokenów (~107 tys. po zablokowaniu konektorów claude.ai). Pliki instrukcji: 52,9 tys. tokenów (projektowy CLAUDE.md 28,1 tys. — kopia AGENTS.md; globalny 20,1 tys.; MEMORY.md 4,6 tys.).
- **Podział puli Claude'a wg agenta:** tydzień 25.10–1.11: sesje główne 72 %, `wykonawca-opus` 19,5 %, `wykonawca` 7,7 %; tydzień od 1.11 (do środy): sesje główne 70 %, `wykonawca` 17 %, `wykonawca-opus` 8,7 %. Odczyt cache Sonneta 5.5 kosztuje tyle co Opusa 5.5 (0,20 $/M); Haiku 0,01 $/M.
- **Czas (183 h bez czasu właściciela):** czekanie na tło 40 %, generowanie architekta 27 % (~13 s na krok), Playwright MCP w sesji 9,7 h, kompakcje 9,2 h; pytania i plan do właściciela 27 h. Mediany: Spark `max` 7,6 min (p90 ~20), recenzja Gemini 9,5 min (14 % nieudanych), Wonder 15 min, recenzja Sol `high` 3,4 min, Sol `max` 9 min, `wykonawca` 8,5 min, `wykonawca-opus` 14 min, `koordynator-fali` 45 min.
- **Wnioski wdrożone 2026-11-05:** skrypt odbioru fali, zwięzła konsola wrappera, odchudzony CLAUDE.md architekta w Zebrani (D1), druga dieta globalnego pliku, `ado-wi.py`, reguły kontekstu architekta (reguła 15). Przegląd efektu 2026-11-12.

### 2026-11-01 — kalibracja czterech pul (analiza workflow i routingu)

- **Claude (Max 5×):** pula tygodnia ≈ 1 230 $ ekwiwalentu API (regresja przyrostów procentu tygodnia z `historia.jsonl` na koszt tokenów, R² 0,67); wagi licznika: odczyt cache ≈ 1,0× ceny API, zapis ≈ 1,2×, wyjście ≈ 0,6× — Opus nie liczy się ciężej niż cennik. Zapotrzebowanie przy dotychczasowym tempie ≈ 1 750 $ / 7 dni (luka ≈ 30 %). Podział kosztu 14 dni (2 239 $): sesje główne 68 %, `wykonawca-opus` ≈ 22 %, `wykonawca` ≈ 9 %, `tester` ≈ 1 %; w kosztach architekta PBI wysokiej stawki 72 % (26 z 31 PBI rejestru to wysoka stawka). Tydzień resetuje się w niedzielę 04:00.
- **Muse (Power Usage):** tydzień padł przy 40,3 $ (tydz. 19.10, sam Wonder) i 45,5 $ (tydz. 26.10: Wonder 39,5 $ z 17 przebiegów + Spark 6,0 $ ze 188) po cenniku z 2026-10-25 → tydzień ≈ 40–46 $, okno 5 h ≈ 13–14,5 $. Wonder Full ≈ 2,3 $ / przebieg (≈ 5 % tygodnia), Spark `max` ≈ 0,03 $ (≈ 0,07 %) — ~70× taniej, nie 10×. Kalibracja „tydzień ≈ 190 Sparków” pochodziła z 12.10 (dzień zmiany planu, pula padła przy ~22 $) i zawyżała koszt Sparka ~7×. 29.10: CZERWONY Claude'a → 10 przebiegów Wondera jednego dnia → Muse zablokowany do 2026-11-02. `muse usage --json` istnieje (1.4.14), dziś zwraca `server_sent_no_usage`.
- **Codex (Plus):** `codex app-server` → `account/rateLimits/read` podaje okno 5 h i tydzień z `usedPercent` i `resetsAt` bez tury modelu. 2026-11-01: 5 h 9 %, tydzień 78 % (reset czw. 5.11 22:06); darmowy pełny reset (tydzień + 5 h) ważny do 2026-11-30. Od 05.10 tylko trafienia okna 5 h.
- **Google AI Pro (`agy` 1.4.12):** `agy models` pokazuje tylko Gemini 3.8 Flash, Claude 4.6 i GPT-OSS (te dwa znikają 2.11); Gemini 4 Argon i Claude 5.5 wg dokumentacji Antigravity tylko na płatnym / nie-próbnym planie. `agy -p "/quota"` w trybie bez interfejsu nie działa. Druga licencja do automatycznego przełączania kont: nie kupować (brak wyboru konta w `agy`, ryzyko blokady konta wg forum).
- **Research R1–R4** (`D:\projects\DTCode\_robocze\routing-2026-11-research\`, do sprzątnięcia po zamknięciu): tańsi recenzenci tracą czułość, nie precyzję — stąd przebieg obalający P0/P1; słabe wyrocznie testowe; orkiestrator Sonnet wobec Opusa 7/2/1 przy 0,49× kosztu (źródło zewnętrzne, mała próba).
- **Muse natywnie na Windows** (`muse` 1.4.14, `%LOCALAPPDATA%\Programs\muse`): bez `--no-foreign-personal-context` sesja wczytuje globalny `~/.claude/CLAUDE.md` jako reguły i skille z `~/.claude/skills` / `~/.codex/skills` (sonda `--provider echo`, bez zużycia puli); z flagą — 0 wystąpień, MCP (5 serwerów) i 10 skilli jak w WSL.

---

## Część 1 — globalny CLAUDE.md z 2026-11-01 (dosłownie)
# Zasady globalne — dobór silnika do zadania

**Polityka nadrzędna — adaptacyjny dobór per brief (2026-10-04).**
Te reguły obowiązują wszystkie projekty DTCode i ich projektowe streszczenia
FE/BE. Skille projektowe (kanoniczne skille ADO projektów) muszą być z nimi
zgodne; rejestr `D:\projects\DTCode\Claude_Skills\docs\model-routing-evaluation.md`
jest wspólny dla projektów.
Macierz opisuje dopuszczalność i możliwości, nie stały przydział zwykłych
briefów do silnika. Architekt sam wybiera silnik, model i native effort;
nie pyta użytkownika o routing. Odpowiada za plan, samodzielny brief,
dowody i końcową akceptację. W pilotażu architektem pozostaje Opus `xhigh`.

**Dowody jakości.** Główną przesłanką są lokalne wyniki zaakceptowanych
podobnych briefów: pierwsze przejście, rundy korekt, czas do akceptacji,
potwierdzone i odrzucone znaleziska oraz wymagane testy/PRE. Publiczne
rankingi, ceny i indeksy są wyłącznie pomocniczym kontekstem; nie
rozstrzygają samodzielnie ani nie kompensują niespełnionej twardej bramki.
Bez danych lokalnych zachowujesz wymagany poziom jakości i ryzyka,
oznaczasz pewność jako niską i nie tworzysz rankingu z małej próbki.


Mam do dyspozycji **cztery niezależne silniki na czterech abonamentach** (czwarty,
Gemini, w pilocie od 2026-09-23). Przy każdym
zadaniu wymagającym pracy wykonawczej rozważam, **który z nich ma je wykonać** —
zanim zacznę robić je sam lub odruchowo sięgnę po subagenta Claude'a.

Dane do routingu: **API Artificial Analysis** —
`GET https://artificialanalysis.ai/api/v2/data/llms/models`, nagłówek
`x-api-key: <klucz w ~/.claude/CLAUDE.md; w archiwum usunięty>`. Każdy effort to osobny rekord
(`gpt-6-1-sol-high` — w AA z łącznikiem zamiast kropki; rekord bez przyrostka = najwyższy effort modelu: `max` u Claude'a, GPT i Muse, `high` u Gemini Flash); koszt zadania indeksu jest
tylko na stronie modelu (`artificialanalysis.ai/models/<slug>`).

## Budżety — cztery osobne kieszenie

| Silnik         | Abonament            | Jak liczony                                                                                                                                                                                             | Co kosztuje                          |
| -------------- | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------ |
| Claude         | Max 5× (~$100)       | okno 5 h + **jeden wspólny limit tygodniowy** na wszystkie modele i apki — **największa pula w wartościach bezwzględnych**                                                                              | model **i** effort (tokeny × cena)   |
| Muse (`muse`)  | Power Usage (189 zł/mies., od 2026-10-12; wcześniej High, $15) | **tokenami** w przesuwnym oknie 5 h **i w limicie tygodniowym z resetem w poniedziałek 00:00 UTC** (429 „Subscription quota exhausted” podaje czas resetu: 2026-10-15 i 2026-10-20 → reset pon. 00:00Z = tydzień, 2026-10-19 → reset po 19 min = okno 5 h); 20× pula planu Everyday; cennik za 1M tokenów (zrzut właściciela 2026-10-25): Spark 1.3 contributor 0,002 $ cache / 0,10 $ wejście / 0,20 $ wyjście (standard 0,15 / 1,25 / 4,25 $), Wonder 1.0 **tylko standard** 0,20 / 4,00 / 20,00 $ — trybu contributor dla Wondera nie ma, choć katalog i `model_completed.model` podają `-contributor`; Wondera Full w cenniku brak. Tydzień w liczbach (kalibracja `token-report.py` na dwóch wyczerpaniach, 2026-10-25, pewność średnia): ~21 przebiegów Wonder Full `max` (tydzień 19.10: 21 przebiegów, 100 mln tokenów) albo ~190 Sparka 1.3 `max` (tydzień 12.10: 110 przebiegów, 734 mln tokenów ≈ 60 % tygodnia) — token Full ≈ 13× Sparka contributor, przebieg Wondera ≈ 10 przebiegów Sparka (~5 % tygodnia). Katalog od 2026-10-14 (sonda wrappera): `muse-wonder-full-1.0`, `muse-wonder-1.0` (oba z 2026-10-12) i `muse-spark-1.3`, każdy z wariantem `-contributor`; efforty `minimal`–`max`; `none` CLI odrzuca, `ultra` ma zamkniętą bramkę i po cichu biegnie jako `xhigh`. Wrapper i panel nazywają linię `spark` (`-Engine spark`). Procentu zapasu CLI nie podaje (`muse` 1.4.11 nie ma polecenia zużycia) — sygnał `nieznany` do pierwszego 429, tempo pilnuje liczba przebiegów od poniedziałku (reguła 8) | model, potem kontekst; effort słabo (85–95 % tokenów to ponowny odczyt kontekstu, wyjście ~15–25 % kosztu) |
| Codex          | ChatGPT Plus ($20)   | „wiadomościami" / 5 h + tydzień, widełki per model — ale **waga wiadomości rośnie z modelem, kontekstem i effortem** (oficjalnie: „model choice, context, reasoning, tool use… all affect usage") | model **i** effort, jak w Claude     |
| Gemini (`agy`) | Google AI Pro (~$20) | Antigravity CLI, pilot od 2026-09-23; dwie pule (Gemini / Claude+GPT), każda okno 5 h + tydzień, zużycie proporcjonalne do kosztu tokenów — stan bez zużycia: `agy -p="/quota"`. 503 „Eligibility check failed" to przejściowa awaria kontroli kont Google przed turą — wrapper ponawia sam | model (effort jest w nazwie modelu) |

Limity **nie przelewają się między silnikami** — wyczerpany Muse nie uszczupla
Claude'a. Ale **wewnątrz Claude'a jest jedna wspólna pula**, obejmująca wszystkie
modele oraz przeglądarkę, apkę mobilną i Claude Code: przesiadka na słabszy model
**nie odblokowuje** limitu, który już wyczerpałem — pomaga wyłącznie niższym
tempem spalania.


### Twarde bramki — przed porównaniem kosztu lub preferencji

Jednostką decyzji jest brief wykonawczy albo recenzencki, nie work item
ADO. Najpierw opisujesz stawkę/skutki błędu, niepewność/nowość, zależności
i pliki, potrzebne narzędzia/uprawnienia/kontekst, test oracle i kryteria
akceptacji. Odrzucasz każdą parę model–native effort, która nie spełnia
któregokolwiek warunku:

- High-stakes: uwierzytelnianie i sesja, płatności, poświadczenia/PIN-y
  dostępowe, migracje danych, naliczanie wartości (punkty, nagrody, salda),
  jednorazowe kody i limity prób oraz briefy za trudne dla Sonneta
  (współbieżność, niezmienniki bezpieczeństwa, logika przekrojowa z cichym
  błędem) pozostają na `wykonawca-opus` — Opus `xhigh`. Projekt doprecyzowuje
  własną listę w swoich regułach projektowych i swoim skillu. Chodzi o pliki
  niosące niezmiennik, nie wolumen ani ekran/style/i18n bez tego
  niezmiennika. Jedyny zachowany wyjątek blokady hooka opisuje reguła 2.
  Gemini nigdy nie dostaje high-stakes; Codex nie zastępuje tu Opusa.
- Wykonawca ekranu z Figmy ma faktyczny Figma MCP i sam pobiera
  `get_design_context`. Link lub transkrypcja nie zastępują dostępu.
  Muse i Gemini odpadają; Claude lub Codex muszą mieć dostęp potwierdzony
  w konkretnej sesji.
- Narzędzia, repo FE/BE, uprawnienia i niezbędny kontekst są faktycznie
  dostępne. Wykonawca może bezpiecznie zapisać i zweryfikować własne pliki,
  a recenzent ma tylko odczyt. Zewnętrzny worker dostaje samodzielny
  brief; nie zakładasz dziedziczenia kontekstu sesji.
- Recenzent ma zdolności odpowiednie do stawki oraz inną rodzinę niż autor.
  Sonnet/Opus/Haiku/Fable to rodzina Claude; Sol/Luna/Astra to rodzina
  Codex; Muse (Wonder Full, Wonder, Spark) i Gemini to odrębne rodziny.
  Fable nie recenzuje.
  Niezależność końcowej bramki Sol (rodzina Codex) dotyczy plików niosących
  niezmiennik high-stakes: te zawsze pisze `wykonawca-opus` (wyjątek
  CZERWONEGO: Muse Wonder Full `max`), więc bramka z rodziny Codex jest wobec nich
  niezależna. Codex może pisać briefy bez niezmiennika w funkcji
  high-stakes (ekrany, szablony, style, i18n, testy bez niezmiennika);
  ich niezależność zapewnia recenzja fali z rodziny innej niż Codex.
  Bramka czyta cały diff funkcji, także te pliki, ale dla nich nie
  zastępuje recenzji fali. W funkcji high-stakes przy sygnale puli Codexa
  `nieznany` Codex dostaje co najwyżej krótkie briefy bez niezmiennika
  (≤ 5 plików, effort nie wyższy niż `high`); po jego komunikacie limitu
  przed bramką (`zablokowany`) nie dostaje kolejnych briefów tej funkcji —
  bramka ma pierwszeństwo (pula Codexa, reguła 7).
- Jeden brief obejmuje jedną warstwę, równoległe cele są rozłączne,
  a wymagane sprawdzenia są wykonalne. Obowiązują reguły 14–15.
- Model i native effort są obsługiwane przez wybrane narzędzie.
  Agent Claude'a jest nazwany, z effortem zapisanym w definicji; nie
  podstawiasz gołego `Agent` dziedziczącego effort i nie obchodzisz hooka.
- Ograniczenia skilli pomocniczych, zwłaszcza `qasphere-test-generator`,
  pozostają twarde; ogólny routing ich nie nadpisuje.

### Preferencje — wyłącznie wśród dopuszczonych kandydatów

Wybierasz wykonawcę i recenzenta per brief na podstawie lokalnych wyników
podobnego archetypu, spodziewanych korekt, czasu do akceptacji i wiarygodnego
sygnału dostępności. Złożoność, nowość i zależności wpływają na dobór effortu.
Codex jest pełnoprawnym kandydatem od planowania, bez czekania na limit
innej linii. Dotychczasowe wyniki Spark/Gemini w recenzji, Sola w researchu
i Sparka w audycie SCSS (zmierzone na Sparku 1.3, nie na Wonderze) są
preferencjami do ponownej oceny, nie wyłącznością ani automatyczną
kolejnością silników.

Dla wykonawcy i recenzenta zapisujesz linię, dokładny model + native effort,
krótkie uzasadnienie, pewność, dopuszczone alternatywy (lub jawnie brak)
i status dostępności ze źródłem i czasem sygnału. `high`, `xhigh` i `max`
różnych dostawców nie są równoważne. Nie dodajesz scoringu, wymyślonych
procentów ani sztywnego progu kosztu. Celem jest zaakceptowany wynik
w dostępnej przepustowości, nie wyczerpanie limitów lub najtańszy pierwszy
przebieg. Koszty i ograniczenia effortu poszczególnych silników poniżej
stosujesz w decyzji konkretnego briefu.

## Macierz możliwości, uprawnień i twardych ograniczeń

Wskazane efforty są natywnymi konfiguracjami danej linii. Przed wywołaniem
potwierdzasz obsługę pary i narzędzi; sama nazwa modelu nie dowodzi dostępu.
Status dostępności jest ustalany na czas decyzji wg reguły 2, nie wpisany
na stałe. Możliwość wykonania nie oznacza automatycznego przydziału.

| Linia / model / native effort | Możliwości, narzędzia i uprawnienia | Twarde bramki i rodzina recenzji | Sygnał dostępności |
| --- | --- | --- | --- |
| Sesja główna — Opus `xhigh` | plan, decyzje, briefy, WCAG/tokeny, dowody, triaż i odbiór ADO | architekt; bez kodu/testów poza regułą 11; rodzina Claude | hook Claude'a |
| `wykonawca-opus` — Opus `xhigh` | repo FE/BE i narzędzia sesji po potwierdzeniu; zapis plików niezmiennika high-stakes albo briefu za trudnego dla Sonneta | nie wolumen, ekran/style/i18n bez niezmiennika; hook; nie recenzuje Claude | hook Claude'a |
| `wykonawca` — Sonnet 5.5 `high` | Figma MCP, kontekst sesji i repo FE/BE; zapis/implementacja, inne narzędzia po potwierdzeniu | jedna warstwa; bez niezmienników wymagających Opusa; nie recenzuje Claude | hook Claude'a |
| Muse — `muse-spark-1.3-contributor`, `muse-wonder-1.0-contributor`, `muse-wonder-full-1.0-contributor`; każdy `minimal / low / medium / high / xhigh / max` (`none` odrzuca CLI, `ultra` ma zamkniętą bramkę i biegnie jako `xhigh` — wrapper odrzuca oba, 2026-10-12); para per archetyp briefu (od 2026-10-25, reguła 8): Spark `max` domyślnie (także średnia stawka i QA Sphere w funkcji high-stakes), Spark `high` operacyjnie, Wonder Full `max` tylko high-stakes w limicie Wondera (2 dziennie, 6 tygodniowo); Wonder 1.0 bez archetypu | `-Engine spark`; `-Access write`: Node z Windows przez interop, własne testy, MCP ADO/Playwright/Angular/QA Sphere/Mikrus; `-Access read`: audyt i recenzja | bez Figmy, gita i `npm install`; high-stakes tylko wyjątek reguły 2; nie recenzuje Muse (Wonder i Spark to jedna rodzina); rozłączne cele, bez limitu slotów | komunikaty wrappera/raporty (429 z resetem tygodniowym = `zablokowany` do poniedziałku 00:00Z); brak odczytu zapasu = `nieznany`; tempo — liczba przebiegów Wondera (Full i 1.0) od poniedziałku wobec limitu z reguły 8 |
| Gemini — `agy`, `gemini-3.8-flash-low`, `gemini-3.8-flash-medium`, `gemini-3.8-flash-high`; effort w sufiksie (Gemini 4 Argon poza AI Pro — `agy models`, 2026-10-12 i ponownie 2026-10-14 na `agy` 1.3.5) | Windows, zapis i własny lint/test; MCP ADO/Playwright/Angular/QA Sphere/Mikrus; `-Access read` do recenzji | nigdy high-stakes, Figma; absolutne ścieżki, jawny odczyt `AGENTS.md`; recenzja bez powłoki wg `external-workers`; nie recenzuje Gemini | komunikaty wrappera; 3 × 503 = rzeczywiste niepowodzenie, ponowna kwalifikacja |
| Codex — `gpt-6.1-sol`: `low / medium / high / xhigh / max / ultra`; `gpt-6-luna`: `low / medium / high / xhigh / max` | implementacja/testy/research; Figma i Playwright po potwierdzeniu w sesji; `-Mode review` do odczytu | pełnoprawny kandydat; implementacja i testy porcjami ≤ 5 plików, recenzji nie dzielisz na porcje (bramka końcowa z reguły 6 zawsze czyta cały diff w jednym przebiegu); nie przejmuje high-stakes Opusa (plików niezmiennika); w funkcji high-stakes tylko briefy bez niezmiennika z recenzją fali spoza rodziny Codex, przy sygnale puli `nieznany` co najwyżej krótkie (≤ 5 plików, effort ≤ `high`), po limicie przed bramką żadnych kolejnych (reguła 7); nie recenzuje Codexa; research bez poleceń powłoki | komunikaty wrappera/raporty; brak odczytu zapasu = `nieznany` |
| `tester` — Haiku 5.5 `xhigh` (od 2026-10-13, po próbie z reguły 14; wcześniej Sonnet 5.5 `medium`) | Vitest/AXE/xunit i czerwony test Buga | test przed łatką, odrębne briefy; autor łatki nie edytuje testu; rodzina Claude | hook Claude'a |
| `mechanik` — Haiku 5.5 `low` | mechaniczne klucze i18n/rename/przeniesienie pliku | nie implementacja high-stakes; rodzina Claude | hook Claude'a, zachowany wyjątek CZERWONEGO |
| `zwiadowca` — Haiku 5.5 `low` | fakty z repo przed decyzją | tylko odczyt; rodzina Claude | hook Claude'a, zachowany wyjątek CZERWONEGO |
| `audytor-a11y` — Opus `high` | delegowany audyt kontrastu/fokusu/tokenów | audyt, nie przejęcie implementacji; nie recenzuje Claude | hook Claude'a |
| QA Sphere — Muse: Spark 1.3 `max`, także w funkcji high-stakes (reguła 8, od 2026-10-25); Gemini `-Access write` gdy Muse zajęty lub z limitem | plik podglądu wg `qasphere-test-generator`; publikacja/poprawki/weryfikacja architekta skryptem `qas.py` | plik Muse → Gemini `-Access read`, plik Gemini → Muse `-Access read`; sesja nie pisze przypadków ani nie woła `create_test_case`/`update_test_case` | procedura pomocniczego skilla, ogólny routing jej nie zastępuje |
| Bramka końcowa — `gpt-6.1-sol` `max` (od 2026-10-05; Astra `max` nie mieści się w Plusie) | tylko odczyt, cały feature high-stakes po recenzjach fal, osobno FE i BE, sekwencyjnie | niezależna rodzina wobec autora plików niezmiennika (`wykonawca-opus`, przy CZERWONYM Muse Wonder Full `max`); czyta cały diff funkcji, ale dla briefów Codexa bez niezmiennika nie zastępuje recenzji fali spoza rodziny Codex; bramka reguły 6, nie zwykły przydział; nie zastępuje recenzji fal | rzeczywisty limit blokuje bramkę, bez obniżenia modelu/effortu |
| Pozostali niezależni recenzenci — Muse/Gemini/Codex z jawnie wybraną parą | odczyt repo i dowodów właściwych dla briefu | zdolność odpowiednia do stawki, inna rodzina niż autor; Fable wykluczony | kwalifikacja wg bieżącego sygnału, bez stałego fallbacku |

### Zachowane porównania i ograniczenia kosztu

Poniższe datowane pomiary, ceny i porównania pozostają kontekstem
operacyjnym o określonych modelach/effortach. Nie opisują bieżącego zapasu
abonamentu, wyniku nowego briefu ani uniwersalnej mapy modeli. Wnioski
o jakości sprawdzasz w lokalnym rejestrze. Zachowujesz ograniczenia kosztu
poszczególnych silników; wybór spośród obsługiwanych effortów uzasadniasz
dla briefu. Stałe bramki ryzyka i końcowa bramka Sol `max` mają pierwszeństwo.

Poniższe porównania cen, widełek, effortów i lokalnych wyników są danymi
historycznymi z podanych dat (w tym 2026-09-30), a nie pomiarem bieżącego
zapasu abonamentów ani automatyczną kolejnością silników. Opisane wówczas
warianty nie przydzielają zwykłych briefów. Architekt dobiera dopuszczoną
parę model–effort per brief według złożoności, niepewności, ryzyka,
dostępności, narzędzi i lokalnych wyników zaakceptowanych briefów.

**Cennik Muse i kalibracja puli (2026-10-25, najnowsze).** Właściciel:
„muse-wonder-1.0 jest BARDZO drogim modelem, możemy go używać, ale
racjonalnie — 21 przebiegów zabiło tygodniowy limit; Spark 1.3 contributor
jest bardzo tani”. Cennik za 1M tokenów (zrzut właściciela): Wonder 1.0 —
cache 0,20 $, wejście 4,00 $, wyjście 20,00 $, tryb contributor
niedostępny; Spark 1.3 contributor — 0,002 / 0,10 / 0,20 $ (standard
0,15 / 1,25 / 4,25 $); Wondera Full cennik nie podaje. Przy naszym profilu
(94–95 % tokenów to odczyt cache) token Wondera kosztuje wg cennika ~60×
tokenu Sparka contributor (cache 100×, wejście 40×, wyjście 100×). Pula
liczy łagodniej, ale rząd wielkości zostaje: `token-report.py` na dwóch
wyczerpaniach — tydzień 12.10 = 110 Sparków `max` (734 mln tokenów) +
5 Full `max` (44 mln), tydzień 19.10 = 21 Full `max` (100 mln; 16 udanych,
5 przerwanych) + 4 Sparki (5 mln) — daje token Full ≈ 13× Sparka i tydzień
≈ 100 mln tokenów Full ≈ 1,3 mld tokenów Sparka, czyli ≈ 21 przebiegów
Full albo ≈ 190 Sparka `max`. Przebieg Full kosztował 4,8–8,8 mln tokenów,
przebiegi QA Sphere 7–25 mln. Wonder 1.0 ma w puli jeden przebieg (sondę),
jego kosztu względem Full nie zmierzono, a cennik nie daje mu trybu
contributor — nie jest tańszym pośrednim szczeblem, liczysz go jak Full.
Stąd zaostrzenie reguły 8 z 2026-10-25.

**Odczyt AA z 2026-10-20 i pomiar puli Muse.** Nowych modeli
w naszych abonamentach brak (`muse-spark-open` z 2026-10-15: II 38,9, TB4
0,081 — słabszy od Sparka 1.3). AA nadal ma tylko rekordy `max` obu Wonderów
i `max`/`xhigh` Sparka — niższych effortów Muse nie mierzy. Struktura kosztu
zadania indeksu: Spark 1.3 `max` 1,60 $ (wejście 1,35 $), Wonder 4,52 $
(wejście 3,43 $, z tego zapis i odczyt cache 3,36 $), Wonder Full bez ceny;
w naszych przebiegach 85–95 % tokenów Muse to odczyt cache. Effort steruje
tylko wyjściem (15–25 % kosztu), więc **dźwignią puli Muse jest model, potem
długość kontekstu, a dopiero na końcu effort** — Spark `xhigh` oszczędza
wobec `max` 14 % za połowę TB4 (0,167 wobec 0,333). Dwa wyczerpania limitu
tygodniowego (15.10 po 110 Sparkach `max` + 5 Wonder Full `max`; 20.10 po
19 Wonder Full `max`) dają token Wondera Full ≈ 12–15× Sparka — pewność
niska, bez odczytu zapasu; szacunek „Full ≈ 3,5–4× Wondera” obalił cennik
z 2026-10-25 (akapit wyżej). Stąd podział linii Muse per archetyp
w regule 8.

**Odczyt AA z 2026-10-14.** Jedyne nowe modele w naszych
abonamentach to **Muse Wonder** i **Muse Wonder Full** (Meta, 2026-10-12;
AA ma tylko rekordy `max`; CI i TB 2.1 brak). Wonder Full: II **55,8** (≈ Opus
5.5 `xhigh` 56,0), TB4 **0,571** (= Sonnet `xhigh` i Gemini 4 Argon; Opus
`xhigh` 0,596, Sol `max` 0,561), SciCode 0,626; ceny i kosztu zadania AA nie
podaje. Wonder: II 52,4, TB4 0,520 (= Fable `max`, ≈ Sol `high` 0,515), SciCode
0,603, $4/$20 za 1M (Spark 1.3: $1,25/$4,25), **4,52 $ na zadanie** wobec
1,60 $ Sparka 1.3 `max` (II 48,1, TB4 0,333). Gadatliwość ta sama: tokenów
wyjścia na zadanie indeksu Wonder Full 53,8 tys., Wonder 54,2 tys., Spark 1.3
`max` 60,2 tys. — różnicę kosztu robi wyłącznie cena tokenu. Prędkość Wondera
113 tok/s (= Spark `max`), Full niezmierzony. Oba są w katalogu `muse` 1.4.8
na Power Usage, dostęp potwierdzony sondą wrappera (`model_completed.model`)
2026-10-14 — stąd zmiana domyślnego modelu linii Muse (reguła 8). **Gemini 4
Argon** nadal poza `agy` (1.3.5: tylko Flash 3.8, Claude 4.6, GPT-OSS).
Nowych modeli Claude'a i Codexa AA nie ma.

**Odczyt AA z 2026-10-12.** Nowy w puli Claude'a **Haiku 5.5**
(`claude-haiku-5-5`, 2026-10-07): $0,10/$0,50 do 100 tys. tokenów promptu,
$0,50/$2,50 powyżej, okno 1M, efforty `low`–`max`; II `low` 29,5 (0,024 $ na
zadanie) · `medium` 34,5 (0,047 $) · `high` 37,8 (0,079 $) · `xhigh` 41,2
(0,12 $) · `max` 43,4 (0,21 $), wobec Haiku 4.5 II 16,9 za 0,28 $. Od
2026-10-12 `mechanik` i `zwiadowca` mają go przypiętego pełnym ID (Claude Code
≥ 2.1.296 — 2.1.286 zgłasza `unrecognized_model`, liczy okno 200 tys. i alias
`haiku` daje tam Haiku 4.5). W naszym profilu Haiku `xhigh` zużywa na zadanie
~6× więcej tokenów wejścia niż Sonnet `medium`, a powyżej 100 tys. promptu
cena rośnie 5× — przewaga ceny tokenu spada z 20× do 4×; stąd próba testera
(reguła 14), nie przełączenie — zamknięta 2026-10-13: Haiku `xhigh` przejął
linię `tester` (0,60× kosztu Sonneta na brief). **Terminal-Bench 4.0** (TB4) AA policzył dla
wszystkich naszych modeli (CI i TB 2.1 modeli od 2026-09-17 nadal brak, TB 2.1
był nasycony): Sonnet 5.5 `max` 0,636 · Opus 5.5 `xhigh` = `max` 0,596
(`high` 0,566, `medium` 0,525, `low` 0,313) · Astra `max` 0,591 · Sonnet
`xhigh` 0,571 · Sol 6.1 `max` 0,561 · `xhigh` 0,540 · `high` 0,515 · `medium`
0,480 · `low` 0,308 · Fable 5.1 `max` 0,520 · Sonnet `high` 0,439 · `medium`
0,298 · `low` 0,207 · Spark `max` 0,333 · `xhigh` 0,167 · Haiku 5.5 `max`
0,328 · `xhigh` 0,293 · Gemini 3.8 Flash `high` 0,197 · Luna `max` 0,126 ·
`xhigh` 0,081. TB4 to długie zadania agentowe, a nasze briefy są krótkie
i warstwowe — lokalne wyniki (Spark przeważnie 0–1 rundy) mają pierwszeństwo;
Spark `xhigh` < `max` (2× na TB4 za +17 % kosztu) — od 2026-10-12 `max`
jest domyślnym effortem Sparka (reguła 8). AA przemierzył Sonneta 5.5: koszt zadania
`low` 0,35 $ (II 35,9) · `medium` 0,48 $ · `high` 0,88 $ · `xhigh` 2,01 $ ·
`max` 5,46 $ (wcześniej 0,59 / 1,08 / 2,74 / 7,62 $); Opus, Sol, Spark
i Gemini bez zmian. II na 1 $ (2026-10-12): Haiku 5.5 `low` 1206 · `medium`
734 · `high` 476 · `xhigh` 333 · `max` 204 · Sonnet `low` 104 · `medium` 84 ·
`high` 53 · `xhigh` 26 · `max` 10. **Gemini 4 Argon** (2026-09-30; II 52,6,
TB4 0,571, 1,99 $ na zadanie) nie jest dostępny w `agy` na AI Pro (`agy
models`, 2026-10-12: Flash 3.6–3.8, 3.1 Pro, Claude 4.6, GPT-OSS) — sprawdzam
przy kolejnym odczycie. Nowych modeli Codexa i Sparka AA nie ma.

Uzasadnienie liczbowe (Artificial Analysis, API z 2026-09-23). **Coding Index
modeli wydanych od 2026-09-17 — Opus 5.5, GPT-6 Sol, GPT-6 Luna — AA jeszcze
nie policzył** (brak Terminal-Bench, składowej o wadze 2/3: CI ≈ (2·TB +
SciCode)/3), więc nowe modele porównuję Intelligence Indexem (II) i kosztem
zadania indeksu ze strony modelu na AA (od 2026-10-12 także TB4 — odczyt wyżej). Spark xhigh: CI **76,5**, II 45,1,
305 tok/s w odczycie z 23.09, 162 z 30.09 — ok. 2× szybciej niż Opus 5.5
`xhigh` (84) i za 1/4 jego ceny tokenu, na
osobnym abonamencie. Opus 5.5 `max`: II **57,6**, najwyżej w całym
zestawieniu (Fable 5.1 `max` 53,4, Astra `max` 52,7), za **5,98 $ na zadanie**.
**Od 2026-09-28 sesja architekta biegnie na `xhigh`** (II 56,0 za 3,46 $) —
decyzja użytkownika: `max` to przerost formy nad treścią, a `modelSettings`
w `~/.claude/settings.json` i tak już tak ustawiało. `xhigh` nadal ma wyższy
II niż Fable 5.1 `max` i Astra `max`. Opus jako wykonawca
(`wykonawca-opus`, od 2026-09-25) biegnie na **`xhigh`**: między `high`
a `xhigh` SciCode rośnie o 4,6 pkt (0,604 → 0,650; II 53,6 → 56,0), między
`xhigh` a `max` już tylko o 1,9 pkt (→ 0,669; II 57,6), a koszt zadania
indeksu to 1,82 → 3,46 → 5,98 $ — kolano krzywej leży na `xhigh`. Nawet
`high` ma wyższy II niż Fable 5.1 `max` (53,4), Gemini (40,9) i Sonnet 5.5
`high` (46,7). TB4 z 2026-10-12 potwierdza wybór: `xhigh` = `max` (0,596),
`high` 0,566. GPT-6 Sol ma token tańszy niż Terra
($2/$10 wobec $2/$12) przy inteligencji Sola: `medium` **39,8** wobec 30,1
Terry `medium`, `high` **42,8** (0,37 $ na zadanie) wobec 42,3 Sola 5.6 — stąd
Sol przejmuje wszystkie role Terry. **Od 2026-09-30 role Sola biegną na
GPT-6.1 Sol (`gpt-6.1-sol`)**: ta sama cena tokenu ($2/$10), a zadanie
tańsze (`medium` 0,21 $ wobec 0,25 $, `high` 0,32 $ wobec 0,38 $; 25 M
tokenów wyjścia na indeks przy `high`, jak 6 Sol) i II wyżej o 4–8 pkt na
każdym efforcie — `low` 42,1 · `medium`
**47,8** · `high` **50,2** · `xhigh` 51,0 · `max` 51,8 (6 Sol: 33,9 · 39,8 ·
42,8 · 44,1 · 47,5); `high` ≈ Astra `high` (50,9) za 0,32 $ wobec 1,73 $
na zadanie (5,4× taniej), `max` 51,8 za 0,72 $ wobec Astry `max` 52,7 za
3,26 $ (4,5× taniej).
Widełki Plusa z odczytu 2026-09-30: 15–160 wiadomości / 5 h (6 Sol 15–150). CI i Terminal-Bench
6.1 AA jeszcze nie policzył — Astra (`max` 52,7,
CI 76,9) pozostawała w tym porównaniu twardą bramką końcową,
a przy tej różnicy kosztu 6.1 Sol `max` szedł obok niej na ograniczoną próbę;
od 2026-10-05 6.1 Sol `max` jest bramką (reguła 6 — Astra nie mieści się w Plusie). Historyczna obserwacja z 2026-09-30: przy porównaniu przelewu `wykonawca-opus` przy CZERWONYM na Sparku
`xhigh` (CI 76,5): Sol 6.1 `high` ma wyższy II (50,2 wobec 45,1), ale CI
nie ma; TB4 z 2026-10-12: Sol 6.1 `high` 0,515 wobec Sparka `xhigh` 0,167
(`max` 0,333; Muse Wonder Full `max` 0,571 — odczyt 2026-10-14). Ten benchmark nie zmienia wyjątku z reguły 2: przy CZERWONYM brief `wykonawca-opus` może zostać przekwalifikowany na Muse Wonder Full `max` (do 2026-10-12 Spark `xhigh`, do 2026-10-14 Spark `max`) albo poczekać; nigdy na Gemini, Sonneta ani Codexa, a high-stakes nie otwiera się poza tym wyjątkiem. GPT-6 Luna `xhigh` ma II 33,9 ≈ Luna 5.6
`xhigh` 34,6, ale przy 2,25× tańszym tokenie i starcie odpowiedzi 9 s zamiast
29 s. Historyczne obserwacje AA z 2026-09-30 dla zastępstw przy limicie Claude'a (Sonnet 5.5): Sol 6.1 `high` (50,2) > Sonnet 5.5 `high` (46,7, `wykonawca`);
Sol 6.1 `low` (42,1) > Sonnet 5.5 `medium` (40,7, `tester`) — **dla Luny obserwacja była odwrotna**:
`xhigh` 33,9 i `max` 37,3 były poniżej testera; w ówczesnym porównaniu koszt Sola 6.1 `low` to 0,13 $ na zadanie wobec 0,04 $ Luny
`xhigh` — ~3× więcej z puli Codexa, wciąż 4,5× mniej niż sam tester (0,59 $),
a Luna `xhigh` była w ówczesnym porównaniu obserwowana przy mechanice
jako wariant porównawczy (> Haiku 4.5: 16,9; CI 43,9). Sonnet 5.5 na efforcie: 41→47→52→56
dla medium→high→xhigh→max (Sonnet 5: 28→32→34→38) — a myślenie jest
w briefie. **II na 1 $ kosztu zadania indeksu** (od 2026-09-30 zamiast
ceny tokenu, która pomija gadatliwość — tokenów wyjścia na indeks: Sonnet 5.5
`max` 410 M, Fable 5.1 `max` 190 M, Gemini 170 M, Spark `xhigh` 140 M,
Opus 5.5 `xhigh` 100 M, Sol 6.1 `high` 25 M; ceny API): Luna `xhigh` **806**
(0,04 $) · Sol 6.1 `low` 322 (0,13 $) · `medium` 224 (0,21 $) · `high` 157
(0,32 $) · `max` 72 (0,72 $) · Sonnet 5.5 `medium` 69 (0,59 $) · `high` 43
(1,08 $) · Gemini `high` 33 (1,24 $) · Spark `xhigh` 33 (1,37 $ po cenie
standardowej; tier contributor jest 12–21× tańszy, więc realnie ~395–690) ·
Opus 5.5 `high` 29 (1,82 $) · Astra `high` 29 (1,73 $) · Opus 5.5 `xhigh` 16
(3,46 $) · Astra `max` 16 (3,26 $) · Opus 5.5 `max` 9,6 (5,98 $) · Sonnet 5.5
`max` 7,3 (7,62 $) · Fable 5.1 `max` 7,0 (7,63 $). Między abonamentami architekt kwalifikuje brief według bieżących ograniczeń i dowodów; kolejność linii w tym zestawieniu nie wybiera silnika. Historyczne porównanie nie stanowi automatycznego fallbacku.
**Pełna macierz kosztu zadania (2026-09-30, 38 rekordów: każdy effort Opusa
i Sonneta 5.5, Fable 5.1, Haiku 4.5, 6.1 Sola, Luny, Astry, Sparka 1.3
i Gemini 3.8 Flash; tabela w rozpisce).** Wnioski: (1) w puli Claude'a Opus
5.5 wypiera Sonneta 5.5 z granicy efektywności wszędzie poza `high` — Opus
`low` 42,3 za 0,55 $ wobec Sonneta `medium` 40,7 za 0,59 $, Opus `medium`
51,2 za 1,34 $ wobec Sonneta `xhigh` 51,9 za 2,74 $; przy tym samym II Sonnet
zużywa 1,7–4,7× więcej tokenów wejścia (więcej tur). Ale indeks to krótkie
zadania bez cache, a u nas 54–81 % kosztu to ponowne czytanie kontekstu po
cenie wejścia 2× wyższej u Opusa — liczone samym wejściem Opus `low` wychodzi
~1,2× Sonnet `medium`, Opus `medium` ~1,3× Sonnet `high`. Opus `medium` w linii Figmy przeszedł próbę A/B (2026-10-04…05, reguła 14):
koszt 1,36× Sonneta > progu 1,3× — zostaje Sonnet (próba zamknięta 2026-10-12). Historyczna obserwacja bez próby dla testera: Opus `low` ≈ Sonnet `medium` kosztem,
a +1,6 pkt II mieści się w szumie. Bieżący pilotaż architekta działa na Opusie `xhigh` (effort wynika z reguły 4;
obserwacja z 2026-09-30): `high` obciąłby ~5–9 % kosztu sesji architekta za −2,4 pkt II
w roli, która decyduje i waliduje.
(2) Koszt krańcowy punktu II Opusa: `low`→`medium` 0,09 $, →`high` 0,20 $,
→`xhigh` 0,68 $, →`max` 1,58 $ — największy skok przy wejściu na `xhigh`;
u nas effort to 9–18 % kosztu (reguła 15), więc to dźwignia jakości, nie
kosztu. (3) 6.1 Sol wypiera Astrę na każdym poziomie (Sol `max` 51,8 za
0,72 $ wobec Astry `medium` 49,6 za 1,54 $) — Astra broniła się policzonym CI
i próbą bramki; od 2026-10-05 bramką jest 6.1 Sol `max` (reguła 6). (4) Historyczna obserwacja AA z 2026-09-30: Gemini Flash `medium` jest o 25 % tańszy od
`high`, ale TB 83,9 wobec 87,6 — w ówczesnym porównaniu obserwowano `high`. (5) Historyczna obserwacja z 2026-09-30: Fable 5.1 `xhigh`
(CI 80,7 za 5,98 $) ≈ `max` (81,6 za 7,63 $) — przy pojedynczym wywołaniu
w ówczesnym porównaniu obserwowano `max`. (6) Historyczna obserwacja z 2026-09-30: Haiku 4.5 (16,9 za 0,28 $) — najtańsza alternatywa
w puli Claude'a kosztuje 2× (Opus `low`), obserwowana przy prostych,
walidowanych zadaniach; od 2026-10-12 zastąpiony przez Haiku 5.5 (odczyt
2026-10-12). Braki w AA (2026-10-12): Gemini Flash `low`, Spark `high` (linia
lekkich briefów nie ma pomiaru). Koszt zadania liczy
każdy model na jego własnym koszyku zadań (koszt indeksu / koszt zadania
1000–2350) — porównanie jest przybliżone.
**Od 2026-09-28 Sonnet 5.5 (`claude-sonnet-5-5`) zastępuje Sonneta 5
w 100 %** — decyzja użytkownika: szybszy i lepszy za tę samą cenę ($2/$10,
cache 0,20 $; 1M kontekstu, 128K wyjścia). `wykonawca` ma go przypiętego
pełnym ID, nie aliasem `sonnet` (`tester` do 2026-10-13, potem Haiku 5.5). Wymaga Claude Code ≥ 2.1.284
(`claude update`; w VS Code przeładować okno, żeby sesja wstała na nowym
rozszerzeniu). AA policzył Sonneta 5.5 2026-09-30 (II `medium` 40,7 ·
`high` 46,7 · `xhigh` 51,9 · `max` 56,0; CI i TB jeszcze nie). **Równy II
nie znaczy równego kosztu**: Sonnet 5.5 `max` ma II Opusa 5.5 `xhigh` (56,0),
ale zużywa 410 M tokenów wyjścia na indeks wobec 100 M, więc zadanie kosztuje
7,62 $ wobec 3,46 $ — 2,2× drożej mimo tokenu 2× tańszego. `xhigh` (51,9 za
2,74 $) przegrywa z Opusem `high` (53,6 za 1,82 $); `high` (46,7 za 1,08 $)
to najtańsze zadanie w rodzinie. W porównaniu z 2026-09-30 zestawiano `wykonawca-opus` `xhigh` i `wykonawca` `high`; to opis ówczesnego podziału, a nie niezmienny przydział zwykłych briefów. Opus `medium` (51,2 za
1,34 $) wygląda na papierze lepiej od Sonneta `high`, ale indeks AA to głównie
krótkie zadania, a nasz koszt to w 54–81 % ponowne czytanie kontekstu po cenie
wejścia 2× wyższej u Opusa (reguła 15) — sam indeks nie uzasadniał wtedy zmiany routingu bez lokalnych pomiarów na naszych briefach. Historyczny odczyt z 2026-09-30 dla porównania abonamentów obejmującego Claude, Spark i Codex: Codex
miał wówczas najmniejsze widełki w tym odczycie (Sol 6.1 15–160 wiadomości / 5 h). Historyczna obserwacja z 2026-09-16: effort na Codexie
zweryfikowany 2026-09-16 jako **stosowany**, nie tylko przyjmowany (Luna 5.6
`low` policzyła zadanie rozumowe źle, `xhigh` dobrze).

Recenzje (rollouty Codexa, 2026-09-21…23): Sol 5.6 `high` kosztował 0,6–3,5 $
i 3–23 pkt okna 5 h na recenzję, Astra `max` na całym PBI #2137 — ~7 $, 66 pkt
okna 5 h i 10 % tygodnia. Ok. 80 % kosztu recenzji to czytanie kodu (wejście),
reasoning ~9 % — **effort nie jest dźwignią kosztu recenzji, wybór diffów
jest**. Jakość: na tym samym diffie (CR #2263 BE) 2 z 3 znalezisk były wspólne,
Astra dołożyła wyścig przy limicie prób, Sol — złamanie reguły hoistingu;
po dwóch recenzjach Sola i poprawkach (PBI #2137) Astra znalazła jeszcze pięć
realnych defektów. Stąd bramka końcowa raz na feature, a nie recenzent
etapów (do 2026-10-05 na Astrze, od tego dnia na 6.1 Solu `max` — reguła 6). Spark `xhigh` ma w odczycie historycznym Coding Index Sola 5.6 `high` (76,5 wobec
77,2) i jest z trzeciej rodziny (Meta) — historyczna obserwacja do oceny per brief, bez stałego przypisania Sparka do diffów Sonneta. Gemini 3.8 Flash `high`: CI 76,3 (≈ Spark `xhigh`
76,5 i Sol 5.6 `high` 77,2), II 40,9, $0,75/$3,75 — czwarta rodzina modeli,
historyczna obserwacja do oceny per brief, bez stałego przypisania do diffów Sparka; bieżący wybór recenzenta to niezależna rodzina per brief (reguła 13). Jako wykonawca (AA, odczyt
2026-09-24): Terminal-Bench 2.1 **88 %** — najwyżej w łańcuchu poza Fable
(Sol 5.6 `high` 87, Spark `xhigh` 85, Sonnet 5 `max` 81), SciCode 57; koszt
zadania indeksu 1,24 $ mimo taniego tokenu — model gadatliwy, pulę AI Pro
zjada szybciej, niż sugeruje cena. Druga pula AI Pro (Opus 4.6 II 31,9,
Sonnet 4.6 CI 63, GPT-OSS 120B CI 30,4) jest słabsza od zastępstw na Codexie
— poza routingiem. Historyczna obserwacja: research na Gemini — próba zakończona 2026-09-24 (źródła
bez adresów). Wynik jest historycznym sygnałem i preferencją do ponownej oceny per brief, bez zakazu researchu Gemini i bez stałego przydziału do Sola `medium`.

## Twarde reguły

1. **Subagenta Claude'a wywołuję wyłącznie jako nazwanego agenta z
   `~/.claude/agents/`** (`wykonawca`, `wykonawca-opus`, `tester`,
   `mechanik`, `zwiadowca`, `audytor-a11y`). Gołe `Agent` z samym `model` **dziedziczy effort sesji** —
   narzędzie nie ma parametru `effort`, ma go tylko definicja agenta. Każde
   takie wywołanie to Sonnet lub Haiku myślący jak Opus.

2. **Sygnały dostępności i ponowna kwalifikacja po limicie.**
   Nie pytasz o ręczne `/usage`. Hook `~/.claude/bin/limity-hook.mjs`
   czyta endpoint co ≤ 90 s i dopisuje `[limity Claude]`; wrappery
   zewnętrzne dostarczają rzeczywiste komunikaty i raporty przebiegów.

   Status zapisujesz dla wybranej pary ze źródłem i czasem:
   `znany` = wiarygodny bieżący odczyt; `ostrzegawczy` = ostrzeżenie
   (np. ŻÓŁTY); `zablokowany` = blokada hooka/CZERWONY lub rzeczywisty
   limit; `nieznany` = brak wiarygodnego odczytu zapasu. Historia przydziałów
   i raport tokenów nie dają procentu pozostałego limitu. Nie wymyślasz
   procentów ani nie wymagasz jednakowego pomiaru różnych abonamentów.

   ŻÓŁTY ostrzega, nie blokuje mocnego wykonawcy na zapas. CZERWONY
   blokuje subagentów Claude'a poza `zwiadowca` i `mechanik`.
   Zachowany wyjątek `[konieczny: powód]` dla krytycznego briefu wymaga
   zgłoszenia użytkownikowi; nie rozszerzasz go ze względu na koszt.
   Przy CZERWONYM brief `wykonawca-opus` może trafić do Muse Wonder
   Full `max` albo czekać — nigdy do Gemini, Sonneta ani Codexa. Ten wyjątek
   nie otwiera high-stakes na inne linie.

   Limit albo rzeczywiste niepowodzenie nie uruchamiają stałej kolejności
   fallbacków. Odbierasz stan artefaktów, aktualizujesz sygnał (limit →
   `zablokowany`), ponownie kwalifikujesz wykonawcę lub recenzenta
   i zapisujesz nową parę model/native effort, powód, pewność i alternatywy.
   Figma nadal wymaga faktycznego MCP, recenzja innej rodziny, a testy
   właściwego oracle. Bramka Sol `max` zachowuje model i effort;
   jej limit nie uprawnia do słabszej bramki. Gemini po 3 × 503 traktujesz
   jako rzeczywiste niepowodzenie linii i ponownie oceniasz kandydatów.

   Gdy żadna bezpieczna linia nie jest dostępna, zatrzymujesz zadanie
   i zgłaszasz blokadę z brakującym warunkiem. Zmianę linii meldujesz
   jednym zdaniem. Po resecie limitu ponownie kwalifikujesz kandydatów,
   bez automatycznego powrotu do stałego przydziału.

3. **Kwalifikacja wykonawcy zamiast stałego przydziału do linii.**
   Zwykłe briefy bez niezmiennika high-stakes mogą trafić do każdej
   kwalifikującej się linii, także Codexa już w planie. Dostęp do Figmy,
   narzędzi/test oracle i kontekstu oraz uprawnienia są bramkami, nie
   argumentami do równoważenia ceną. Wykonawca ekranu sam czyta Figmę;
   Muse/Gemini dostają samodzielny tekstowy brief niewymagający makiety.

   Przydział planujesz w falach o rozłącznych plikach, jedną warstwą
   na brief. Wykonawca sprawdza tylko własne pliki i raportuje zwięźle;
   architekt odbiera rzeczywiste artefakty oraz pełne sprawdzenia fali.
   Koszt korekt i czas do akceptacji liczą się razem z kosztem pierwszego
   przebiegu. Nie traktujesz publicznego indeksu ani samej ceny tokenu
   jako dowodu jakości. Ograniczenia `external-workers` i skilli
   pomocniczych pozostają wiążące.

4. **Architekt pozostaje na Opusie `xhigh` w pierwszym pilotażu.**
   Odpowiada za dokumentację źródłową, decyzje, plan, briefy, wymagania
   narzędziowe, dowody, triaż i końcową akceptację. Nie pisze kodu/testów
   poza jednolinijkowym wyjątkiem reguły 11. Niewiadome dotyczące produktu,
   API, danych, bezpieczeństwa lub odbioru wracają do właściciela;
   pytania o wybór silnika rozstrzyga sam architekt. Zmiana routingu
   wykonawców nie zmienia architekta ani jego effortu.

5. **Start każdego subagenta Claude'a kosztuje ~58 k tokenów promptu**
   (zmierzone 2026-09-16) — drobiazgi łączę w jeden brief, nie rozsyłam
   pięciu wywołań po jednej linii.

6. **Bramka high-stakes — `gpt-6.1-sol` `max` (od 2026-10-05).**
   Fable nie recenzuje: jest z rodziny Sonneta i Opusa. Dla feature'a
   z uwierzytelnianiem/sesją, płatnościami, poświadczeniami/PIN-ami
   dostępowymi, migracją danych, naliczaniem wartości (punkty, nagrody,
   salda), jednorazowymi kodami albo limitami prób — według listy
   doprecyzowanej w regułach projektu — zachowujesz jedną końcową recenzję
   całego diffu przez `gpt-6.1-sol` `max`, po recenzjach fal i ich
   poprawkach, przed bramą potwierdzenia. Tylko odczyt i inna rodzina niż
   autor plików niezmiennika — te zawsze pisze `wykonawca-opus` (wyjątek
   CZERWONEGO: Muse Wonder Full `max`). Briefy Codexa bez niezmiennika w tej funkcji
   bramka też czyta, ale dla nich nie zastępuje recenzji fali z rodziny
   innej niż Codex (reguły 7 i 13). Recenzji nie dzielisz na porcje;
   bramka końcowa zawsze czyta cały diff w jednym przebiegu.

   Koszt wejścia (recenzja to w ~80 % czytanie kodu) i dotychczasowe
   lokalne znaleziska uzasadniają bramkę raz na feature, nie na etap.
   Przy dużym diffie bramka idzie osobno na każde repozytorium (FE, BE),
   sekwencyjnie — każde w całości, w jednym przebiegu. Nie obniżasz jej
   modelu ani effortu dla oszczędności ani po limicie. Twarda bramka nie
   staje się automatycznym wyborem Sola `max` dla zwykłych briefów.

   **Dlaczego nie Astra (decyzja właściciela 2026-10-05).** `gpt-6-astra`
   `max` nie mieści się w ChatGPT Plus: widełki 5–45 wiadomości / 5 h
   (Sol 6.1: 15–160), a 2026-10-05 jeden przebieg Astry `max` na 88 plikach
   FE wyczerpał okno 5 h po 6 minutach, bez raportu (wcześniej Astra ∥ Sol
   na 195 plikach BE — po 13 minutach). 6.1 Sol `max` ma II 51,8 za 0,72 $
   na zadanie wobec Astry `max` 52,7 za 3,26 $ (AA, 2026-09-30). Próba
   Astra/Sol z 2026-09-30 jest zamknięta jako niewykonalna na Plusie.
   Gdy Codex jest zablokowany limitem, bramka czeka na reset; 2026-10-05
   (PBI #1604 + #2370) właściciel zlecił jednorazowo bramkę na Sparku `max`
   — to decyzja dla tej funkcji, nie zastępstwo z reguły.

7. **Codex — dopuszczalny od planowania, z kosztem i effortem per brief.**
   `gpt-6.1-sol` obsługuje natywne `low/medium/high/xhigh/max/ultra`,
   a `gpt-6-luna` `low/medium/high/xhigh/max`; potwierdzasz obsługę
   w danym narzędziu. Nie wysyłasz nieobsługiwanego effortu, nie utożsamiasz
   go z Claude'em/Muse/Gemini i nie wybierasz niższego effortu
   wbrew stawce. Zachowane porównania kosztu Sola/Luny oraz próbę
   researchu stosujesz jako ograniczone dane, bez automatycznego
   `research → Sol medium` ani `recenzja → Sol high`.

   Implementacja/testy/research/audyt i recenzja są dopuszczalne po
   kwalifikacji; implementację i testy dzielisz na porcje ≤ 5 plików.
   Recenzji nie dzielisz na porcje; bramka końcowa z reguły 6 zawsze czyta
   cały diff w jednym przebiegu. Figma/Playwright wymagają
   potwierdzonego dostępu. Research bez poleceń powłoki, recenzja
   `-Mode review` tylko do odczytu, nie własna rodzina. Codex nie
   przejmuje high-stakes wymagającego Opusa: pliki niosące niezmiennik
   zawsze pisze `wykonawca-opus` (wyjątek CZERWONEGO: Muse Wonder Full `max`), więc
   końcowa bramka Sol z rodziny Codex jest wobec nich niezależna.
   W funkcji high-stakes Codex może pisać briefy bez niezmiennika (ekrany,
   szablony, style, i18n, testy bez niezmiennika); ich niezależność
   zapewnia recenzja fali z rodziny innej niż Codex. Bramka czyta cały
   diff funkcji, także te pliki, ale dla nich nie zastępuje recenzji fali.
   Limit powoduje ponowną kwalifikację wg reguły 2, nie z góry wskazaną
   słabszą linię. Adapter Codexa zachowuje własne ograniczenia narzędzi.

   **Pula Codexa.** Codex działa na ChatGPT Plus — najmniejszej puli
   (bramka Astra `max` na PBI #2137 zjadła ~66 pkt okna 5 h i ~10 %
   tygodnia, a 2026-10-05 jeden przebieg Astry `max` wyczerpał okno po
   6 minutach — stąd bramka na Solu, reguła 6). Sygnał puli Codexa jest zwykle `nieznany` (wrapper nie podaje
   zapasu) — nie szacujesz procentu z historii ani z ceny. W funkcji
   high-stakes przy sygnale `nieznany` Codex dostaje co najwyżej krótkie
   briefy bez niezmiennika (≤ 5 plików, effort nie wyższy niż `high`);
   dłuższe lub cięższe idą do innej dopuszczonej linii. Po pierwszym
   komunikacie limitu Codexa przed bramką (sygnał `zablokowany`) nie
   przydzielasz mu kolejnych briefów tej funkcji — bramka ma pierwszeństwo.
   Ogólnie przy kwalifikacji Codexa liczysz zużycie jego puli: bez długich
   przebiegów i bez wysokich effortów nieuzasadnionych briefem.

   **Zachowane ograniczenia i konfiguracja CLI Codexa.** Poniższe
   informacje techniczne pozostają w mocy; opis domyślnej konfiguracji
   CLI nie przydziela briefu do modelu. Architekt zapisuje jawnie wybraną
   obsługiwaną parę model/native effort po kwalifikacji.

   Obsługiwane efforty Codexa, zgodnie z `worker-run.ps1`: nazwy effortów to `minimal`, `low`, `medium`, `high`, `xhigh`, `max` i `ultra`, lecz żaden model GPT-6 nie wspiera `minimal`; Sol/Astra
   (GPT-6.1 Sol, GPT-6 Sol i GPT-6 Astra) — `low`, `medium`, `high`,
   `xhigh`, `max` i `ultra`; Luna (GPT-6) — `low`, `medium`,
   `high`, `xhigh` i `max`.
   Dla par wymienionych w tabeli wrapper odrzuca nieobsługiwany effort przed startem; dla sluga spoza tabeli ostrzega bez lokalnej weryfikacji. Historyczna obserwacja z 2026-09-30: Luna `max` (II 37,3 ≈ Sonnet 5 `max` 38,2)
   była obserwowana jako opcja per zadanie, gdy poprawność ważniejsza niż ~100-sekundowy start. Codex jest dopuszczony do zwykłych briefów. Architekt kwalifikuje
   każdy brief i wybiera
   dopuszczoną parę model–effort według jego złożoności, niepewności,
   ryzyka, dostępności, narzędzi i lokalnych wyników zaakceptowanych briefów. Historyczny odczyt widełek Plusa / 5 h (oficjalne, odczyt 2026-09-30): Luna
   350–3000 · Sol 6.1 15–160 · Astra 5–45; `gpt-6-sol` (15–150) w tym odczycie historycznym. Macierz pilotażu wymienia tylko 6.1 Sol/Lunę jako zakres wybranej macierzy kandydatów, nie jako ograniczenie adaptera — adapter obsługuje także `gpt-6-sol` i linię GPT-5.6. **GPT-6 wymaga Codex CLI ≥ 0.155**
   — na 0.153.4 API odrzuca model komunikatem „not supported when using Codex
   with a ChatGPT account" (zmierzone 2026-09-23); `gpt-6.1-sol` przyszedł
   w katalogu klienta 0.159.2 i na nim działa (test 2026-09-30), 0.156.1
   nie sprawdzony.

8. **Muse — model i effort per archetyp briefu (od 2026-10-20,
   zaostrzone 2026-10-25).** Właściciel 2026-10-20: „wypłaszczyć, żeby nie
   zabijać limitu pierwszego dnia i używać rozumowania tylko tam, gdzie
   trzeba” — tydzień od 19.10 wyczerpał się po ~25 h na 21 przebiegach
   Wondera Full `max`. 2026-10-25: Wonder jest „BARDZO drogi — możemy go
   używać, ale racjonalnie”, a Spark 1.3 contributor „bardzo tani” (cennik
   i kalibracja puli — akapit „Cennik Muse” wyżej). Linia Muse ma dwa
   szczeble kosztu, bez pośredniego: Spark contributor (~0,5 % tygodnia na
   przebieg) i Wonder (~5 % tygodnia na przebieg, Full i 1.0 tak samo).
   Parę wyznacza archetyp briefu:

   | Archetyp briefu w linii Muse | Para | Dowód |
   | --- | --- | --- |
   | Wyjątek CZERWONEGO (plik niezmiennika `wykonawca-opus`); recenzja fali plików niezmiennika high-stakes | Wonder Full `max`, w limicie Wondera (niżej) | najbliżej Opusa `xhigh` (TB4 0,571 wobec 0,596); 8 recenzji 15–20.10: potwierdzone P1 (2722-BE-1a, 2747-R1, R1F), 0 obalonych P0/P1 |
   | Implementacja bez niezmiennika (ekran bez Figmy, serwis, BE CRUD, testy), złożony brief bez niezmiennika, rewizje dokumentacji, audyt SCSS, QA Sphere (także w funkcji high-stakes), korekty `-K`, ponowna recenzja poprawek, recenzja niskiej i średniej stawki | Spark 1.3 `max` | 12–14.10: 110 przebiegów, briefy 0–1 rundy z wykonania (2705-F1a/F1b/F2a/F4, 2694-T1/T2); Full w QA Sphere, dokumentacji i warstwie widoku 15–20.10 dał ten sam wynik za ~10× puli |
   | Operacyjne: worker przeglądarki (`pwcli`), zakup na PRE, pozycje ADO, korekta z gotową treścią (≤ 3 pliki) | Spark 1.3 `high` | mało rozumowania; przegląd 1: `high` 0,35 rundy z wykonania, mediana 4 min |
   | Sonda dostępu, podbicie wersji | Spark 1.3 `low` | — |

   **Wonder 1.0 nie ma archetypu.** Cennik nie daje mu trybu contributor
   (standard 4 / 20 $ za 1M, ~60× Sparka contributor przy naszym
   profilu), a pula nie pokazała, że jest tańszy od Full — za tę samą cenę
   bierzesz silniejszego Full. Wonder 1.0 przydzielasz tylko z powodem
   zapisanym w briefie i rejestrze; liczy się do limitu jak Full.

   Parę wyższą niż w tabeli bierzesz tylko z powodem zapisanym w briefie
   i we wpisie rejestru (np. Spark `high` → `max` po `NEED_FALLBACK`/`LOOP`
   przeglądarki, Spark → Wonder Full przy recenzji, której stawka okazała
   się high-stakes). Effort Muse to słaba dźwignia puli (odczyt AA
   2026-10-20): oszczędzasz modelem i krótszym briefem (reguła 15), nie
   zejściem z `max` na `xhigh`. Spark zawsze z sufiksem `-contributor` —
   `muse-spark-1.3` bez niego kosztuje wg cennika 12–75× więcej.

   **Limit Wondera i tempo tygodnia.** Tydzień ≈ 21 przebiegów Wondera
   ≈ 190 przebiegów Sparka `max` (1 Wonder ≈ 10 Sparków). Wonder — Full
   i 1.0 razem, łącznie z przebiegami przerwanymi — dostaje najwyżej
   **2 przebiegi na dzień roboczy i 6 na tydzień** (~30 % puli); reszta
   (~130 przebiegów) zostaje dla Sparka. Przed przydziałem pary Wonder
   sprawdzasz przebiegi od poniedziałku 00:00 UTC (polecenie w skillu
   `external-workers`). Po limicie recenzja plików niezmiennika idzie do
   innej dopuszczonej rodziny (Sol `high` z uwagą na pulę Codexa przed
   bramką, reguła 7) albo czeka na następny dzień; wyjątek CZERWONEGO
   czeka. Brief Wondera trzyma kontekst krótko — diff plików niezmiennika
   i ich specyfikacja, bez przeglądu całego repo (przebieg Full kosztował
   4,8–8,8 mln tokenów). To szacunek z dwóch wyczerpań, nie procent zapasu
   — po 429 obowiązuje reguła 2, a 429 z resetem w poniedziałek 00:00Z
   oznacza `zablokowany` do resetu. Pliki niezmiennika high-stakes poza
   wyjątkiem CZERWONEGO nadal pisze wyłącznie `wykonawca-opus` (decyzja
   właściciela 2026-10-12) — wyższy II Wondera Full nie otwiera
   high-stakes. Ograniczenia narzędzi/uprawnień macierzy pozostają twarde;
   brak Figmy nie jest kosztem do skompensowania.

   Ocena po 10–15 istotnych briefach Muse w tym podziale: czy tydzień
   dociąga do niedzieli, ile przebiegów Wondera zużył wobec limitu, rundy
   z wykonania per para (wobec Sparka `max` 12–14.10 i Wondera Full
   15–20.10), potwierdzone i obalone P0/P1 Sparka `max` w recenzjach
   średniej stawki i w QA Sphere funkcji high-stakes (wobec Wondera Full
   15–20.10).

   Historia: od 2026-10-12 domyślny był Spark 1.3 `max` (TB4 0,333 wobec
   `xhigh` 0,167, II 48,1 wobec 45,1, ~17 % więcej tokenów, ~2× wolniej);
   2026-10-14…19 Wonder Full `max` w każdej roli (właściciel: „użyjmy
   nowego Muse Wonder”). Bilans 15–20.10: recenzje plików niezmiennika
   uzasadniły Full (potwierdzone P1); QA Sphere, rewizje dokumentacji, PRE,
   przeglądarka i warstwa widoku dały ten sam wynik, który Spark `max`
   dawał 12–14.10 (0–1 rundy), za ~10× puli na przebieg. 2026-10-20…24
   Wonder 1.0 `max` miał średnią stawkę i QA Sphere funkcji high-stakes
   (założenie: token ~3,5–4× tańszy od Full) — bez ani jednego przebiegu,
   bo pula była zablokowana do 26.10; cennik z 2026-10-25 obalił założenie
   i te archetypy przeszły na Sparka `max`.

9. **Wynik obcego silnika zawsze waliduję** — czytam diff, uruchamiam `lint`,
   testy i build. Raport workera **nie jest dowodem** (zasada „evidence closes
   a task" obowiązuje tu podwójnie).
10. **Brief dla workera musi być samowystarczalny.** Muse i Codex startują bez
    kontekstu rozmowy. Braku kontekstu nie nadrobią domysłem — zrobią coś innego.
11. Jeśli zadanie jest **pytaniem, jednolinijkową zmianą albo czymś, gdzie
    napisanie briefu kosztuje więcej niż wykonanie** — robię je sam. Routing nie
    jest obowiązkiem delegowania.
12. **Zmiana pary po limicie lub niedostępności.** Architekt sam ponownie
    kwalifikuje brief i wybiera dopuszczoną parę model–effort, uwzględniając
    złożoność, niepewność, ryzyko, aktualną dostępność, faktyczne narzędzia
    i lokalne wyniki zaakceptowanych briefów oraz wszystkie twarde bramki.
    Melduje zmianę jednym zdaniem i nie pyta użytkownika o routing.
    Brak dopuszczonej pary oznacza blokadę briefu, nie obejście ograniczeń.

13. **Niezależna recenzja po każdej fali, adaptacyjny wybór recenzenta.**
    Przed rozpoczęciem zależnej fali kwalifikujesz i wybierasz recenzenta
    per brief: tylko odczyt, właściwy kontekst/narzędzia, zdolność odpowiednia
    do stawki oraz inna rodzina niż autor. Wyższa stawka wymaga wyższej
    klasy recenzji. Przy niskiej stawce preferujesz Sola `high` albo
    Gemini `high` przed Muse (decyzja właściciela 2026-10-12 po
    przeglądzie 1: Spark `xhigh` zgłaszał najwięcej P0/P1 do obalenia —
    43 w 31 recenzjach; Wonder Full w 8 recenzjach 15–20.10 nie zgłosił
    P0/P1 do obalenia, ale przy niskiej stawce preferencja zostaje ze
    względu na tygodniową pulę Muse); przy wyższej stawce Muse jest
    kandydatem z parą z tabeli reguły 8 — Wonder Full `max` dla plików
    niezmiennika (w limicie Wondera), Spark `max` dla średniej stawki
    (od 2026-10-25; wcześniej Wonder `max`) — preferencja wśród
    dopuszczonych, nie stała kolejność. Sol jest kandydatem bez
    oczekiwania na limit, ale nie recenzuje Codexa; Muse nie recenzuje
    Muse (Wonder i Spark to jedna rodzina), Gemini nie recenzuje Gemini,
    a Fable nie recenzuje wcale. W mieszanej fali dzielisz zbiory zmian
    per autor i dla każdego zapewniasz inną rodzinę. Nie ograniczasz
    liczby potrzebnych recenzji; nie dublujesz ich równolegle.

    Model/native effort, uzasadnienie, pewność, dopuszczone alternatywy
    i status dostępności zapisujesz również dla recenzenta. Limit recenzenta
    prowadzi do ponownej kwalifikacji wg reguły 2; brak niezależnej
    bezpiecznej linii jest blokadą. Publiczny ranking ani historyczna
    przewaga Spark/Gemini nie tworzą wyłączności lub stałego fallbacku.

    Brief recenzenta wymaga sprawdzenia scenariusza P0/P1 przed zgłoszeniem.
    Architekt weryfikuje znaleziska względem repo i wymagań, sprawdza
    rzeczywisty diff, testy, format, build oraz wymagane dowody po fali.
    Raport wykonawcy/recenzenta sam nie dowodzi ukończenia. Poprawki wracają
    do autora, o ile nadal się kwalifikuje; w przeciwnym razie oceniasz
    kandydatów ponownie. Odbiór poprawki pozostaje odpowiedzialnością
    architekta. Okresowa ocena routingu nie zastępuje recenzji kodu.

    Istotne briefy zapisujesz w `docs/model-routing-evaluation.md`
    w repo `Claude_Skills`; pola i szablon wpisu wg sekcji 3–4
    `docs/model-routing-evaluation.md`. Bez promptów, diffów, danych
    osobowych, poświadczeń i surowych tokenów.
    Tokeny pozostają w raporcie per ADO. Mechaniczne drobiazgi nie
    wymagają wpisu. Pierwszy przegląd po 10–15 istotnych briefach,
    kolejne po 10–15 lub istotnej zmianie modeli/pomiaru limitów;
    dodatkowy po istotnym błędzie lub kilku kosztownych poprawkach.
    Oceniasz per archetyp; mała próbka nie ustanawia rankingu.

    Zachowane datowane wyniki poniżej są materiałem do oceny lokalnej,
    nie uniwersalnym przypisaniem recenzenta.

    Historyczny wynik próby recenzji (2026-09-23, 3 etapy: PBI #2282 + DomSztukiFE ×2):
    w tej próbie Spark recenzował diffy Sonneta/Codexa, a Gemini — diffy Sparka; Sol
    nie dublował ich na tych plikach (w tej próbie Sol miał trudny research, bramkę Astry
    i przelew). Obaj próbowani nie przegapili żadnego P1 Sola i znaleźli więcej
    realnych defektów, ale produkują fałszywe P0/P1 (Spark 5, Gemini 2) —
    brief recenzenta wymaga sprawdzenia scenariusza P0/P1 przed zgłoszeniem,
    a architekt obala każde P0/P1 jednym poleceniem przed poprawką.
    To wynik historyczny bez obecnej wyłączności: bieżący wybór recenzenta to niezależna rodzina wybrana per brief (reguła 13).
    Historyczny wynik próby researchu (2026-09-24, audyt landingu DTCode): warunek
    powrotu spełniony — raport trendów podał statystyki konwersji ze źródłem
    w postaci gołej domeny (medium.com, unbounce.com, nngroup.com), a 2 z 5
    sprawdzonych nagród Awwwards miały zły adres lub datę; raport techniczny
    był rzetelny. Research Gemini z 2026-09-24 jest historycznym sygnałem jakości,
    preferencją do ponownej oceny per brief — bez zakazu researchu Gemini
    i bez stałego przydziału rutynowego researchu do Sola `medium`.
    Historyczna obserwacja audytu SCSS na Sparku — 1 przebieg bez
    pominiętego pliku, próba nadal ograniczona.

14. **Fale o rozłącznych celach i zachowane limity równoległości.**
    Architekt dzieli plan na `etap → fala → brief → linia`, dopisując
    model/native effort, powód, pewność, alternatywy i dostępność wykonawcy
    oraz recenzenta. Liczba briefów per linia opisuje obciążenie, nie
    poprawność planu. Nie rozdzielasz mechanicznie „FE do Sonneta,
    BE do Muse, i18n do Gemini”; kandydatów wybierasz wg bramek
    i dowodów danego briefu. Ekran high-stakes bez niezmiennika jest
    osobnym briefem od pliku niezmiennika wymagającego Opusa.

    Briefy jednej fali wysyłasz naraz, subagentów i wrappery w tle,
    każde osobnym wywołaniem wrappera, bez `Start-Job`. Cele/pliki
    nie mogą się nakładać. Zachowujesz najwyżej ~4 briefy z pętlą
    testów jednocześnie, do ~10 briefów na falę i rezerwę na 2–3 korekty.
    Muse bez limitu slotów nie omija rozłączności ani limitu pętli testów.

    Wykonawcy sprawdzają własne pliki, z cichym wyjściem i zwięzłym
    raportem: `npx --no-install eslint <pliki>`,
    `npx --no-install prettier --check <pliki>`,
    `ng test --include <spec>`. Zakaz gita zmieniającego stan,
    `npm install`, `npm run lint:fix`, `npm run format` i
    `npm run build`; przy > 1 wykonawcy BE także zakaz
    `dotnet build`/`dotnet test`. Brief każdej linii mówi to wprost,
    również nadpisując „Finishing Every Implementation” dla Claude'a.
    Architekt wykonuje pełną walidację po fali i odbiera niezależną
    recenzję przed zależną falą.

    Tory poboczne (Figma, dokumentacja, ADO) ruszają, gdy gotowa jest
    decyzja, od której zależą, i ich cele są rozłączne. Aktualizacja
    dokumentacji przy zmianie zachowania/API jest obowiązkowa.
    Wykonawcę dobierasz do briefu; Figma wymaga właściwego MCP,
    QA Sphere osobnej procedury. Samodzielne briefy nie polegają na
    kontekście głównej sesji. Równoległe operacje na jednej stronie
    przeglądarki/sekcji Figmy nie są rozłączne; weryfikujesz
    `location.href` przed każdym zrzutem.

    **Próby ograniczone.** Poniższe datowane warunki, modele/efforty
    i porównania kosztu dotyczą tylko opisanych prób, nie wszystkich
    briefów danej linii. Nie rozszerzają dostępu MCP, nie zmieniają
    architekta pilotażu i nie zastępują odbioru artefaktów.

    **Próba A/B linii Figmy — zamknięta 2026-10-12, zostaje Sonnet.**
    `wykonawca` (Sonnet 5.5 `high`) wobec Opusa 5.5 `medium`, po 3 briefy
    (PBI #1603/#2369, stały recenzent Spark `xhigh`): Sonnet 4,71 $/brief,
    1,67 rundy, 4,0 defektu; Opus `medium` 6,42 $/brief (1,36× > progu
    1,3×), 1,0 rundy, 2,67 defektu. Decyzja właściciela wg kryterium
    ustalonego przed próbą; agent `wykonawca-opus-medium` przeniesiony do
    `~/.claude/agents-archiwum/`. Dane: rejestr (wpisy 1603-FE-2…K-1)
    i pamięć `proba-ab-linii-figmy`.

    **Próba testera na Haiku 5.5 — zamknięta 2026-10-13, Haiku przejmuje
    linię `tester`.** `tester` (Sonnet 5.5 `medium`) wobec `tester-haiku`
    (Haiku 5.5 `xhigh`), po 3 briefy (PBI #2705, #2715, #2473; stały
    recenzent Spark `max`): Sonnet 4,08 $/brief, 1,33 rundy, 10,3 realnego
    defektu; Haiku 2,44 $/brief (0,60× ≤ progu 0,75×), 1,00 rundy, 10,3
    defektu. Kryterium ustalone przed próbą spełnione; od 2026-10-13
    `tester` biegnie na Haiku 5.5 `xhigh`, stary agent (Sonnet) i agent
    próby `tester-haiku` przeniesione do `~/.claude/agents-archiwum/`.
    Zastrzeżenia do obserwacji w kolejnych briefach: w próbie nie było
    briefu Buga (warunek „fałszywy czerwony” niesprawdzony), Haiku miał
    3 P1 fałszywej zieleni wobec 2 u Sonneta (wszystkie w jednym briefie),
    a 2 z 3 jego briefów przekroczyły 300 tys. kontekstu i szły
    z kontynuacją (koszt wliczony). Dane: rejestr (wpisy 2705-BT-1/2,
    2715-T1a/b, 2473-T-1) i pamięć `proba-testera-haiku`.

15. **Długość kontekstu to główny koszt w puli Claude'a** (pomiar
    2026-09-28, transkrypty 09-18…28, koszt w cenach API): 54–81 % kosztu
    każdej linii to ponowne czytanie kontekstu przy każdym wywołaniu
    narzędzia, a wyjście, na które działa effort, to tylko 9–18 %. Przebiegi
    dobijające do 700–970 tys. tokenów kosztowały po 40–98 $; średni
    przebieg `wykonawca-opus` 31,7 $, `wykonawca` 14,7 $. Stąd:
    - jeden brief = jedna warstwa (slice BE albo ekran FE albo testy), cel
      ≤ ~150 wywołań i ≤ ~300 tys. kontekstu; większą pracę dzielę na
      briefy w fali — koszt rośnie mniej więcej z kwadratem długości
      przebiegu, więc dwa krótsze kosztują razem mniej niż jeden długi;
    - brief każe uruchamiać sprawdzenia z cichym wyjściem (same błędy), bez
      zrzucania całych plików i pełnych logów do kontekstu;
    - **Weryfikacja w przeglądarce — najpierw `browser-check`** (od
      2026-10-04, decyzja użytkownika; projekty z UI webowym): zrzuty 2×2
      i przejścia opisane w scenariuszu JSON robi architekt narzędziem
      `D:\projects\DTCode\Claude_Skills\browser-check`. Scenariusz to plik
      sesji — specyfikacja odbioru z planu, nie test w repo produktu (E2E
      prowadzi kto inny; Playwright tylko do ręcznego odtworzenia, nigdy
      testy E2E w kodzie) i nie zastępstwo czerwonego testu jednostkowego
      Buga — chyba że błąd widać wyłącznie w przeglądarce. Tryb
      `matrix` bez modelu, tryb `flows` z Jev (TypeSafe, poza abonamentami;
      w tekście strony maskowane są sekrety, e-maile i telefony, reszta
      tekstu i `testData` idą jawnie — `testData` tylko syntetyczne).
      Werdykt: asercje, PNG oglądane przez architekta i błędy konsoli/sieci
      z raportu; PASS bez żadnej akcji (`passedWithoutActions`) to wada
      scenariusza, nie dowód. Pomiar 2026-10-04, te same 5 przejść: 18 s
      wobec 149 s Sparka przez MCP, ~100× mniej tokenów. Pełny triaż wyników
      — skill projektu. **Worker przeglądarkowy** wchodzi dopiero, gdy raport
      nie rozstrzyga (np. `NEED_FALLBACK`, `LOOP`, `MAX_STEPS`, wynik
      powtórzony po jednej powtórce) albo dla interakcji spoza scenariusza:
      architekt wybiera go per brief (Muse, Gemini lub Codex z faktycznie
      potwierdzonym narzędziem, bez stałej trasy), licząc wzrost kosztu
      kontekstu powodowany zrzutami; jego brief dziedziczy zakazy scenariusza
      i zakaz akcji nieodwracalnych. **Od 2026-10-12 (decyzja użytkownika)
      tam, gdzie działa, steruje przez Playwright CLI**
      (`Claude_Skills/browser-check/pwcli`, opis i sekcje briefu
      w `CLI-WORKER.md`): łączy polecenia w jednym wywołaniu powłoki
      i celuje `find` / `--raw eval` zamiast pełnych snapshotów. Pomiar
      2026-10-12 (Spark `max`, 5 przejść, 2 przebiegi na ramię, 30/30 PASS):
      CLI 0,59–0,64 mln tokenów wejścia i 18–19 tur wobec MCP 1,83–2,25 mln
      i 37–42 tur; MCP z tą samą instrukcją oszczędzania — 1,77–2,16 mln
      i 43–50 tur, więc zysk daje łączenie poleceń, nie sam zakaz
      snapshotów. CLI działa dziś tylko w linii Muse: Gemini (`agy`) ubija
      demona sesji po każdym wywołaniu powłoki, a piaskownica Codexa blokuje
      `%LOCALAPPDATA%\ms-playwright` — tam zostaje Playwright MCP
      z `--isolated`. Różnica kosztu jest argumentem przy kwalifikacji
      linii, nie stałą trasą.
      Subagenci Claude'a zrzutów nie wykonują (koszt kontekstu). Sesji
      przeglądarki nie wolno współdzielić równolegle (osobna `-s=<nazwa>`
      w CLI, osobny przebieg MCP); przed każdym zrzutem sprawdź
      `location.href`.
    - **strażnik kontekstu subagentów** (od 2026-09-28, hook PostToolUse
      `~/.claude/bin/kontekst-hook.mjs`, progi w nim): przy 300 tys.
      (miękko, raz) subagent kończy normalnie, jeśli zostało ~20 wywołań,
      inaczej domyka bieżącą jednostkę pracy i oddaje raport przekazania;
      przy 450 tys. (twardo, powtarzane co +50 tys.) nie zaczyna nowej
      jednostki. Nikogo nie przerywa w pół kroku — złoty środek między
      kosztem a jakością (decyzja użytkownika: „bez utraty jakości”).
      Raport przekazania waliduję jak każdy wynik (diff zrobionego), a resztę
      zlecam **świeżemu agentowi tej samej linii**: pierwotny brief + raport
      przekazania (decyzje i pułapki dosłownie) + „nie powtarzaj zrobionego,
      zacznij od sprawdzenia stanu poleceniem X”. Dziennik:
      `~/.claude/limity/kontekst.jsonl`. **Ocena jakości:** rundy korekty
      briefów z kontynuacją wobec briefów bez niej (dane jak w próbie fal);
      jeśli kontynuacje wymagają więcej poprawek, podnoszę progi, zamiast
      je utrzymywać. Progi zależą od okna modelu: min(300 tys., 60 % okna)
      i min(450 tys., 80 % okna) — Haiku 4.5 (okno 200 tys.) dostaje
      120/160 tys., Sonnet, Opus i Haiku 5.5 (1M) 300/450 tys.;
    - **workerów zewnętrznych strażnik nie widzi** (osobny proces, bez
      hooka) i według pomiaru go nie potrzebują (09-14…28,
      `python ~/.claude/bin/kontekst-workerow.py`): Spark — mediana
      100 tys., p90 182 tys., > 300 tys. w 1 na 186 przebiegów (okno 1M,
      własna kompakcja `--context-compaction-*` na domyślnych progach);
      Gemini — mediana 144 tys., p90 244 tys., 1 na 72; Codex ma okno
      258 tys. i kompaktuje sam (maks. 238 tys.). Ich pilnuje podział briefu
      z pierwszego punktu; pomiar powtarzam przy ocenie etapów, a próg
      w wrapperze dokładam dopiero wtedy, gdy przebiegi > 300 tys. przestaną
      być wyjątkiem;
    - `autoCompactWindow: 400000` w `~/.claude/settings.json` ma kompaktować
      sesję główną przy ~400 tys. — **niepotwierdzone**: sesja, w której go
      dopisano, skompaktowała się przy 577 tys.; sprawdzam w nowej sesji
      (`compact_boundary.preTokens` w transkrypcie). Subagentów pilnuje
      strażnik, nie kompakcja (domyślna kompakcja subagenta przyszła przy
      956 tys. i jest stratnym streszczeniem, nie przekazaniem);
    - raport wykonawcy jest zwięzły (co zmienione, dowody, odchylenia), bez
      wklejonego diffu — diff czytam sam, celowo i tylko potrzebne pliki.

Mechanika wywołań — komendy, tłumaczenie ścieżek, szablon briefu, pułapki:
skill **`external-workers`**.

**Wspólna sekcja w projektach (od 2026-09-28, decyzja użytkownika: wszystkie
projekty DTCode mają ten sam routing i zasady).** Każdy projekt ma w plikach
reguł identyczną sekcję „## Working Mode — Orchestrator + Subagents (both
stacks)” — angielskie streszczenie tego pliku. Źródło:
`D:\projects\DTCode\ZebraniFE\.claude\CLAUDE.md`; po każdej zmianie routingu
tutaj poprawiam ją tam i uruchamiam `python ~/.claude/bin/sync-routing.py`
(`--check` tylko sprawdza), potem commit i push we wszystkich repo. Progów
hooka sekcja nie powtarza — odsyła do reguły 2. Skrypt ostrzega, gdy
`AGENTS.md` przekroczy 64 000 B (limit `muse`; ZebraniFE jest najbliżej).
**Skrypt nie obejmuje skilla `implement-ado-feature-zebrani`** — jego
źródło (`D:\projects\DTCode\Claude_Skills\Implement ADO Feature – Zebrani\SKILL.md`,
Fazy 1, 2 i 4b) niesie routing i po każdej zmianie tutaj poprawiam je ręcznie,
potem commit i push w `Claude_Skills`. Loadery w repo projektu (wzorzec
`implement-ado-feature-loader Zebrani.md`, kopie w ZebraniFE i ZebraniBE) są
celowo neutralne silnikowo i przy zmianie routingu ich nie ruszam
(od 2026-09-28 — wcześniejsze streszczenie w loaderze zostało w tyle o dwie
wersje routingu).

## Zmiana progu CZERWONEGO okna 5 h — 2026-11-04

Decyzja właściciela (2026-11-04, Feature Zebrani #1690): próg blokady startu subagentów Claude'a w oknie 5 h podniesiony
z 85 % do **95 %** (`DENY_H5` w `~/.claude/bin/limity-hook.mjs`; opisy agentów `wykonawca` i `wykonawca-opus`).
Powód: 85 % zostawiało niewykorzystane ~15 pp okna, które i tak odnawia się co 5 h. Ostatnie ~5 pp to rezerwa sesji
architekta na odbiór i przekazania. Kontekst pomiaru z tego dnia: okno wzrosło z 17 % do 68 % w ~2,5 h przy dwóch
przebiegach `wykonawca-opus` (~320 tys. tokenów każdy), koordynatorze fali, jednym `wykonawca` i sesji architekta —
jeden brief Opusa to na oko 10–15 pp okna (pewność niska, pomiar mieszany). Próg tygodnia (95 %), ŻÓŁTY (okno 50 %,
tydzień 85 %, tempo +20 pp) i znacznik `[konieczny]` bez zmian.

## Codex: GPT-6.1 Terra jako kandydat w miejsce Sola `high` — 2026-11-04

Sonda przez wrapper (`-Model gpt-6.1-terra -Effort low -Access read`): exit 0 w 9 s, w logu `model: gpt-6.1-terra`.
Katalog klienta `codex-cli 0.159.2` podaje efforty `low…ultra`. Oficjalny cennik Codexa (learn.chatgpt.com/docs/pricing):
na Plusie GPT-6.1 Terra ma 35–285 wiadomości lokalnych na 5 h, GPT-6.1 Sol 15–160. Pro „from $100” ($100/$200/$500),
bez okna 5 h. Plus i Pro mogą dokupić kredyty.

Artificial Analysis (API i strony modeli, 2026-11-04):

| Wariant | Indeks inteligencji | Koszt zadania indeksu | Tokeny wyjścia indeksu |
| --- | --- | --- | --- |
| Sol `max` | 54,6 | — | — |
| Terra `max` | 51,3 | 0,96 $ | 99,4 mln |
| Sol `high` | 50,3 | 0,59 $ | 24,7 mln |
| Sol `medium` | 46,3 | 0,36 $ | 15,1 mln |
| Terra `xhigh` | 45,3 | 0,40 $ | 34,7 mln |
| Terra `high` | 42,4 | 0,26 $ | 20,6 mln |
| Spark 1.3 `max` (Muse) | 36,6 | — | — |

Ceny tokenów: Sol 2/10 $, Terra 1/5 $ za 1 mln (wejście/wyjście). Koszt indeksu AA jest zdominowany przez wyjście,
a nasze przebiegi — przez wejście. Rollouty Codexa od 2026-10-26: Sol `high` (92 przebiegi) — 8,6 mln wejścia bez
cache, 100 mln z cache, 0,63 mln wyjścia; przy cenniku Sola (cache 10 % ceny wejścia, założenie) koszt rozkłada się
40 % wejście, 46 % cache, 15 % wyjście. Szacunek kosztu przebiegu wobec Sola `high` (= 1,0): Terra `max` ≈ 0,73,
Terra `xhigh` ≈ 0,53, Terra `high` ≈ 0,49 (połowa ceny wejścia + wyjście skalowane gadatliwością z AA). Pewność niska:
nie wiadomo, czy limit Plusa liczy dokładnie wg ceny API, a gadatliwość agenta nie musi skalować się jak w indeksie.
Decyzja (reguła 7): Terra `max` — kandydat tam, gdzie Sol `high`/`medium`; nie bramka; recenzja plików niezmiennika
dopiero po ≥ 5 zaakceptowanych briefach Terry nie gorszych niż Sol `high`.

## Muse: kalibracja puli po zmianie planu — 2026-11-04

Właściciel: plan Muse kosztuje ~100 $/mies. (`muse usage` nadal podaje tier „Power Usage”). Koszt przebiegów tygodnia
od 2026-11-02 liczony z `payload.event.usage` zdarzeń `model_completed` w `session.jsonl` (konwencja: `input_tokens`
zawiera `cache_read_tokens`), cennik Spark contributor 0,002/0,10/0,20 $, Wonder 0,20/4,00/20,00 $ za 1 mln
(cache/wejście/wyjście):

- Spark (148 przebiegów, głównie `max`): 6,62 $ — średnio 0,045 $.
- Wonder Full `max` (8 przebiegów): 25,98 $ — średnio 3,25 $; 1 Wonder ≈ 73 Sparki; 80 % zużycia tygodnia.
- Odczyty `museUsage` przed kolejnymi Wonderami (tydzień): 0, 2, 2, 11, 17, 22, 24, 28 %; między odczytami ≈ 0,8–1,3 $
  na punkt procentowy → tydzień ≈ 100–115 $ po cenniku (wcześniej 40–46 $), Wonder ≈ 3,2 %, Spark `max` ≈ 0,045 %.
- 28 % przy ~42 % upływu tygodnia — w tym tempie ~65 % na koniec tygodnia. Limit wrappera 10 Wonderów/tydzień
  ≈ 32 % puli; 8 z 10 zużyte w środę. Limit bez zmian (decyzja właściciela).

## Czas przepływu fal — pomiar i lżejsza ścieżka — 2026-11-16

**Pomiar.** Znaczniki czasu transkryptów 9 sesji implementacyjnych Zebrani z 08–16.11 (sesja główna i subagenci).
Każdy odcinek między zdarzeniami przypisano do jednej kategorii:
- czekanie na właściciela (pytania, plan, brama);
- zawieszenie sesji;
- oczekiwanie na zadanie w tle (worker zewnętrzny, agent Claude'a, walidacja);
- myślenie i narzędzia architekta.

Liczby korekt i recenzji klasyfikowano po opisach zadań, więc są przybliżone.

| Sesja | Razem h | Właściciel h | Zawieszenie h | Aktywnie h | Uruchomień (≈ korekt / recenzji) |
| --- | --- | --- | --- | --- | --- |
| #2873 | 1,4 | 0,1 | 0 | 1,2 | 6 (3 / 4) |
| #2701 | 3,5 | 0,5 | 2,0 | 1,0 | 3 |
| Bug #2951/#2954 | 7,9 | 2,2 | 0 | 5,7 | 20 (6 / 7) |
| #1929 | 8,0 | 3,7 | 0 | 4,3 | 28 (10 / 8) |
| #1382 | 9,3 | 0,7 | 0 | 8,6 | 54 (24 / 17) |
| #2913 + #2914 | 18,7 | 4,5 | 3,6 | 10,6 | 30 (10 / 8) |
| #2905 | 25,9 | 2,4 | 12,7 | 10,8 | 64 (19 / 31) |
| #1548 | 39,7 | 9,9 | 7,7 | 22,2 | 114 (41 / 48) |
| #2368 | 69,1 | 58,2 | 0 | 10,9 | 58 (21 / 17) |

**Ustalenia:**
- **Zawieszenia, 26 h w 4 sesjach.** Dziennik System Windows potwierdza trzy przypadki: uśpienie 10.11 00:15, restart bez czystego zamknięcia 11.11 01:30 i uśpienie 15.11 19:06 przez `SetSuspendState` (zdarzenie 187). Czwarty to hook PreToolUse 13.11 („host client may be unreachable”) bez uśpienia. Sesja wraca dopiero po „wznów”. To nie jest reguła routingu; właściciel nie usypia PC w trakcie sesji.
- **#2913, czas przebiegów** (częściowo równoległych):
  - pierwsze przebiegi implementacji: ok. 2,7 h;
  - korekty (7): ok. 2,0 h;
  - kontynuacje Opusa po progu kontekstu (3): ok. 1,7 h;
  - recenzje i bramki: ok. 2,5 h, w tym ok. 1,5 h czekania na reset Wondera i Sola;
  - pełne odbiory BE (4): ok. 0,7 h.
- **Seryjność.** W #2913 przez 75 % aktywnego czasu w tle działało dokładnie jedno zadanie, a dwa lub więcej tylko przez 7 %. W #1929 i #2368 dwa lub więcej działały przez 44–48 % czasu.
- **Pełne testy BE.** Zestaw SQLEXPRESS trwa ok. 12–13 min. W #2913 wykonawcy Opus wywołali `dotnet test` ok. 37 razy, a B2-K1 czekał ok. 25 min na własny pełny przebieg.
- **Architekt** robił 155–2244 wywołań API na sesję, przy medianie kontekstu 210–260 tys. i 1–4 kompakcjach.
- **Zakres #2913.** Po decyzji „Wariant 2 — migracja nvarchar” i dołączeniu #2914 (rekomendacja architekta) poprawka walidatora FE stała się migracją 12 kolumn z pełną ścieżką high-stakes.

**Decyzja właściciela (2026-11-16)** przyjmuje propozycje 2–6:
- **Reguła 11 — drobna korekta.** Architekt sam poprawia potwierdzone znalezisko w plikach bez niezmiennika (znana treść, do ~10 linii w ≤ 2 plikach). Dowodem są ciche sprawdzenia, ponowna recenzja nie jest potrzebna.
- **Reguła 13 — jednostka recenzji.** Pliki niezmiennika: recenzja per brief. Reszta: jedna recenzja na falę i rodzinę autora albo jedna na feature w jednej fali. Recenzja biegnie równolegle z następną niezależną falą.
- **Reguła 14 — testy BE, potok i zakres.**
  - Wykonawca BE: `dotnet build` i `--filter`. Architekt: pełny zestaw raz po fali BE i raz przed bramą.
  - Potok: plan ma graf zależności, niezależne briefy nie czekają na siebie.
  - Zakres: podział PBI, gdy rozszerzenie podnosi klasę stawki.
- **Reguła 15 — brief `wykonawca-opus`.** Jeden niezmiennik, ≤ ~100 wywołań, ≤ ~200 tys. kontekstu. Kontynuacja to błąd podziału.
- **Reguła 6 — bramki FE i BE** idą równolegle przy zapasie okna 5 h Codexa w `[pule]`, inaczej sekwencyjnie (1603-G-1).

Przegląd skutków po 3–5 kolejnych funkcjach obejmie:
- aktywny czas na PBI;
- rundy korekt;
- potwierdzone defekty po odbiorze i na bramce Sol;
- defekty, które przeszły przez drobną korektę architekta bez ponownej recenzji.

## Gemini 4 na koncie A i trzecie konto Gemini — 2026-11-24

**Zmiana kont.** Na `agy` Windows (konto A) właściciel zalogował nowe konto Google AI Pro z dostępem do Gemini 4. Dotychczasowe konto A przeszło na konto C (WSL, użytkownik `gemini3`, tylko odczyt, `-GeminiHost wsl-c`). B i C mają tylko Gemini 3.8 Flash.

**API AA.** Stary `/api/v2/data/llms/models` zwraca 410 od 2026-11-05. Nowy klucz jest darmowy: `/api/v2/language/models/free?page=N` (766 rekordów na 4 stronach), a endpoint Pro zwraca 403. Coding Index ma zawsze `null`, a koszt zadania indeksu jest już w API. TB4 i SciCode najwyższego wariantu są w HTML strony `evaluations/terminalbench-4-0`.

**Odczyt AA z 2026-11-24** (II = Intelligence Index, koszt = koszt zadania indeksu w $, TB4 tylko dla najwyższego wariantu):

| Model | II | Koszt | TB4 |
| --- | --- | --- | --- |
| Gemini 4 Neon `xhigh` / `high` / `medium` / `low` | 61,4 / 59,6 / 54,9 / 44,1 | 6,44 / 3,74 / 1,90 / 0,75 | 0,636 |
| Gemini 4 Carbon `high` / `medium` / `low` | 60,0 / 58,3 / 54,2 | 7,76 / 6,59 / 7,19 | 0,651 |
| Gemini 4 Hydrogen `xhigh` / `high` / `medium` | 53,9 / 50,8 / 41,2 | 3,16 / 1,87 / 0,80 | 0,535 |
| Gemini 4 Argon `high` / `medium` | 50,4 / 47,6 | 9,95 / 8,63 | — |
| Gemini 3.8 Flash `high` / `medium` | 30,8 / 30,1 | 7,77 / 6,26 | — |
| Claude Opus 5.5 `max` / `xhigh` / `high` | 59,1 / 57,4 / 51,8 | 10,04 / 6,05 / 3,46 | 0,595 |
| Claude Sonnet 5.5 `max` / `xhigh` / `high` | 54,5 / 49,9 / 41,5 | 10,02 / 4,09 / 1,64 | 0,636 |
| GPT-6.1 Sol `max` / `high` | 54,6 / 50,3 | 1,27 / 0,59 | — |
| GPT-6.1 Terra `max` | 51,3 | 0,96 | 0,555 |
| Muse Wonder Full `max` / Wonder `max` / Spark 1.3 `max` | 50,1 / 43,6 / 36,6 | — / 6,95 / 2,39 | 0,570 / 0,520 / — |

Neon ma na każdym poziomie kosztu wyższy indeks niż Hydrogen, Carbon i Argon, więc do routingu wszedł tylko Neon. Na stronie TB4 są też nowe modele innych linii: GPT-6.2 Sol (TB4 0,601), GPT-6.2 Astra (0,641), Claude Fable 5.2 (0,595) i Muse Ember (0,409). Ich dostępności w naszych narzędziach jeszcze nie sprawdzono.

**Decyzje właściciela (2026-11-24).** Konto A ma abonament Google AI Pro. Gemini 4 Neon: wykonawca bez niezmiennika, recenzent niskiej i średniej stawki, research oraz próba G4 (recenzja plików niezmiennika naprzemiennie z Wonder Full `max`). Claude 5.5 przez `agy`: próba CA. Odczyt Flash na B i C naprzemiennie, konto podaje architekt jawnie, bez automatycznej rotacji. Kryteria prób są w regule 14.


**Rozkład pracy pomocniczej (właściciel, 2026-11-24, później tego dnia).** Celem jest używanie także innych silników, nie przeniesienie całej pracy z Claude'a. Testy według wzorca dzieli `tester` ze Sparkiem `max` i Neonem (czerwony test Buga zostaje u `tester`), fakty z repo `zwiadowca` z Gemini Flash na B/C, delegowany audyt a11y `audytor-a11y` z Neonem `xhigh`. Odrzucone na razie: Figma MCP w `agy` dla próby CA. Hydrogen, Carbon i Argon zostają poza routingiem: wszystkie modele Gemini konta A biorą z jednej puli „Gemini”, więc model słabszy przy tym samym koszcie nie dodaje przepustowości (Neon `medium` 54,9 / 1,90 $ wobec Hydrogen `xhigh` 53,9 / 3,16 $). Muse Ember (II 36,0, 0,14 $ po cenie standardowej 0,10 / 0,50 $ za 1M) nie ma wariantu contributor, więc po naszych cenach kosztuje mniej więcej tyle co Spark contributor (0,10 / 0,20 $) przy podobnym indeksie i TB4 0,409; bez próby nie wchodzi.

**Recenzent dodatkowy (właściciel, 2026-11-24).** Gemini 4 Carbon `high` czyta raz cały diff każdego feature'a high-stakes (praca Opusa, Codexa, Wondera), przed bramką Sol, jako dodatkowa opinia najwyższej klasy. Wybór Carbona zamiast Neona nie wynika z przewagi (II 60,0 wobec 61,4 Neona `xhigh`, TB4 0,651 wobec 0,636 — różnice w granicach szumu), tylko z różnorodności: Neon recenzuje już pliki niezmiennika w próbie G4. Ocena po 3 funkcjach: potwierdzone i obalone P0/P1 Carbona wobec bramki Sol.

## Sol 6.2 zamiast 6.1, Terra poza routingiem — 2026-11-25

**Odczyt AA z 2026-11-25** (II / koszt zadania indeksu w $). Cena tokenu obu Solów jest ta sama: 2 / 10 $ za 1M, odczyt cache 0,10 $.

| Effort | GPT-6.1 Sol | GPT-6.2 Sol |
| --- | --- | --- |
| `low` | 34,8 / 0,16 | 40,6 / 0,18 |
| `medium` | 46,3 / 0,36 | 52,4 / 0,41 |
| `high` | 50,3 / 0,59 | 54,8 / 0,56 |
| `xhigh` | 52,4 / 0,76 | 55,6 / 0,65 |
| `max` | 54,7 / 1,27 | 57,3 / 1,01 |

GPT-6.1 Terra `max` / `xhigh` / `high`: 51,4 / 0,96; 45,3 / 0,40; 42,5 / 0,26. Terry 6.2 w AA nie ma. GPT-6.2 Astra `max` / `xhigh` / `high`: 62,2 / 4,00; 61,8 / 2,52; 60,3 / 2,07, czyli 2–4× koszt Sola 6.2 `max`. TB4 GPT-6.2 Sol: 0,601 (odczyt z 2026-11-24).

**Dostępność.** Npm-owe Codex CLI 0.159.2, którego używa wrapper, nie miało `gpt-6.2-sol` w `model/list` z `codex app-server`; klient 0.171.0 (apka) miał. Po `npm install -g @openai/codex@latest` CLI 0.172.0 ma model w katalogu (`low…ultra`), a flagi wrappera się nie zmieniły. Sondy przez wrapper na `low`: `exec` 18 s i `-Mode review` 22 s, exit 0, `model: gpt-6.2-sol` w logu; recenzja trafnie wskazała P1 w podstawionym błędzie.

**Decyzje właściciela (2026-11-25).** Sol 6.2 zastępuje 6.1 wszędzie, także w bramce `max`. Terra wypada z routingu: Sol 6.2 `high` (54,8 / 0,56) i `medium` (52,4 / 0,41) mają wyższy indeks i niższy koszt zadania niż Terra `max` (51,4 / 0,96), więc przesłanka reguły 7 („indeks ≥ Sola `high` przy koszcie ~0,7”) upadła. Nowy model linii Terra wraca do oceny, gdy wyjdzie. Astra 6.2 nie jest bramką z tego samego powodu co Astra 6.

Pewność niska: nie ma lokalnych wyników 6.2, a koszt zadania w AA to nie waga wiadomości w Plusie — tę pokaże `[pule]`. Moment zmiany: próba G4 i recenzent dodatkowy Carbon (od 2026-11-24) nie miały jeszcze żadnej bramki, więc całe ich porównanie pójdzie na bramce 6.2. Próba C2 stoi na 3:3 i zmiana recenzenta Sol `high` jej nie dotyczy.

**Usunięta reguła (CLAUDE.md, reguła 7, do 2026-11-25, dosłownie):**

> **Terra (od 2026-11-04).** `gpt-6.1-terra` `max` jest kandydatem tam, gdzie wybrałbyś Sola `high` albo `medium`: implementacja i testy ≤ 5 plików, research, recenzja niskiej i średniej stawki. Indeks ma ≥ Sola `high`, a koszt ~0,7 (pewność niska). Terra `high`/`xhigh` są słabsze o 5–8 punktów i nie zastępują Sola `high` bez powodu. Terra nie jest bramką i nie recenzuje plików niezmiennika, dopóki rejestr nie ma ≥ 5 zaakceptowanych jej briefów z rundami i znaleziskami nie gorszymi niż Sol `high`. Rodzina Codex.

## Gemini 4 Hydrogen na kontach B i C, Argon wykreślony — 2026-11-25

**Dostępność.** Właściciel zgłosił, że Hydrogen jest dostępny także poza jednym kontem. `agy models` (2026-11-25 wieczorem) pokazuje `gemini-4-hydrogen-low/medium/high/xhigh` na wszystkich trzech kontach. Na B (`gemini2`) i C (`gemini3`) poza Hydrogenem jest tylko Gemini 3.8 Flash; Neon i Carbon zostają wyłącznie na A.

**Odczyt AA z 2026-11-25** (II / koszt zadania indeksu w $; rekord bez przyrostka to Hydrogen `xhigh`):

| Model | `xhigh` | `high` | `medium` | `low` |
| --- | --- | --- | --- | --- |
| Gemini 4 Hydrogen | 54,1 / 3,16 | 51,0 / 1,87 | 41,1 / 0,80 | 26,9 / 0,29 |
| Gemini 3.8 Flash | — | 30,7 / 7,77 | 30,1 / 6,26 | 22,5 / — |
| Gemini 4 Neon (dla porównania) | 61,5 / 6,44 | 59,8 / 3,74 | 54,9 / 1,90 | 44,1 / 0,75 |

Zużycie puli AI Pro jest proporcjonalne do kosztu tokenów (skill `external-workers`), więc Hydrogen dominuje Flasha na B i C jednocześnie indeksem i obciążeniem puli. Dotychczasowy powód odrzucenia Hydrogena („wszystkie modele konta A biorą z jednej puli, Neon dominuje”) dotyczy tylko konta A. B i C mają własne pule, więc Hydrogen dodaje tam przepustowość.

**Decyzje właściciela (2026-11-25).** Hydrogen przejmuje na B i C wszystkie role Flasha: recenzję niskiej stawki (`high`), research, fakty z repo, audyt dokumentów i recenzję QA Sphere. Dodatkowo Hydrogen `xhigh` (B lub C) jest kandydatem do recenzji średniej stawki obok Sparka `max` i Neona `high`. Flash zostaje dopuszczoną alternatywą z tej samej puli konta. Hydrogen na A zostaje poza routingiem. Pliki niezmiennika recenzuje dalej tylko Wonder Full `max` albo Neon `xhigh` w próbie G4. Argon wykreślony z dokumentacji na polecenie właściciela („Argona już nie ma”); `agy` 1.5.16 na koncie A w chwili zmiany wciąż wystawiał `gemini-4-argon-low/medium/high` i `gemini-pro-orchestrator-argon`.

**Wrapper.** `$GeminiOnlyAModelPrefixes` miało ogólny prefiks `gemini-4-`, który odrzucał Hydrogen na B i C. Teraz lista ma `gemini-4-neon-`, `gemini-4-carbon-`, `gemini-pro-orchestrator` i Claude'a 5.5. Hydrogen bez `-GeminiHost` przy odczycie idzie na B, jawnie na C, a odczyt na A wymaga `-GeminiPowod`. Test 32 w `worker-run-gemini-host.tests.ps1`, wynik 172/172. Kopie sprzed zmiany: `*.bak-2026-11-25-hydrogen`.

**Sekcja wspólna.** `MPLRT_FE/AGENTS.md` miał 63 971 B przy limicie 64 000 B, więc zmiana w sekcji „Working Mode” musiała być prawie zerowa (+1 B). Z sekcji wypadły nazwy użytkowników Linuksa kont B i C (są w `external-workers`).

Pewność niska: nie ma jeszcze lokalnych wyników Hydrogena. Do obserwacji: potwierdzone i obalone P0/P1 Hydrogena `high` i `xhigh` wobec Flasha i Sparka `max` oraz 429 na B i C.

**Zmienione reguły (CLAUDE.md do 2026-11-25, dosłownie):**

> Budżety: „**B** i **C** WSL (tylko odczyt, tylko Flash)”, „na B i C wyłącznie Gemini 3.8 Flash (właściciel, 2026-11-01 i 2026-11-24)”.
>
> Macierz, wiersz Gemini: „**B, C**: wyłącznie `gemini-3.8-flash-low/medium/high`. Carbon `high` wyłącznie jako recenzent dodatkowy (reguła 13); Argon, Hydrogen i Orchestrator poza routingiem (AA 2026-11-24: Neon daje wyższy indeks przy niższym koszcie zadania, a wszystkie modele konta A biorą z jednej puli)”; „**B i C**: odczyt `D:\projects\DTCode` i WWW — recenzja, research, audyt dokumentów, recenzja QA Sphere; bez MCP i powłoki”; „Odczyt Flash: **B i C naprzemiennie** […]; Flash na A do odczytu tylko z `-GeminiPowod` (B i C zablokowane, 3 × 503, potrzebny MCP).”
>
> Reguła 3: „fakty z repo: `zwiadowca` albo Gemini 3.8 Flash `high` (konto B lub C, tylko odczyt, wynik ze ścieżką i linią);”
>
> Reguła 13: „Gemini 4 Neon `high` (konto A) albo Gemini 3.8 Flash `high` (B i C naprzemiennie) przed Muse”; „dla średniej stawki Spark `max` albo Gemini 4 Neon `high` (właściciel, 2026-11-24).”

## Konta Gemini B i C utracone, jedno konto — 2026-12-02

**Zmiana.** Właściciel zgłosił utratę kont B i C (WSL, tylko odczyt, Gemini 4 Hydrogen i Flash) i polecił usunąć je z routingu. Zostaje jedno konto Google AI Pro na Windows (dotychczasowe A) z pełnym dostępem: zapis, MCP, Gemini 4 Neon i Carbon, Claude 5.5 w próbie CA. Stan w chwili zmiany (`[pule]`, 2026-12-02 rano): A zablokowane do 03.12 12:04, B zablokowane do 08.12 13:14, C ok 01:45.

**Decyzje architekta.** Role B i C przechodzą na Gemini 4 Neon na jedynym koncie: fakty z repo (obok `zwiadowca`), recenzja niskiej stawki (`high`, obok Sola `high`) i średniej (`high`, obok Sparka `max`), research, audyt dokumentów, recenzja QA Sphere. Hydrogen i Flash nie dostają ról. Wszystkie modele konta biorą z jednej puli, a Neon ma wyższy indeks przy podobnym albo niższym koszcie zadania (AA 2026-11-25: Neon `medium` 54,9 / 1,90 $, Hydrogen `high` 51,0 / 1,87 $, Flash `high` 30,7 / 7,77 $). To ta sama przesłanka, która 2026-11-24 wyłączyła Hydrogen na koncie A. Flash zostaje na liście modeli konta jako zdolność, bez roli. Bramka `-GeminiPowod` wygasa, bo chroniła pulę A przed odczytem, który mogły zrobić B i C.

Pewność średnia. Role Neona mają lokalne wyniki z recenzji niskiej stawki i próby G4, ale jedna pula obsługuje teraz zapis, Figmę, recenzje, research i obie próby, więc 429 wyłącza całą linię. Do obserwacji: liczba 429 Gemini w tygodniu i to, czy recenzje oraz fakty z repo nie wypierają briefów z Figmą.

**Wrapper i hook.** Codex `gpt-6.2-sol` `high` usunął z `worker-run.ps1` parametry `-GeminiHost` i `-GeminiPowod`, tłumaczenie ścieżek briefu dla WSL, domyślny wybór konta, `$GeminiOnlyAModelPrefixes`, odmowy kont WSL, gałąź `wsl.exe` dla Gemini oraz pola rekordu `geminiHost`, `geminiPowod` i `geminiPathsTranslated` (2194 → 1648 linii). Blokada 429 zostaje w sekcji `windows` pliku `gemini-konta.json`; sekcji `wsl` i `wsl-c` nikt już nie czyta. Stare wywołanie z `-GeminiHost` kończy się błędem wiązania parametru. `limity-gemini.mjs` daje w `[pule]` segment `Gemini: <stan>`. Testy: `worker-run-gemini.tests.ps1` (dawniej `worker-run-gemini-host.tests.ps1`) 33/33 (było 172, w większości testy B i C), `limity-gemini.tests.mjs` 17/17, `worker-run-console.tests.ps1` 128/128, `worker-wonder-cap.tests.ps1` 27/27; suchy przebieg na prawdziwym `gemini-konta.json` odmawia startu przy blokadzie. Pierwszy przebieg Codexa zatrzymał się na błędnym założeniu briefu (test ponowień po 503, którego nie było). Test błędu wiązania sprawdzał angielski komunikat PowerShella i padał na polskim systemie; architekt poprawił go drobną korektą. Recenzja Spark 1.3 `max` (odczyt): poprawny, pewność 0,85, 7 × P3 (czytelność, luki testów), wszystkie przyjęte i poprawione korektą K1 Codexa. Kopie sprzed zmiany: `~/.claude/bin/*.bak-2026-12-02-jedno-konto`, `~/.claude/kopie/2026-12-02/`.

**Dokumenty.** Globalny `CLAUDE.md` (wstęp, budżety, macierz, reguły 2, 3, 4, 13, 14), sekcja „Working Mode” (źródło `ZebraniFE/AGENTS.md`, `sync-routing.py` do 20 plików), skille ADO Zebrani i MPLRT, `qasphere-test-generator` 1.16, `browser-check/CLI-WORKER.md`, `external-workers` (sekcje „Konto B — WSL” i „Konto C — WSL” zastąpione sekcją o blokadzie 429), komunikaty `limity-hook.mjs`. Użytkownicy Linuksa `gemini2` i `gemini3` zostali w WSL; wrapper ich nie używa.

**Zmienione reguły (CLAUDE.md do 2026-12-02, dosłownie):**

> Wstęp: „Mam **cztery niezależne silniki na sześciu abonamentach** (Gemini na trzech kontach Google AI Pro, od 2026-11-24).”
>
> Budżety: „## Budżety — pięć osobnych kieszeni”; „| Gemini (`agy`) | Google AI Pro × 3: **A** Windows (zapis; Gemini 4), **B** i **C** WSL (tylko odczyt; Hydrogen i Flash) | Każde konto ma własne pule z oknem 5 h i tygodniem, osobno dla grup „Gemini” i „Claude and GPT”. Na A Gemini 4 Neon i Gemini 3.8 Flash, Claude 5.5 tylko w próbie CA; na B i C Gemini 4 Hydrogen i Gemini 3.8 Flash (właściciel, 2026-11-01, 2026-11-24 i 2026-11-25). Zapasu nie da się odczytać; wrapper zapisuje 429 per konto, a `[pule]` pokazuje `Gemini: A …, B …, C …`. 429 blokuje tylko to konto; 503 wrapper ponawia. | Model (effort w nazwie). |”; „Limity **nie przelewają się** między silnikami ani kontami Gemini.”
>
> Macierz, wiersz Gemini: „| Gemini — `agy`, konta A, B, C. **A**: `gemini-4-neon-low/medium/high/xhigh`, `gemini-3.8-flash-*`, `claude-sonnet-5-5-high` tylko w próbie CA. **B, C**: `gemini-4-hydrogen-low/medium/high/xhigh` (od 2026-11-25) i `gemini-3.8-flash-low/medium/high`. Carbon `high` wyłącznie jako recenzent dodatkowy (reguła 13); Orchestrator i Hydrogen na koncie A poza routingiem (AA 2026-11-24: Neon daje wyższy indeks przy niższym koszcie zadania, a wszystkie modele konta A biorą z jednej puli) | **A** (zapis i modele tylko-A): zapis, własny lint/test, MCP ADO/Playwright/Angular/QA Sphere/Mikrus/Figma; Neon — wykonawca bez niezmiennika (także ekran z Figmy i makieta w Figmie), recenzja niskiej i średniej stawki, research. **B i C**: odczyt `D:\projects\DTCode` i WWW — recenzja niskiej stawki, recenzja średniej stawki (Hydrogen `xhigh`), research, fakty z repo, audyt dokumentów, recenzja QA Sphere; bez MCP i powłoki. Hydrogen preferowany przed Flashem, Flash zostaje alternatywą (właściciel, 2026-11-25) | nigdy pisanie plików niezmiennika; Figma tylko na koncie A; recenzja plików niezmiennika tylko Neon `xhigh` w próbie G4; A, B i C to jedna rodzina. Odczyt Hydrogenem i Flashem: **B i C naprzemiennie**, konto podaje architekt jawnie (`-GeminiHost wsl` / `wsl-c`; bez parametru B) (właściciel, 2026-11-24); na A do odczytu tylko z `-GeminiPowod` (B i C zablokowane, 3 × 503, potrzebny MCP). Modele tylko-A wrapper kieruje na A bez powodu. Wrapper nie przełącza kont sam |”; wiersz `zwiadowca`: „dzieli z Gemini Hydrogen B/C, reguła 3”.
>
> Reguła 3: „fakty z repo: `zwiadowca` albo Gemini 4 Hydrogen (konto B lub C, effort per brief, tylko odczyt, wynik ze ścieżką i linią);”
>
> Reguła 13: „**Niska stawka:** preferujesz Sola `high`, Gemini 4 Neon `high` (konto A) albo Gemini 4 Hydrogen `high` (B i C naprzemiennie; Flash jako alternatywa) przed Muse”; „dla średniej stawki Spark `max`, Gemini 4 Neon `high` (konto A) albo Gemini 4 Hydrogen `xhigh` (B lub C) (właściciel, 2026-11-24 i 2026-11-25).”
>
> Pozostałe zmiany usuwają tylko „konto A” albo „na koncie A” (bramka Figmy, reguły 3, 4, 13 i 14, recenzent dodatkowy, wiersz QA Sphere „Gemini A”) i „konta A, B i C” z listy rodzin.

## Gemini jako rezerwa o małej puli — 2026-12-02

**Powód.** Właściciel potwierdził, że konta B i C nie wrócą, i zwrócił uwagę, że po przeniesieniu ich ról na Neona jedno konto może nie udźwignąć całości. Rekordy `worker-status` (`gemini-*.json`) to potwierdzają:
- konto A w ostatnim oknie tygodniowym (26.11 11:04 → 29.11 22:26, 429 „Individual quota reached. Resets in 84h38m”) wykonało ~50 przebiegów, w tym 36 Neon `high` z zapisem (512 min), i wyczerpało tydzień;
- konta B i C w tygodniu 2026-W49 (od 30.11 do rana 2.12) wykonały ~98 przebiegów Hydrogen `high`/`xhigh`, a w 2026-W47 ~180 przebiegów Flash `high`, prawie wyłącznie recenzje i research w odczycie;
- AA (2026-11-24): Neon `xhigh` / `high` / `medium` / `low` — indeks 61,4 / 59,6 / 54,9 / 44,1, koszt zadania 6,44 / 3,74 / 1,90 / 0,75 $, a pula Google liczy koszt tokenów;
- `[pule]` 2.12 rano: Codex tydzień 2 % (reset 9.12), Muse tydzień 7 %, Claude tempo +23 pp, Gemini zablokowane do 3.12 12:04.

**Decyzja architekta.** Gemini 4 Neon staje się rezerwą o małej puli, w tej kolejności: próba G4 i Carbon; recenzja jako trzecia rodzina, gdy Spark i Sol odpadają (rodzina autora, zapas Codexa na bramkę), w tym plik QA Sphere od Muse; ekran z Figmy i makieta w Figmie poza pulą Claude'a. Wolumen (fakty z repo, research, audyt dokumentów, testy, wykonawstwo bez Figmy, rutynowe recenzje) idzie do Sparka `max` i Sola `high`; Neon dostaje go tylko wtedy, gdy te linie i właściwa linia Claude'a są niedostępne. Effort najniższy wystarczający (`medium` w rutynie).
- Niska stawka: Sol `high` przed Muse zostaje (właściciel, 2026-10-12); miejsce Neona zajmuje Spark `max`, gdy Codex nie zostawia zapasu na bramkę.
- Średnia stawka: Spark `max` albo Sol `high` przy zapasie na bramkę; Neon `high` z rezerwy.
- Fakty z repo: `zwiadowca` albo Spark `max` z `-Access read` (bez powłoki, więc bez historii gita). Testy według wzorca: `tester` albo Spark `max`.
- QA Sphere: plik Muse recenzuje Neon, a przy blokadzie Gemini Sol `high` (`-Engine codex -Access read`; skill v1.17).
- Audyt a11y bez zmian (`audytor-a11y` albo Neon `xhigh`; mały wolumen).

Pewność niska: pojemność konta A to jeden pomiar okna, a lokalne recenzje Sparka `max` z ostatnich tygodni (potwierdzone P1 i P2) słabiej wspierają uzasadnienie z 2026-10-12 niż wtedy. Do obserwacji: czy Gemini dociąga tydzień do resetu przy G4 i Carbonie, liczba recenzji Sola wobec zapasu na bramkę oraz potwierdzone i obalone P0/P1 Sparka `max` w niskiej stawce. Przegląd po 10–15 recenzjach w nowym podziale.

**Konta B i C usunięte.** Użytkownicy WSL `gemini2` i `gemini3` (`userdel -r`, ~3,2 GB razem z binarkami `agy`) i sekcje `wsl`, `wsl-c` w `gemini-konta.json` (kopia: `~/.claude/kopie/2026-12-02/gemini-konta.json`).

**Dokumenty.** Globalny `CLAUDE.md` (budżet Gemini, macierz: Gemini, `tester`, `zwiadowca`, QA Sphere; reguły 3 i 13), sekcja „Working Mode” (20 plików), skille ADO Zebrani i MPLRT, `qasphere-test-generator` v1.17, `external-workers`, teksty `limity-hook.mjs` (Muse/Codex zamiast Muse/Gemini). Kopie sprzed zmiany: `~/.claude/kopie/2026-12-02/przed-rezerwa/`.

**Zmienione reguły (CLAUDE.md przed tą zmianą, dosłownie):**

> Budżet Gemini: „… 429 blokuje całą linię do resetu; 503 wrapper ponawia. | Model (effort w nazwie). |”
>
> Macierz, wiersz Gemini: „Neon — wykonawca bez niezmiennika (także ekran z Figmy i makieta w Figmie), recenzja niskiej i średniej stawki, research, fakty z repo, audyt dokumentów, recenzja QA Sphere”
>
> Macierz: „testy według wzorca dzieli ze Sparkiem `max` i Neonem (reguła 3)”; „fakty z repo (tylko odczyt; dzieli z Gemini 4 Neon, reguła 3)”; wiersz QA Sphere: „plik Muse recenzuje Gemini (odczyt) i odwrotnie”
>
> Reguła 3: „Kwalifikujesz go najpierw do Sparka `max`, Gemini 4 Neon (od 2026-11-24) albo krótkiego briefu Codexa (≤ 5 plików).”; „testy według istniejącego wzorca: `tester`, Spark `max` albo Gemini 4 Neon; czerwony test Buga zostaje u `tester`;”; „fakty z repo: `zwiadowca` albo Gemini 4 Neon (effort per brief, tylko odczyt, wynik ze ścieżką i linią);”
>
> Reguła 13: „**Niska stawka:** preferujesz Sola `high` albo Gemini 4 Neon `high` przed Muse (właściciel, 2026-10-12: Spark zgłaszał najwięcej P0/P1 do obalenia, a tygodniowa pula Muse jest cenna). Codexa wybierasz, gdy `[pule]` zostawia zapas na bramkę.”; „dla średniej stawki Spark `max` albo Gemini 4 Neon `high` (właściciel, 2026-11-24).”

## Drabina kosztu Gemini zamiast rezerwy — 2026-12-02

**Zmiana.** Kilka godzin po „rezerwie” (sekcja wyżej) właściciel zwrócił uwagę, że Gemini ma też tańsze modele, które mogą balansować zużycie innych silników, i polecił nie używać tylko najmocniejszych. Rezerwa zakładała stały koszt przebiegu; pula Google liczy jednak koszt tokenów, więc o pojemności decyduje stopień, a nie liczba przebiegów.

**Odczyt AA 2026-12-02** (indeks / koszt zadania indeksu w $; cena tokenu za 1M wejście / wyjście / cache):

| Model | `low` | `medium` | `high` | `xhigh` | Cena tokenu |
| --- | --- | --- | --- | --- | --- |
| Gemini 4 Neon | 44 / 0,88 | 55 / 1,90 | 60 / 3,74 | 62 / 6,44 | 3 / 15 / 0,15 |
| Gemini 4 Hydrogen | 27 / 0,37 | 41 / 0,80 | 51 / 1,87 | 54 / 3,16 | 1,5 / 7,5 / 0,075 |
| Gemini 3.8 Flash | 22 / — | 30 / 2,61 | 31 / 3,02 | — | 0,75 / 3,75 / 0,075 |
| dla porównania | Haiku 5.5 `low` 19 / 0,04; Sonnet 5.5 `high` 41 / 1,64; Spark 1.3 `max` 37 / 2,39; Sol 6.2 `high` 55 / 0,56 | | | | |

Wnioski: Hydrogen `low` to najtańszy punkt puli (mocniejszy od Haiku `low`, na którym pracują `zwiadowca` i `mechanik`), Neon `low` jest mocniejszy od Sonneta `high` (`wykonawca`), a Neon `medium` dorównuje Solowi `high`. Hydrogen `medium` i wyżej przegrywa z Neonem na tym samym koszcie. Flash ma tani token, ale przez gadatliwość zadanie kosztuje więcej niż na Neonie `medium` przy indeksie 30, więc wypada z routingu. W pracy agentowej koszt to głównie ponowny odczyt kontekstu, więc tańszy model (Hydrogen) oszczędza więcej niż niższy effort; proporcje AA traktuję jako górną granicę oszczędności effortu.

**Decyzja (architekt na polecenie właściciela).** Gemini to linia balansująca z drabiną kosztu, stopień najniższy, który udźwignie brief:
- Hydrogen `low` — mechanika z gotową treścią (obok `mechanik`), proste fakty z repo (obok `zwiadowca`);
- Neon `low` — fakty wymagające zrozumienia, audyt dokumentów, testy według wzorca;
- Neon `medium` — wykonawca bez Figmy i niezmiennika, research, recenzja niskiej stawki (obok Sola `high`), recenzja QA Sphere;
- Neon `high` — ekran z Figmy i makieta, złożony brief, recenzja średniej stawki;
- Neon `xhigh` i Carbon `high` — tylko G4, audyt a11y i recenzent dodatkowy.

Tanie stopnie najpierw przejmują pracę pomocniczą Claude'a, gdy Claude wyprzedza tempo tygodnia (2.12: +24 pp), a przy małym zapasie Codexa jego recenzje. Wrapper bez `-Model` uruchamia teraz `gemini-4-neon-medium` zamiast `gemini-3.8-flash-high` (zmiana architekta, reguła 11; testy 33/33, 128/128, 27/27, 17/17). Pewność niska: pojemność tygodnia to jeden pomiar (~50 przebiegów Neona `high`), a proporcje stopni dla naszych briefów nie są zmierzone. Do obserwacji: liczba przebiegów per stopień do następnego 429, rundy korekt i obalone znaleziska Hydrogena `low` i Neona `low` wobec `zwiadowca`, `mechanik` i `tester`.

**Dokumenty.** Globalny `CLAUDE.md` (budżet Gemini, macierz: Gemini, `tester`, `mechanik`/`zwiadowca`; reguła 3 z nową „Drabiną Gemini”, reguła 13), sekcja „Working Mode” (19 plików; DomSztukiFE pominięte zgodnie z poleceniem właściciela z 2026-12-01), skille ADO Zebrani i MPLRT, opis 1.17 w `qasphere-test-generator`, `external-workers`, teksty `limity-hook.mjs`, domyślny model w `worker-run.ps1`. Kopie: `~/.claude/kopie/2026-12-02/przed-drabina/`.

**Zmienione reguły (CLAUDE.md przed tą zmianą, dosłownie):**

> Macierz, wiersz Gemini: „`gemini-4-neon-low/medium/high/xhigh`, `gemini-3.8-flash-*`, `claude-sonnet-5-5-high` tylko w próbie CA. Carbon `high` wyłącznie jako recenzent dodatkowy (reguła 13); Orchestrator i Hydrogen poza routingiem (AA 2026-11-24: Neon daje wyższy indeks przy niższym koszcie zadania, a wszystkie modele Gemini biorą z jednej puli)” oraz „Neon to **rezerwa o małej puli** (od 2026-12-02), w tej kolejności: próba G4 i Carbon; recenzja jako trzecia rodzina, gdy Spark i Sol odpadają (rodzina autora, zapas Codexa na bramkę), w tym plik QA Sphere od Muse; ekran z Figmy i makieta w Figmie poza pulą Claude'a. Wolumen (fakty z repo, research, audyt dokumentów, testy, wykonawstwo bez Figmy, rutynowe recenzje) tylko, gdy Spark, Sol i właściwa linia Claude'a są niedostępne. Effort najniższy wystarczający: `medium` w rutynie, `high` w złożonym briefie, `xhigh` w G4”
>
> Reguła 3: „Kwalifikujesz go najpierw do Sparka `max` albo krótkiego briefu Codexa (≤ 5 plików); Gemini 4 Neon tylko z rezerwy (macierz, od 2026-12-02).”; „testy według istniejącego wzorca: `tester` albo Spark `max`”; „fakty z repo: `zwiadowca` albo Spark `max` z `-Access read` (bez powłoki, więc bez historii gita; wynik ze ścieżką i linią);”
>
> Reguła 13: „preferujesz Sola `high` przed Muse (…). Codexa wybierasz, gdy `[pule]` zostawia zapas na bramkę; inaczej Spark `max`. Gemini 4 Neon `high` tylko z rezerwy (macierz, od 2026-12-02).”; „dla średniej stawki Spark `max` albo Sol `high` przy zapasie na bramkę; Gemini 4 Neon `high` z rezerwy (właściciel, 2026-11-24; rezerwa od 2026-12-02).”

## Pula Claude'a: pomiar i wagi limitu — 2026-12-02

**Cel.** Właściciel poprosił o analizę, jak odciążyć pulę Claude'a pod architekta bez straty jakości i bez większej licencji. Pomiar z transkryptów Claude Code (sesje i subagenci). Każdą odpowiedź modelu liczę raz, po `message.id`; wcześniejsze skrypty sumowały `usage` przy każdym bloku odpowiedzi i zawyżały subagentów ok. 2,3×. Wycena cennikiem API z 2026-12-02: odczyt cache Sonneta 5.5 kosztuje 0,10 $ za 1M, czyli połowę Opusa; zapis 5 min 1,25×, zapis 1 h 2× ceny wejścia.

**Kalibracja.** Ok. 12,2 $ API na 1 pp tygodnia: tydzień 22–29.11 to 1245 $ ≈ 102 pp (limit wyczerpany 27.11), bieżący tydzień do 2.12 to 879 $ wobec 72 % w hooku. Wcześniejsze 13,5–14 $ zawyżało Sonneta (stara stawka odczytu 0,20 $) i zapisy subagentów (5 min liczone jak 1 h).

| Grupa (liczba przebiegów) | 22–29.11 | 29.11–2.12 (48 % tygodnia) |
| --- | --- | --- |
| architekt (sesje DTCode) | 61 pp | 42 pp |
| `wykonawca` z wywołaniami Figmy | 5 pp (31) | 15 pp (100) |
| `wykonawca` bez Figmy | 13 pp (72) | 0,6 pp (6) |
| `wykonawca-opus` | 19 pp (47) | 6 pp (15) |
| `koordynator-fali` | 0,6 pp (2) | 1,9 pp (10) |
| sesje poza DTCode | 3 pp | 7 pp |
| Haiku (`zwiadowca`, `tester`, `web-fetch`) | 0,1 pp | 0 pp |
| razem | 102 pp | 72 pp |

**Wagi limitu.** Regresja przyrostu okna 5 h (historia hooka, okna 1–2 h, 101–227 okien, R² 0,95–0,98) na koszt API trzech składników. 1 $ odczytu cache daje ok. 0,53–0,57 pp okna, zapisu 0,51–0,59, a wyjścia razem z wejściem bez cache ok. 0,75. Przedziały bootstrapu 10–90 %: odczyt 0,44–0,66, zapis 0,32–0,70, wyjście 0,57–0,94. Model z jedną wagą (sam cennik API) ma R² 0,95, więc cennik dobrze przybliża całość. Wyjście waży jednak ok. 1,3–1,4× więcej na dolar niż cache. Licznik tygodnia ma rozdzielczość 1 pp i regresja na nim się nie udaje (R² ≤ 0,47, niestabilne znaki). Przeniesienie wag okna 5 h na tydzień jest założeniem. Pomiar społeczności (r/ClaudeCode, 18.09.2026: odczyt ok. 0,027× wejścia, zapis 1 h ok. 1,2×) wskazuje ten sam kierunek, mocniej.

**Architekt.**
- Koszt API: odczyt cache 47 %, zapis 31 %, wyjście 21 %; w wagach limitu ok. 44 / 29 / 27 %.
- Ok. 7000 żądań tygodniowo. Kontekst żądania: mediana 250 tys., p90 343 tys.; kontekst startowy sesji 87–125 tys.
- 126 kompakcji od 22.11 (ok. 85 tygodniowo) w 10 sesjach. Wszystkie automatyczne przy ok. 368 tys.: próg `auto` dla modeli z oknem 1M to okno 400 tys. z wyzwalaczem ok. 367 tys. Ręcznych kompakcji nie było. Kontekst przyrasta średnio o ok. 3 tys. tokenów na żądanie.
- Zapisy cache (TTL 1 h): 49 mln tokenów od 22.11 = 28,5 pp. Z tego odbudowy po przerwie > 60 min: 29 razy, 3,4 pp.
- 48 % wywołań narzędzi to własne czytanie; czytanie daje 2/3 tekstu wyników narzędzi.

**Subagenci.** Wszystkie zapisy mają TTL 5 min, zgodnie z dokumentacją Claude Code dla abonamentu. Odbudowy po przerwie > 5 min od 22.11 kosztowały 0,4 pp (`wykonawca`), 0,3 pp (`wykonawca-opus`) i 0,7 pp (`koordynator-fali`), więc TTL subagentów nie jest dźwignią. Opisy przebiegów od 22.11:
- `wykonawca` bez Figmy: głównie ekrany FE i BE AmmoBox (CRM, witryna, maile), karty Zebrani v2 i korekty. Reguła 3 kieruje takie briefy najpierw poza pulę Claude'a.
- `wykonawca` z Figmą: głównie makiety panelu i stron MPLRT. Ok. 1/3 to poprawki, spójność i kontynuacje; kilkanaście przebiegów to elementy ADO ze zrzutami z Figmy.
- `wykonawca-opus`: 62 przebiegi. Poza plikami niezmiennika m.in. warstwa wizualna MiszMasz (2) i audyty Opusa po pracy Opusa (3).

**Inne pule (2.12, `[pule]`).** Codex: tydzień 4 %. Muse: tydzień 7 %. Gemini zablokowane do 3.12 12:04.

**Research (2.12).** Codex Sol 6.2 `high` (oficjalna dokumentacja Claude Code, praktyki społeczności) i Spark 1.3 `max` (wzorce orkiestrator–wykonawca, context engineering, recenzja krzyżowa, effort). Logi: `~/.claude/worker-status/logs/codex-20261202-110144-48500.log` i `spark-20261202-110033-62292.log`. Najważniejsze fakty:
- zmiana `/effort` na modelach 5.5 nie zrywa cache, a zmiana modelu (także `opusplan`) zrywa;
- próg auto-compact ustawia `/autocompact`, `CLAUDE_CODE_AUTO_COMPACT_WINDOW` albo `autoCompactWindow`; `CLAUDE_AUTOCOMPACT_PCT_OVERRIDE` przy modelach 1M podnosi domyślne okno do 1M;
- `idleCompaction` kompaktuje po ok. 1 h bezczynności przy ≥ 200 tys.;
- `/mcp` (`disabledMcpServers`) i `enabledPlugins` wyłączają serwery i wtyczki per projekt;
- `BASH_MAX_OUTPUT_LENGTH` nie obejmuje `Read` i `Grep`;
- Figma oficjalnie wspiera zapis do canvasu z Codexa;
- warunki Google (pkt 6) dopuszczają wywołanie `agy` przez innego agenta;
- Anthropic nie wspiera routingu Claude Code do modeli spoza Claude przez bramę (np. `claude-code-router`).

**Decyzja właściciela (2.12).** „Zrób to, co będzie działało automatycznie bez mojej ingerencji i pamiętania o zmianie lub ustawieniu”. MCP zostają, bo podłączone są tylko używane. Odpadły więc dźwignie wymagające ręcznej akcji: effort per faza (`/effort`) i nowa sesja per etap. Wdrożone tego dnia (hooki i ich testy `*.tests.mjs`: `~/.claude/bin/`, kopia ustawień sprzed zmiany: `~/.claude/kopie/2026-12-02/przed-hookami/`):
- `brief-hook.mjs` (PreToolUse `Agent|Task`) odmawia startu `wykonawca` bez linku do Figmy i bez `[powód: …]` oraz `wykonawca-opus` i `wykonawca-sonnet-xhigh` bez sekcji „Pliki niezmiennika” albo `[za trudny dla Sonneta: …]`; dziennik `~/.claude/limity/brief-hook.jsonl`. Cel: 13 pp tygodnia Sonneta bez Figmy i przebiegi Opusa poza niezmiennikiem.
- `czytanie-hook.mjs` (PostToolUse) przypomina architektowi o `zwiadowca` albo Hydrogenie `low` po ≥ 80 tys. znaków własnego czytania w 30 min (bez raportów workerów i poleceń roboczych).
- `kompakcja-hook.mjs` (PreCompact) podaje instrukcję streszczenia: decyzje, briefy w toku, znaleziska, bez treści plików; osobna dla subagenta.
- `autoCompactWindow` sesji 400 tys. → 300 tys.; agenci mają 400 tys. we frontmatterze (Claude Code ≥ 2.1.296), żeby strażnik kontekstu zdążył przed kompakcją.
- Testy: 32/32 (`node --test`). Kod napisał Spark 1.3 `max` (`spark-20261202-112744-56336`), odbiór i recenzja: architekt (inna rodzina).

Odrzucone: Figma → Codex (pula Plus: jeden 8-minutowy research zjadł ok. 3 % tygodnia), `opusplan` (zmiana modelu zrywa cache), routing Claude Code do modeli spoza Claude przez bramę.

Plan pomiaru: co tydzień automatycznie hook SessionStart `~/.claude/bin/pomiar-tygodnia-hook.mjs` uruchamia `~/.claude/bin/pula-tygodnie.py` (pp per grupa: architekt, Sonnet bez Figmy, Sonnet z Figmą, Opus; tabele w `~/.claude/limity/pomiar-tygodnia/`; kod: Spark 1.3 `max`, `spark-20261202-121056-43084`, odbiór architekt) i rundy korekt per archetyp w rejestrze; porównanie z tygodniem 22–29.11 (102 pp: architekt 61, Sonnet bez Figmy 13, z Figmą 5, Opus 19).

**Pomiar tygodnia 06–13.12 (13.12, `pula-tygodnie.py`, stawka Ultra 24,4 $/pp).** Razem 107,6 pp wobec 51 pp w bazie 22–29.11 i 50,6 pp w tygodniu 29.11–06.12:
- architekt 77,3 pp (baza 30,5); głównie dwie paczki Bugów Zebrani prowadzone w jednej sesji (11 Bugów 3487–3543 i 4 Bugi 3559–3562; raporty tokenów: architekt 145 i 84,5 mln);
- `wykonawca` bez Figmy 9,1 pp (131 przebiegów; baza 6,4), z Figmą 5,1 pp (57; baza 2,6), `wykonawca-opus` 10,2 pp (61; baza 9,6), `tester` 0,4 pp (74), `zwiadowca` 0,2 pp (90).

Rundy korekt w rejestrze (wpisy z liczbą rund, linia pierwszego wykonawcy; 65 wpisów bez liczby pominiętych): 22.11–01.12 n = 98, średnio 0,54, pierwsze przejście 60/98; 02–13.12 n = 85, średnio 1,00, pierwsze przejście 25/85. Wzrost skupia się w Sparku `max` (0,53 → 1,06, 38 → 54 wpisy), który po regule `[powód]` z 2.12 przejął briefy bez Figmy od Sonneta (34 → 6 wpisów, 0,35 → 0,50). Opus 0,14 → 1,50 przy 7 i 4 wpisach, Neon 1,56 → 1,00 przy 9 i 3 wpisach. Pewność niska: po 2.12 przeważały paczki wysokiej stawki z bramką Sol `max`, która dokłada rundy, a liczba rund to pole tekstowe. Regułę `[powód]` dla Sonneta bez Figmy właściciel cofnął 10.12, więc pierwszy tydzień do porównania Sparka i Sonneta w briefach bez Figmy to 13–20.12.

**Pomiar tygodni 13–20.12 i 20–27.12 (27.12, `pula-tygodnie.py`, stawka Ultra 24,4 $/pp).** Razem 99,5 pp i 88,2 pp wobec 51 pp w bazie 22–29.11:
- architekt 39,4 i 45,6 pp (baza 30,5), sesje poza DTCode 21,3 i 16,4 pp;
- `wykonawca` bez Figmy 18,7 pp (203 przebiegi) i 12,2 pp (150; baza 6,4), z Figmą 6,0 (60) i 5,0 pp (55; baza 2,6), `wykonawca-opus` 8,9 (46) i 8,1 pp (43; baza 9,6), `koordynator-fali` 4,6 pp (23) i 0 pp.

Rundy korekt (wpisy z liczbą rund, liczone po dacie wpisu, innym skryptem niż 13.12, więc bez porównania z tamtymi średnimi): 02–12.12 n = 123, średnio 1,22; 13–19.12 n = 33, średnio 1,64; 20–27.12 n = 16, średnio 1,06. Wpisy z defektem po odbiorze: 21 z 123, 7 z 33, 3 z 16. Pewność niska: w dwóch ostatnich tygodniach 46 i 17 wpisów nie podaje liczby rund. Dane nie wskazują zmiany z 2.12 do cofnięcia. Wpis w rejestrze ma podawać liczbę rund cyfrą, inaczej tego nie da się rozliczyć.

## Konto Gemini B wraca — 2026-12-02

Rano 2.12 konta B i C uznano za utracone; użytkowników `gemini2` i `gemini3` usunięto, wrapper zszedł do jednego konta. Po południu właściciel: „nie potrzebnie usunęliśmy”. Adres dawnego konta C wrócił jako **B** (WSL `gemini2`, tylko odczyt, bez MCP, `agy` 1.5.22); konto C nie istnieje. Właściciel widział na jednym z kont Hydrogen i Neon, ale `agy models` na B po zalogowaniu pokazał wyłącznie Hydrogen (`low`–`xhigh`).
- Użytkownik i konfiguracja odtworzone skryptem `~/.claude/kopie/2026-12-02/gemini2/instaluj.sh`; strażnik `dtcode-guard-ro.sh` dosłownie z sesji 2.11.
- Wrapper przywrócony z kopii trzech kont i oczyszczony z C. Tylko-A: Neon, Carbon, Orchestrator, Claude przez `agy`; bez `-GeminiHost` idą na A także przy odczycie. Domyślny model wrappera: Hydrogen `low` (jest na obu kontach).
- `[pule]` pokazuje `Gemini: A …, B …`.
- Skutek dla drabiny: na B idą tylko odczyty Hydrogenem `low` (proste fakty z repo). Recenzje Neonem, research, G4 i Carbon dalej biorą z puli A. Sonda 2.12 (`gemini-20261202-115348-66756`): B odpowiada, 7 s.

**Hydrogen `medium` i `high` na B (właściciel, 2.12: „dopuszczamy … staramy się balansować użycie”).** AA 2.12 (indeks / koszt zadania): Hydrogen `low` 27 / 0,37 $, `medium` 41 / 0,80 $, `high` 51 / 1,87 $, `xhigh` 54 / 3,16 $; Neon `low` 44 / 0,88 $, `medium` 55 / 1,90 $, `high` 60 / 3,74 $. Hydrogen `medium` ≈ Neon `low`, `high` ≈ Neon `medium` (nieco niższy indeks przy tym samym koszcie), `xhigh` przegrywa z Neonem `high`. Reguła: odczyt bez MCP na poziomie Neona `low`/`medium` najpierw Hydrogenem `medium`/`high` na B; Neon na A przy MCP, mocniejszym odczycie albo blokadzie B; Hydrogen `xhigh` poza routingiem. Pewność niska, przegląd po 5 briefach per archetyp.

**MCP na B — nie teraz.** Od 2.11 rekordy wrappera: 444 odczyty na B i 85 na C, 23 odczyty na A z `-GeminiHost windows`; powód „MCP” tylko 2 razy (zmienne w Figmie). Bez Node w WSL zostają serwery zdalne (Figma OAuth, QA Sphere z kluczem API); lokalne (Angular, ADO, Playwright) wymagałyby Node w Linuksie, a interop z Windows uruchamiałby je jako użytkownik Windows, poza izolacją `gemini2`. Strażnik B przepuszcza tylko narzędzia odczytu, więc każde narzędzie MCP trzeba by dopisać po nazwie z sondy na żywo. Wraca do oceny, gdy odczytów z powodem „MCP” przybędzie.

## Claude: plan Ultra zamiast Max 5× — 2026-12-10

Właściciel zmienił plan na najwyższy. Ultra to od 30.10 nowa nazwa Max 20× (200 $/mies.). Konto potwierdza to w `/api/oauth/profile`: `plan_display_name = Ultra`, `rate_limit_tier = default_claude_max_20x`.

**Limity według Anthropic** ([artykuł o Ultra](https://support.claude.com/en/articles/17728952-what-is-the-ultra-plan), [cennik](https://claude.com/pricing)):
- tydzień: 10× Pro wobec 5× Pro na Max, czyli dwa razy więcej; „20×” dotyczyło dawnego okna 5 h, nie tygodnia;
- brak okna 5 h dla kont zweryfikowanych; weryfikacja jest automatyczna, a do tego czasu działa limit tymczasowy o niepodanej wielkości;
- Fable ma osobny limit: 50 % tygodnia.

Pomiar zewnętrzny ([mulletiq](https://mulletiq.com/blog/claude-max-20x-vs-5x), jedno konto, przed 30.10): tydzień 2,00× (przedział 1,72–2,42).

**Stan 10.12, ok. 13:50.** Licznik tygodnia spadł po zmianie z 91 % do 0 %, a reset został w niedzielę 04:00. Endpoint `/usage` nadal podaje aktywne okno sesji (`kind: session`, 0 %), więc konto prawdopodobnie nie jest jeszcze zweryfikowane.

**Kalibracja.** Stawka 24,4 $/pp to 2 × 12,2 $, a nie pomiar. Pewność średnia: tydzień 06–10.12 dał w starej stawce 99 pp wobec 91 % w hooku tuż przed zmianą, czyli ok. 13,3 $/pp na Max. Sprawdzenie po pierwszym pełnym tygodniu Ultra (13–20.12). Wszystkie tygodnie liczymy teraz nową stawką: 22–29.11 to 51 pp, 29.11–06.12 to 50,6 pp.

**Zmienione:** wiersz Claude'a i stawka w globalnym `CLAUDE.md`, `pula-tygodnie.py`, `pomiar-tygodnia-hook.mjs` (baza w nowej stawce), `limity-hook.mjs` (przy braku okna pokazuje „bez limitu”). Progi ŻÓŁTY i CZERWONY bez zmian; próg okna 5 h działa, dopóki endpoint podaje okno. Kopia: `~/.claude/kopie/2026-12-10/przed-ultra/`.

**Decyzja właściciela (10.12): Sonnet na równi w briefach bez Figmy.** Od 1.11 brief bez Figmy i bez niezmiennika szedł najpierw poza pulę Claude'a, a `wykonawca` dostawał go tylko z powodem w briefie (od 2.12 pilnował tego `brief-hook.mjs` znacznikiem `[powód: …]`). Powodem był brak puli na Max 5×. Na Ultra ostatnie tygodnie zajęłyby ok. 50 % limitu, a 10.12 Codex miał zużyte 83 % tygodnia i konto Gemini A było zablokowane do 12.12. Teraz żadna linia nie ma pierwszeństwa. Hamulec zostaje w regule 2: przy wyprzedzeniu tempa powyżej +10 pp takie briefy znów idą poza Claude'a. Hook pilnuje już tylko briefów Opusa i ramienia C2. Przegląd po tygodniu 13–20.12 razem ze sprawdzeniem stawki.

---

## Gemini Helium zamiast Hydrogena, Astra 6.3 w próbie A6 — 2026-12-19

**Odczyt AA (API, 19.12), indeks / koszt zadania indeksu.** Gemini Helium (`gemini-helium`, 18.12, 1,5/7,5 $ za 1M jak Hydrogen): `minimal` 21 / 0,15 $, `low` 25 / 0,21 $, `medium` 40 / 0,91 $, `high` 50 / 2,28 $, `xhigh` 55 / 3,80 $. Gemini 4 Hydrogen: `low` 22 / 0,41 $, `medium` 36 / 0,90 $, `high` 47 / 2,17 $, `xhigh` 50 / 3,61 $. Neon dla skali: `low` 39 / 1,02 $, `medium` 51 / 2,18 $, `high` 57 / 4,39 $, `xhigh` 59 / 7,52 $. Helium wypiera Hydrogena na każdym stopniu, Neona nie (Helium `high` ≈ Neon `medium`).

`gpt-6.3-astra` (11.12, 8/40 $): `low` 39 / 0,41 $, `medium` 54 / 1,20 $, `high` 58 / 2,39 $, `xhigh` 59 / 3,37 $, `max` 61 / 8,06 $. Sol 6.2: `low` 36 / 0,22 $, `medium` 48 / 0,47 $, `high` 51 / 0,65 $, `xhigh` 52 / 0,73 $, `max` 54 / 1,14 $. Nowego Sola, Terry ani Luny nie ma.

Muse: Ember 1.1 (8.12, 37 / 0,09 $, 0,07/0,35 $) i Glimmer 1.5 (18.12, 31, bez ceny); Spark 1.3 i Wonder 1.0 nadal najnowsze. Muse CLI 1.5.0 nie ma listy modeli, a `model-profile show` przyjmuje każdy identyfikator, także nieistniejący. Bez zmian w routingu. Claude: od Fable 5.2 (9.11) nic nowego.

**Katalogi narzędzi (19.12).** `agy models` na A: Neon `low…xhigh`, Carbon `low…high`, Helium `low…xhigh`, Hydrogen `low…xhigh`, Orchestrator (Neon, Carbon), Claude Opus i Sonnet 5.5 `low…high`; Gemini 3.x Flash, Gemini 3.1 Pro, Claude 4.6 i GPT-OSS 120B zniknęły. Na B (`gemini2`): Helium i Hydrogen `low…xhigh`. Codex 0.172.0 (`app-server` `model/list`): `gpt-6.3-astra` jest domyślnym modelem klienta; wrapper ustawia `gpt-6.2-sol`.

**Decyzje właściciela (19.12).** Helium zastępuje Hydrogena w drabinie Gemini 1:1; Hydrogen zostaje w katalogu poza routingiem. Helium `xhigh` poza routingiem do lokalnych wyników (kandydat na recenzję średniej stawki na B). Próba A6: `gpt-6.3-astra` `high` czyta diff obok bramki Sol `max` w najbliższej funkcji wysokiej stawki, z pomiarem Plusa; kryterium zaproponował architekt i właściciel potwierdza je przed pierwszym przebiegiem.

**Zmienione:** globalny `CLAUDE.md` (budżety, macierz, reguły 3, 6 i 14), `worker-run.ps1` (domyślny model `gemini-helium-low`, `gpt-6.3-astra` w tablicy effortów; testy `-GeminiHost` 142/142), `limity-hook.mjs`, `czytanie-hook.mjs`, skill `external-workers`, sekcja routingu w `AGENTS.md` (sync), `faza-4b-recenzja.md`. Przepis na Terminal-Bench 4.0 z HTML AA przestał działać (brak pól `terminalBench40` i `scicode`).

**Zmienione reguły (CLAUDE.md do 2026-12-19, dosłownie, fragment):**

>    **Drabina Gemini (właściciel, 2026-12-02).** Pula Google liczy koszt tokenów: token Hydrogena kosztuje połowę Neona, a niższy effort tnie tokeny rozumowania (pomiar AA z 2026-12-02: archiwum). Stopień dobierasz najniższy, który udźwignie brief:
>    - Hydrogen `low` — mechanika z gotową treścią, proste fakty z repo;
>    - Hydrogen `medium` i `high` — tylko odczyt bez MCP na koncie B, zamiast Neona `low` i `medium`: fakty wymagające zrozumienia i audyt dokumentów (`medium`), research i recenzja niskiej stawki (`high`);
>    **Konto B najpierw dla odczytu (właściciel, 2026-12-02).** Odczyt bez MCP na poziomie Neona `low` albo `medium` dostaje najpierw Hydrogen `medium` albo `high` na B, żeby pula A została na zapis, Figmę, MCP, recenzję średniej stawki i G4. Neona na A bierzesz, gdy brief wymaga MCP albo mocniejszego odczytu, albo gdy B jest zablokowane. Pewność niska: to porównanie z AA, bez lokalnych wyników. Po 5 briefach per archetyp porównujesz z Neonem rundy oraz potwierdzone i obalone P0/P1.

---

## Kontrakt wykonawcy zamiast streszczenia routingu w plikach reguł — 2026-12-19

**Powód.** `MPLRT_FE/AGENTS.md` miał 63 997 B przy limicie Sparka 64 000 B, a `BeautyEffectFE` (64 734 B) i `PasujeFE` (64 557 B) już go przekraczały: Spark ucinał tam koniec „FE · Finishing Every Implementation”, czyli zdanie o sprawdzaniu tylko własnych plików i zakazie `npm install` oraz gita zmieniającego stan. Sekcja „Working Mode — Orchestrator + Subagents” (20 505 B, 32 % pliku MPLRT_FE) była w ok. 80 % routingiem, który czyta tylko architekt; architekt Claude ma go w globalnym `CLAUDE.md`, a w DTCode, TachoPing, UstawoZerca i BeautyEffect czytał go dodatkowo co turę z `.claude/CLAUDE.md`.

**Decyzja właściciela (19.12).** W plikach reguł zostaje „Working Mode — Executor Contract” (4 981 B): brief i klauzula STOP, własne pliki i ciche sprawdzenia, testy BE, przeglądarka, recenzenci, kod dla człowieka, gotowa biblioteka. Reszta przeszła dosłownie do `docs/working-mode-architekt.md` dla architekta spoza Claude Code (reguła 4), z dwiema poprawkami rozjazdu: Helium zamiast Hydrogena w pracy pomocniczej oraz wyjątek numeru ADO w komentarzu testu buga (globalny `CLAUDE.md`, 2026-12-18). W MPLRT sekcje wspólne w `AGENTS.md` zastąpił skrót „Project Facts for Executors”; pełne zostały w `.claude/CLAUDE.md`, a bramka `instrukcje.yml` sprawdza zdania kontraktu i wiersze skopiowane do skrótu. `sync-routing.py` pomija DomSztukiFE (właściciel, 2026-12-01).

**Rozmiary (B, przed → po).** `AGENTS.md`: MPLRT_FE 63 997 → 43 381, MPLRT_BE 53 187 → 32 499, ZebraniFE 61 876 → 46 352, ZebraniBE 52 450 → 36 882, PasujeFE 64 557 → 49 033, PasujeBE 58 348 → 42 824, BeautyEffectFE 64 734 → 49 210, BeautyEffectBE 48 964 → 33 440, DTCodeFE 51 566 → 35 998, DTCodeBE 22 361 → 6 793. `.claude/CLAUDE.md` z sekcją: DTCodeFE 52 998 → 37 430, DTCodeBE 21 901 → 6 333, TachoPingBE 34 084 → 18 516, TachoPingFE 29 359 → 13 835, UstawoZercaBE 29 423 → 13 899, UstawoZercaFE 48 556 → 33 032. Do sprawdzenia przy przeglądzie routingu: rundy korekt i znaleziska „kod dla człowieka” w briefach po zmianie wobec linii bazowej archetypów.

**Drugi krok (19.12).** Zebrani: skrót „Project Facts for Executors” jak w MPLRT (`AGENTS.md` FE 46 352 → 43 880 B, BE 36 882 → 34 384 B). Bramka `instrukcje.yml` w Zebrani porównywała kontrakt briefu blok po bloku i padła po pierwszym kroku (przeoczona przy zmianie); przepisana na sprawdzanie zdań kontraktu i wierszy skopiowanych do skrótu. BeautyEffect: `.claude/CLAUDE.md` był kopią `AGENTS.md`, więc architekt czytał co turę cały standard; teraz to plik architekta jak w MPLRT (FE 49 210 → 10 460 B, BE 33 440 → 10 114 B), a `AGENTS.md` ma skrót faktów (FE 44 726 B, BE 28 956 B). DTCodeFE: plik architekta 37 430 → 4 072 B; `AGENTS.md` dostał dwa wyjątki „cinematic”, które miał tylko plik architekta, czyli wykonawcy ich nie widzieli. Pasuje bez zmian: jego `AGENTS.md` jest pisany też dla dewelopera bez układu wielu agentów („Working Alone”), dla którego środowiska, git i wdrożenie są pracą wykonawczą. `sync-routing.py` nie zapisuje już plików architekta BeautyEffect i DTCodeFE. Standard FE/BE bez zmian.

---

## Część 3 — globalny CLAUDE.md z 2026-11-05 sprzed drugiej diety (dosłownie)

# Zasady globalne — dobór silnika do zadania

**Polityka nadrzędna — adaptacyjny dobór per brief (2026-10-04).**
Te reguły obowiązują wszystkie projekty DTCode i ich projektowe streszczenia
FE/BE. Skille projektowe (kanoniczne skille ADO projektów) muszą być z nimi
zgodne; rejestr `D:\projects\DTCode\Claude_Skills\docs\model-routing-evaluation.md`
jest wspólny dla projektów.
Macierz opisuje dopuszczalność i możliwości, nie stały przydział zwykłych
briefów do silnika. Architekt sam wybiera silnik, model i native effort;
nie pyta użytkownika o routing. Odpowiada za plan, samodzielny brief,
dowody i końcową akceptację. W pilotażu architektem pozostaje Opus `xhigh`.

**Dowody jakości.** Główną przesłanką są lokalne wyniki zaakceptowanych
podobnych briefów: pierwsze przejście, rundy korekt, czas do akceptacji,
potwierdzone i odrzucone znaleziska oraz wymagane testy/PRE. Publiczne
rankingi, ceny i indeksy są wyłącznie pomocniczym kontekstem; nie
rozstrzygają samodzielnie ani nie kompensują niespełnionej twardej bramki.
Bez danych lokalnych zachowujesz wymagany poziom jakości i ryzyka,
oznaczasz pewność jako niską i nie tworzysz rankingu z małej próbki.

**Historia i pomiary — poza tym plikiem (dieta instrukcji 2026-11-01).**
Datowane odczyty Artificial Analysis, tabele i porównania kosztu, przebiegi
prób, kalibracje pul i uzasadnienia dawnych decyzji leżą w
`D:\projects\DTCode\Claude_Skills\docs\routing-historia.md` (część 1 to
dosłowna kopia tego pliku sprzed diety). Czytasz je przy przeglądzie
routingu i przed zmianą reguły, nie przy zwykłym briefie; nowe pomiary
dopisujesz tam, nie tutaj. Normatywny jest wyłącznie ten plik.

Mam do dyspozycji **cztery niezależne silniki na pięciu abonamentach** (Gemini
na dwóch kontach Google AI Pro, od 2026-11-02). Przy
każdym zadaniu wymagającym pracy wykonawczej rozważam, **który z nich ma je
wykonać** — zanim zacznę robić je sam lub odruchowo sięgnę po subagenta
Claude'a.

Dane do routingu: **API Artificial Analysis** —
`GET https://artificialanalysis.ai/api/v2/data/llms/models`, nagłówek
`x-api-key: <KLUCZ-AA>`. Każdy effort to osobny rekord
(`gpt-6-1-sol-high` — w AA z łącznikiem zamiast kropki; rekord bez przyrostka
= najwyższy effort modelu: `max` u Claude'a, GPT i Muse, `high` u Gemini
Flash); koszt zadania indeksu jest tylko na stronie modelu
(`artificialanalysis.ai/models/<slug>`).

## Budżety — pięć osobnych kieszeni

| Silnik | Abonament | Jak liczony i odczyt zapasu | Co kosztuje |
| --- | --- | --- | --- |
| Claude | Max 5× (~$100) | okno 5 h + **jeden wspólny limit tygodniowy** na wszystkie modele i apki (reset w niedzielę 04:00) — **największa pula w wartościach bezwzględnych**, ≈ 1 230 $ ekwiwalentu API na tydzień (kalibracja 2026-11-01); odczyt: hook, linia `[limity Claude]` | model **i** effort, przede wszystkim długość kontekstu (reguła 15) |
| Muse (`muse`) | ~100 $/mies. (właściciel 2026-11-04; `muse usage` podaje tier „Power Usage”) | okno 5 h + tydzień z resetem w poniedziałek 00:00 UTC; tydzień ≈ 100–115 $ po cenniku (reguła 8); odczyt: `muse usage --json` w linii `[pule]` (`allowance: null` → `nieznany`); 429 „Subscription quota exhausted” podaje reset (poniedziałek 00:00Z = tydzień, minuty–godziny = okno 5 h) | model (Wonder ≈ 70× Sparka na przebieg), potem kontekst; effort słabo |
| Codex | ChatGPT Plus ($20) | okno 5 h + tydzień; waga wiadomości rośnie z modelem, kontekstem, effortem i narzędziami; odczyt: `codex app-server` (`account/rateLimits/read`) w linii `[pule]` — procent obu okien, reset, darmowe resety (rezerwa bramki, reguły 6–7) | model **i** effort |
| Gemini (`agy`) | Google AI Pro (~$20) × **2 konta** (od 2026-11-02): **A** — natywnie na Windows (`-GeminiHost windows`, domyślne dla zapisu), **B** — w WSL (`-GeminiHost wsl`, użytkownik `gemini2`, tylko odczyt, domyślne dla odczytu) | Antigravity CLI; **każde konto ma własne** dwie pule (Gemini / Claude+GPT), każda okno 5 h + tydzień; wyłącznie Gemini 3.8 Flash (decyzja właściciela 2026-11-01); odczytu zapasu brak (`agy -p "/quota"` bez interfejsu nie działa) — wrapper zapisuje każde 429 „Individual quota reached … Resets in …” z czasem resetu per konto (`~/.claude/limity/gemini-konta.json`, od 2026-11-02), hook pokazuje je w linii `[pule]` (`Gemini: A …, B …`); 429 = `zablokowany` tylko dla tego konta; 503 „Eligibility check failed” wrapper ponawia sam | model (effort jest w nazwie modelu) |

Limity **nie przelewają się między silnikami** ani między kontami Gemini —
wyczerpany Muse nie uszczupla Claude'a. Ale **wewnątrz Claude'a jest jedna wspólna pula**, obejmująca wszystkie
modele oraz przeglądarkę, apkę mobilną i Claude Code: przesiadka na słabszy model
**nie odblokowuje** limitu, który już wyczerpałem — pomaga wyłącznie niższym
tempem spalania. Największą część puli Claude'a zużywa sesja architekta
(68 % kosztu w pomiarze 2026-11-01) — jej kontekst oszczędzasz najpierw.

### Twarde bramki — przed porównaniem kosztu lub preferencji

Jednostką decyzji jest brief wykonawczy albo recenzencki, nie work item
ADO. Najpierw opisujesz stawkę/skutki błędu, niepewność/nowość, zależności
i pliki, potrzebne narzędzia/uprawnienia/kontekst, test oracle i kryteria
akceptacji. Odrzucasz każdą parę model–native effort, która nie spełnia
któregokolwiek warunku:

- High-stakes: uwierzytelnianie i sesja, płatności, poświadczenia/PIN-y
  dostępowe, migracje danych, naliczanie wartości (punkty, nagrody, salda),
  jednorazowe kody i limity prób oraz briefy za trudne dla Sonneta
  (współbieżność, niezmienniki bezpieczeństwa, logika przekrojowa z cichym
  błędem) pozostają na `wykonawca-opus` — Opus `xhigh` (jedynym
  dopuszczonym wyjątkiem jest ramię próby C2 z reguły 14). Projekt
  doprecyzowuje własną listę w swoich regułach projektowych i swoim skillu.
  Chodzi o pliki niosące niezmiennik, nie wolumen ani ekran/style/i18n bez
  tego niezmiennika. Jedyny zachowany wyjątek blokady hooka opisuje
  reguła 2. Gemini nigdy nie dostaje high-stakes; Codex nie zastępuje tu
  Opusa.
- Wykonawca ekranu z Figmy ma faktyczny Figma MCP i sam pobiera
  `get_design_context`. Link lub transkrypcja nie zastępują dostępu.
  Muse i Gemini odpadają; Claude lub Codex muszą mieć dostęp potwierdzony
  w konkretnej sesji.
- Narzędzia, repo FE/BE, uprawnienia i niezbędny kontekst są faktycznie
  dostępne. Wykonawca może bezpiecznie zapisać i zweryfikować własne pliki,
  a recenzent ma tylko odczyt. Zewnętrzny worker dostaje samodzielny
  brief; nie zakładasz dziedziczenia kontekstu sesji.
- Recenzent ma zdolności odpowiednie do stawki oraz inną rodzinę niż autor.
  Sonnet/Opus/Haiku/Fable to rodzina Claude; Sol/Terra/Luna/Astra to rodzina
  Codex; Muse (Wonder Full, Wonder, Spark) i Gemini to odrębne rodziny.
  Fable nie recenzuje. Niezależność końcowej bramki Sol wobec plików
  niezmiennika oraz warunki briefów Codexa w funkcji high-stakes (≤ 5
  plików, effort ≤ `high`, zapas tygodnia na bramkę wg `[pule]`, po
  limicie żadnych kolejnych, recenzja fali spoza rodziny Codex) — reguły
  6–7.
- Jeden brief obejmuje jedną warstwę, równoległe cele są rozłączne,
  a wymagane sprawdzenia są wykonalne. Obowiązują reguły 14–15.
- Model i native effort są obsługiwane przez wybrane narzędzie.
  Agent Claude'a jest nazwany, z effortem zapisanym w definicji; nie
  podstawiasz gołego `Agent` dziedziczącego effort i nie obchodzisz hooka.
- Ograniczenia skilli pomocniczych, zwłaszcza `qasphere-test-generator`,
  pozostają twarde; ogólny routing ich nie nadpisuje.

### Preferencje — wyłącznie wśród dopuszczonych kandydatów

Wybierasz wykonawcę i recenzenta per brief na podstawie lokalnych wyników
podobnego archetypu, spodziewanych korekt, czasu do akceptacji i wiarygodnego
sygnału dostępności. Złożoność, nowość i zależności wpływają na dobór effortu.
Codex jest pełnoprawnym kandydatem od planowania, bez czekania na limit
innej linii. Dotychczasowe wyniki Spark/Gemini w recenzji, Sola w researchu
i Sparka w audycie SCSS (zmierzone na Sparku 1.3, nie na Wonderze) są
preferencjami do ponownej oceny, nie wyłącznością ani automatyczną
kolejnością silników.

Dla wykonawcy i recenzenta zapisujesz linię, dokładny model + native effort,
krótkie uzasadnienie, pewność, dopuszczone alternatywy (lub jawnie brak)
i status dostępności ze źródłem i czasem sygnału. `high`, `xhigh` i `max`
różnych dostawców nie są równoważne. Nie dodajesz scoringu, wymyślonych
procentów ani sztywnego progu kosztu. Celem jest zaakceptowany wynik
w dostępnej przepustowości, nie wyczerpanie limitów lub najtańszy pierwszy
przebieg. Koszty i ograniczenia effortu poszczególnych silników poniżej
stosujesz w decyzji konkretnego briefu.

## Macierz możliwości, uprawnień i twardych ograniczeń

Wskazane efforty są natywnymi konfiguracjami danej linii. Przed wywołaniem
potwierdzasz obsługę pary i narzędzi; sama nazwa modelu nie dowodzi dostępu.
Status dostępności jest ustalany na czas decyzji wg reguły 2, nie wpisany
na stałe. Możliwość wykonania nie oznacza automatycznego przydziału.

| Linia / model / native effort | Możliwości, narzędzia i uprawnienia | Twarde bramki i rodzina recenzji | Sygnał dostępności |
| --- | --- | --- | --- |
| Sesja główna — Opus `xhigh` | plan, decyzje, briefy, WCAG/tokeny, dowody, triaż i odbiór ADO | architekt; bez kodu/testów poza regułą 11; rodzina Claude | hook Claude'a |
| `koordynator-fali` — Sonnet 5.5 `high` (pilotaż D, reguły 4 i 14) | wykonanie pakietu fali napisanego przez architekta: uruchomienie briefów, walidacja diffu i cichych sprawdzeń, recenzje, obalanie P0/P1, korekty, raport | bez kodu, bez zmiany decyzji, bez fal z plikami niezmiennika; odbiór zostaje u architekta; rodzina Claude | hook Claude'a |
| `wykonawca-opus` — Opus `xhigh` | repo FE/BE i narzędzia sesji po potwierdzeniu; zapis plików niezmiennika high-stakes albo briefu za trudnego dla Sonneta | nie wolumen, ekran/style/i18n bez niezmiennika; brief wymienia pliki niezmiennika (reguła 3); hook; nie recenzuje Claude | hook Claude'a |
| `wykonawca-sonnet-xhigh` — Sonnet 5.5 `xhigh` (próba C2, reguła 14) | pliki niezmiennika high-stakes wyłącznie jako ramię próby, naprzemiennie z `wykonawca-opus` | poza próbą nie dostaje briefów; nie recenzuje Claude | hook Claude'a |
| `wykonawca` — Sonnet 5.5 `high` | Figma MCP, kontekst sesji i repo FE/BE; zapis/implementacja, inne narzędzia po potwierdzeniu | jedna warstwa; bez niezmienników wymagających Opusa; brief bez Figmy tylko z powodem (reguła 3); nie recenzuje Claude | hook Claude'a |
| Muse — `muse-spark-1.3-contributor`, `muse-wonder-1.0-contributor`, `muse-wonder-full-1.0-contributor`; każdy `minimal / low / medium / high / xhigh / max` (`none` i `ultra` wrapper odrzuca); para per archetyp briefu (reguła 8) | `-Engine spark`, natywnie na Windows (`-MuseHost windows`, zawsze z `--no-foreign-personal-context`) albo w WSL (tryb awaryjny); `-Access write`: Node/dotnet, własne testy, MCP ADO/Playwright/Angular/QA Sphere/Mikrus; `-Access read`: audyt i recenzja | bez Figmy, gita i `npm install`; high-stakes tylko wyjątek reguły 2; nie recenzuje Muse (Wonder i Spark to jedna rodzina); rozłączne cele, bez limitu slotów; Wonder w limicie wrappera (10 / tydzień, 3 / dzień) | linia `[pule]` (`muse usage`), komunikaty wrappera i raporty (429 z resetem w poniedziałek 00:00Z = `zablokowany` do resetu), licznik Wondera we wrapperze |
| Gemini — `agy`, wyłącznie `gemini-3.8-flash-low`, `gemini-3.8-flash-medium`, `gemini-3.8-flash-high`; effort w sufiksie; dwa konta (`-GeminiHost`) | **Konto B** (`wsl`, od 2026-11-02, **domyślne dla `-Access read`**): WSL Ubuntu, użytkownik `gemini2`, **wyłącznie odczyt** `D:\projects\DTCode` i stron WWW — recenzja, research, audyt dokumentów, recenzja QA Sphere; bez MCP i bez powłoki. **Konto A** (`windows`, domyślne dla `-Access write`): Windows, zapis i własny lint/test; MCP ADO/Playwright/Angular/QA Sphere/Mikrus. Brief ma ścieżki Windows — dla B wrapper tłumaczy je na `/mnt/d/…` (poza blokami kodu; ścieżka ze spacją w backtickach) | nigdy high-stakes, Figma; bez modeli Claude/GPT w `agy`; absolutne ścieżki, jawny odczyt `AGENTS.md`; recenzja bez powłoki wg `external-workers`; nie recenzuje Gemini — **A i B to jedna rodzina**; **wszystko, co umie B, idzie najpierw na B** (decyzja właściciela 2026-11-02), żeby pula A została na zadania, których B nie zrobi: odczyt na A tylko z `-GeminiPowod "<powód>"` zapisanym w rekordzie (B zablokowane, 3 × 503 na B, brief wymaga MCP); materiał spoza `D:\projects\DTCode` kopiujesz do `_robocze`; wrapper nigdy nie przełącza kont sam i odmawia startu na koncie z zapisaną blokadą 429 | linia `[pule]` (`Gemini: A …, B …` z `gemini-konta.json`), odmowy i komunikaty wrappera per konto; 3 × 503 = rzeczywiste niepowodzenie, ponowna kwalifikacja |
| Codex — `gpt-6.1-sol` i `gpt-6.1-terra`: `low / medium / high / xhigh / max / ultra`; `gpt-6-luna`: `low / medium / high / xhigh / max` | implementacja/testy/research; Figma i Playwright po potwierdzeniu w sesji; `-Mode review` do odczytu | pełnoprawny kandydat; implementacja i testy porcjami ≤ 5 plików, recenzja zawsze w całości; bez plików niezmiennika; w funkcji high-stakes wg reguły 7; nie recenzuje Codexa; research bez poleceń powłoki | linia `[pule]` (`codex app-server`), komunikaty wrappera i raporty |
| `tester` — Haiku 5.5 `xhigh` | Vitest/AXE/xunit i czerwony test Buga | test przed łatką, odrębne briefy; autor łatki nie edytuje testu; rodzina Claude | hook Claude'a |
| `mechanik` — Haiku 5.5 `low` | mechaniczne klucze i18n/rename/przeniesienie pliku | nie implementacja high-stakes; rodzina Claude | hook Claude'a, zachowany wyjątek CZERWONEGO |
| `zwiadowca` — Haiku 5.5 `low` | fakty z repo przed decyzją | tylko odczyt; rodzina Claude | hook Claude'a, zachowany wyjątek CZERWONEGO |
| `audytor-a11y` — Opus `high` | delegowany audyt kontrastu/fokusu/tokenów | audyt, nie przejęcie implementacji; nie recenzuje Claude | hook Claude'a |
| QA Sphere — Muse: Spark 1.3 `max`, także w funkcji high-stakes (reguła 8); Gemini `-Access write` gdy Muse zajęty lub z limitem | plik podglądu wg `qasphere-test-generator`; publikacja/poprawki/weryfikacja architekta skryptem `qas.py` | plik Muse → Gemini `-Access read`, plik Gemini → Muse `-Access read`; sesja nie pisze przypadków ani nie woła `create_test_case`/`update_test_case` | procedura pomocniczego skilla, ogólny routing jej nie zastępuje |
| Bramka końcowa — `gpt-6.1-sol` `max` | tylko odczyt, cały feature high-stakes po recenzjach fal, osobno FE i BE, sekwencyjnie | reguła 6: niezależna wobec autora plików niezmiennika, nie zastępuje recenzji fal, nie jest zwykłym przydziałem | rzeczywisty limit blokuje bramkę, bez obniżenia modelu/effortu; darmowy reset Codexa = rezerwa (reguła 6) |
| Pozostali niezależni recenzenci — Muse/Gemini/Codex z jawnie wybraną parą | odczyt repo i dowodów właściwych dla briefu | zdolność odpowiednia do stawki, inna rodzina niż autor; Fable wykluczony | kwalifikacja wg bieżącego sygnału, bez stałego fallbacku |

### Koszt — zasady stałe (liczby i porównania: archiwum)

- Datowane pomiary, ceny i porównania to kontekst o określonych
  modelach/effortach, nie bieżący zapas abonamentu, wynik nowego briefu ani
  kolejność silników. Wnioski o jakości sprawdzasz w lokalnym rejestrze.
  Stałe bramki ryzyka i końcowa bramka Sol `max` mają pierwszeństwo.
  Historyczne porównanie nie stanowi automatycznego fallbacku.
- Porównujesz koszt zadania (cena × gadatliwość), nie cenę tokenu: równy
  indeks nie znaczy równego kosztu.
- W puli Claude'a koszt to głównie ponowne czytanie kontekstu, a effort
  działa na 9–18 % kosztu — to dźwignia jakości, nie kosztu (reguła 15).
  W Muse dźwignią jest model, potem długość kontekstu, a effort na końcu
  (reguła 8). W recenzji ~80 % kosztu to czytanie kodu — dźwignią jest
  wybór diffów, nie effort.
- Modele agentów są przypięte pełnym ID: `claude-sonnet-5-5` (`wykonawca`,
  `wykonawca-sonnet-xhigh`, `koordynator-fali`; Claude Code ≥ 2.1.284)
  i `claude-haiku-5-5` (`tester`, `mechanik`, `zwiadowca`; Claude Code
  ≥ 2.1.296 — starszy klient pod aliasem `haiku` daje Haiku 4.5).

## Twarde reguły

1. **Subagenta Claude'a wywołuję wyłącznie jako nazwanego agenta z
   `~/.claude/agents/`** (`wykonawca`, `wykonawca-opus`, `tester`,
   `mechanik`, `zwiadowca`, `audytor-a11y`; w pilotażu i próbie z reguły 14
   także `koordynator-fali` i `wykonawca-sonnet-xhigh`). Gołe `Agent`
   z samym `model` **dziedziczy effort sesji** — narzędzie nie ma parametru
   `effort`, ma go tylko definicja agenta. Każde takie wywołanie to Sonnet
   lub Haiku myślący jak Opus.

2. **Sygnały dostępności i ponowna kwalifikacja po limicie.**
   Nie pytasz o ręczne `/usage`. Hook `~/.claude/bin/limity-hook.mjs`
   czyta endpoint co ≤ 90 s i dopisuje `[limity Claude]` oraz `[pule]`
   (Codex z `codex app-server`, Muse z `muse usage --json`; plik
   `~/.claude/limity/pule.json` odświeża w tle `limity-pul.py`, najwyżej
   co 10 min); wrappery zewnętrzne dostarczają rzeczywiste komunikaty
   i raporty przebiegów.

   Status zapisujesz dla wybranej pary ze źródłem i czasem:
   `znany` = wiarygodny bieżący odczyt (także świeża linia `[pule]`);
   `ostrzegawczy` = ostrzeżenie (np. ŻÓŁTY); `zablokowany` = blokada
   hooka/CZERWONY lub rzeczywisty limit; `nieznany` = brak wiarygodnego
   odczytu zapasu. Historia przydziałów i raport tokenów nie dają procentu
   pozostałego limitu. Nie wymyślasz procentów ani nie wymagasz jednakowego
   pomiaru różnych abonamentów.

   ŻÓŁTY ostrzega, nie blokuje mocnego wykonawcy na zapas. CZERWONY
   blokuje subagentów Claude'a poza `zwiadowca` i `mechanik`.
   Zachowany wyjątek `[konieczny: powód]` dla krytycznego briefu wymaga
   zgłoszenia użytkownikowi; nie rozszerzasz go ze względu na koszt.
   Przy CZERWONYM brief `wykonawca-opus` może trafić do Muse Wonder
   Full `max` (w limicie Wondera, reguła 8) albo czekać — nigdy do Gemini,
   Sonneta ani Codexa. Ten wyjątek nie otwiera high-stakes na inne linie.

   **Tempo tygodnia (od 2026-11-01, podgląd do 2026-11-08).** Hook dopisuje
   do linii `[limity Claude]` wyprzedzenie zużycia tygodnia wobec tempa
   liniowego: powyżej +10 pp — fazy bez niezmiennika do `koordynator-fali`
   (pilotaż), recenzje poza Wonderem, briefy bez Figmy poza Claude'em;
   powyżej +20 pp — na Opusie tylko projekt, pliki niezmiennika i odbiór.
   To wskazówka, nie blokada; progi ŻÓŁTY i CZERWONY bez zmian. Po
   tygodniu podglądu decyzję o utrzymaniu zapisujesz w rejestrze.

   Limit albo rzeczywiste niepowodzenie nie uruchamiają stałej kolejności
   fallbacków. Odbierasz stan artefaktów, aktualizujesz sygnał (limit →
   `zablokowany`), ponownie kwalifikujesz wykonawcę lub recenzenta
   i zapisujesz nową parę model/native effort, powód, pewność i alternatywy.
   Figma nadal wymaga faktycznego MCP, recenzja innej rodziny, a testy
   właściwego oracle. Bramka Sol `max` zachowuje model i effort;
   jej limit nie uprawnia do słabszej bramki. Gemini po 3 × 503 traktujesz
   jako rzeczywiste niepowodzenie linii i ponownie oceniasz kandydatów.

   Gdy żadna bezpieczna linia nie jest dostępna, zatrzymujesz zadanie
   i zgłaszasz blokadę z brakującym warunkiem. Zmianę linii meldujesz
   jednym zdaniem. Po resecie limitu ponownie kwalifikujesz kandydatów,
   bez automatycznego powrotu do stałego przydziału.

3. **Kwalifikacja wykonawcy zamiast stałego przydziału do linii.**
   Zwykłe briefy bez niezmiennika high-stakes mogą trafić do każdej
   kwalifikującej się linii, także Codexa już w planie. Dostęp do Figmy,
   narzędzi/test oracle i kontekstu oraz uprawnienia są bramkami, nie
   argumentami do równoważenia ceną. Wykonawca ekranu sam czyta Figmę;
   Muse/Gemini dostają samodzielny tekstowy brief niewymagający makiety.

   **Brief bez Figmy i bez niezmiennika — najpierw poza pulą Claude'a (od
   2026-11-01).** Taki brief kwalifikujesz najpierw do Sparka `max` albo
   krótkiego briefu Codexa (≤ 5 plików). `wykonawca` (Sonnet) dostaje go
   tylko z powodem zapisanym w briefie: potrzebny kontekst sesji, linia
   Muse/Codex niedostępna albo bez zapasu, lokalny wynik archetypu
   przemawia za Sonnetem. Jakość pozostaje kryterium: recenzja innej
   rodziny i odbiór architekta bez zmian.

   **Plaster wysokiej stawki dzielisz na pliki niezmiennika i resztę (od
   2026-11-01).** Brief `wykonawca-opus` wymienia imiennie pliki niosące
   niezmiennik, z uzasadnieniem dla każdego. Reszta plastra (DTO,
   mapowania, podpięcie endpointu, ekran, i18n, testy bez niezmiennika)
   idzie osobnym briefem tej samej fali do innej kwalifikującej się linii —
   o ile pliki są rozłączne, a kontrakt między nimi (sygnatury, kształt
   DTO) oba briefy zapisują dosłownie; inaczej zostają w jednym briefie
   Opusa. Wpis rejestru podaje „pliki niezmiennika / pliki briefu”.

   Przydział planujesz w falach o rozłącznych plikach, jedną warstwą
   na brief. Wykonawca sprawdza tylko własne pliki i raportuje zwięźle;
   architekt odbiera rzeczywiste artefakty oraz pełne sprawdzenia fali.
   Koszt korekt i czas do akceptacji liczą się razem z kosztem pierwszego
   przebiegu. Nie traktujesz publicznego indeksu ani samej ceny tokenu
   jako dowodu jakości. Ograniczenia `external-workers` i skilli
   pomocniczych pozostają wiążące.

4. **Architekt pozostaje na Opusie `xhigh` w pierwszym pilotażu.**
   Odpowiada za dokumentację źródłową, decyzje, plan, briefy, wymagania
   narzędziowe, dowody, triaż i końcową akceptację. Nie pisze kodu/testów
   poza jednolinijkowym wyjątkiem reguły 11. Niewiadome dotyczące produktu,
   API, danych, bezpieczeństwa lub odbioru wracają do właściciela;
   pytania o wybór silnika rozstrzyga sam architekt. Zmiana routingu
   wykonawców nie zmienia architekta ani jego effortu.

   **Pilotaż koordynatora fali (od 2026-11-01).** Falę bez plików
   niezmiennika architekt może przekazać agentowi `koordynator-fali`
   (Sonnet 5.5 `high`) jako **pakiet fali**: komplet briefów napisanych przez
   architekta, wykonawca i recenzent per brief z dopuszczonymi
   alternatywami, polecenia walidacji i kryteria odbioru. Koordynator
   uruchamia briefy, waliduje diff i ciche sprawdzenia, zleca recenzje,
   obala lub potwierdza P0/P1, odsyła korekty do autora i oddaje zwięzły
   raport z dosłownymi odpowiedziami „Co uważasz za błędne w tej
   specyfikacji?”. Nie pisze kodu i nie zmienia decyzji. Odbiór fali
   (pełne lint/test/build, raport, wyrywkowy diff) zostaje u architekta.
   Kryterium pilotażu — reguła 14.

   Gdy pula Claude'a jest wyczerpana, właściciel może prowadzić sesję
   architekta na Gemini 3.8 Flash; reguły tego pliku obowiązują ją tak samo
   (Gemini nadal nie pisze high-stakes, a pliki niezmiennika czekają albo
   idą wyjątkiem CZERWONEGO z reguły 2).

5. **Start każdego subagenta Claude'a kosztuje ~58 k tokenów promptu**
   (zmierzone 2026-09-16) — drobiazgi łączę w jeden brief, nie rozsyłam
   pięciu wywołań po jednej linii.

6. **Bramka high-stakes — `gpt-6.1-sol` `max` (od 2026-10-05).**
   Fable nie recenzuje: jest z rodziny Sonneta i Opusa. Dla feature'a
   z uwierzytelnianiem/sesją, płatnościami, poświadczeniami/PIN-ami
   dostępowymi, migracją danych, naliczaniem wartości (punkty, nagrody,
   salda), jednorazowymi kodami albo limitami prób — według listy
   doprecyzowanej w regułach projektu — zachowujesz jedną końcową recenzję
   całego diffu przez `gpt-6.1-sol` `max`, po recenzjach fal i ich
   poprawkach, przed bramą potwierdzenia. Tylko odczyt i inna rodzina niż
   autor plików niezmiennika — te zawsze pisze `wykonawca-opus` (wyjątek
   CZERWONEGO: Muse Wonder Full `max`; ramię próby C2:
   `wykonawca-sonnet-xhigh`). Briefy Codexa bez niezmiennika w tej funkcji
   bramka też czyta, ale dla nich nie zastępuje recenzji fali z rodziny
   innej niż Codex (reguły 7 i 13). Recenzji nie dzielisz na porcje;
   bramka końcowa zawsze czyta cały diff w jednym przebiegu.

   Koszt wejścia (recenzja to w ~80 % czytanie kodu) i dotychczasowe
   lokalne znaleziska uzasadniają bramkę raz na feature, nie na etap.
   Przy dużym diffie bramka idzie osobno na każde repozytorium (FE, BE),
   sekwencyjnie — każde w całości, w jednym przebiegu. Nie obniżasz jej
   modelu ani effortu dla oszczędności ani po limicie. Twarda bramka nie
   staje się automatycznym wyborem Sola `max` dla zwykłych briefów.

   `gpt-6-astra` nie jest bramką — `max` nie mieści się w ChatGPT Plus
   (decyzja właściciela 2026-10-05; pomiary w archiwum). Gdy Codex jest
   zablokowany limitem, bramka czeka na reset albo — za zgodą właściciela —
   korzysta z darmowego pełnego resetu Codexa (reguła 7). Jednorazowe
   odstępstwa właściciela (np. bramka na Sparku `max` dla PBI #1604 +
   #2370, 2026-10-05) są decyzjami dla danej funkcji, nie zastępstwem
   z reguły.

7. **Codex — dopuszczalny od planowania, z kosztem i effortem per brief.**
   `gpt-6.1-sol` i `gpt-6.1-terra` obsługują natywne `low/medium/high/xhigh/max/ultra`,
   a `gpt-6-luna` `low/medium/high/xhigh/max`; potwierdzasz obsługę
   w danym narzędziu. Nie wysyłasz nieobsługiwanego effortu, nie utożsamiasz
   go z Claude'em/Muse/Gemini i nie wybierasz niższego effortu
   wbrew stawce. Bez automatycznego `research → Sol medium` ani
   `recenzja → Sol high`.

   Implementacja/testy/research/audyt i recenzja są dopuszczalne po
   kwalifikacji; implementację i testy dzielisz na porcje ≤ 5 plików.
   Recenzji nie dzielisz na porcje; bramka końcowa z reguły 6 zawsze czyta
   cały diff w jednym przebiegu. Figma/Playwright wymagają
   potwierdzonego dostępu. Research bez poleceń powłoki, recenzja
   `-Mode review` tylko do odczytu, nie własna rodzina. Codex nie
   przejmuje high-stakes wymagającego Opusa: pliki niosące niezmiennik
   zawsze pisze `wykonawca-opus` (wyjątek CZERWONEGO: Muse Wonder Full
   `max`; ramię próby C2), więc końcowa bramka Sol z rodziny Codex jest
   wobec nich niezależna. W funkcji high-stakes Codex może pisać briefy bez
   niezmiennika (ekrany, szablony, style, i18n, testy bez niezmiennika);
   ich niezależność zapewnia recenzja fali z rodziny innej niż Codex.
   Bramka czyta cały diff funkcji, także te pliki, ale dla nich nie
   zastępuje recenzji fali. Limit powoduje ponowną kwalifikację wg
   reguły 2, nie z góry wskazaną słabszą linię. Adapter Codexa zachowuje
   własne ograniczenia narzędzi.

   **Pula Codexa.** Codex działa na ChatGPT Plus — najmniejszej puli.
   Zapas czytasz z linii `[pule]` (`codex app-server` →
   `account/rateLimits/read`: procent okna 5 h i tygodnia, czas resetu,
   darmowe resety) — świeży odczyt to sygnał `znany`, brak odczytu
   `nieznany`; procentu nie szacujesz z historii ani z ceny. W funkcji
   high-stakes Codex dostaje co najwyżej krótkie briefy bez niezmiennika
   (≤ 5 plików, effort nie wyższy niż `high`) i tylko wtedy, gdy tydzień
   zostawia zapas na bramkę; dłuższe lub cięższe idą do innej dopuszczonej
   linii. Po pierwszym komunikacie limitu Codexa przed bramką (sygnał
   `zablokowany`) nie przydzielasz mu kolejnych briefów tej funkcji —
   bramka ma pierwszeństwo. **Darmowy pełny reset** (tydzień + 5 h, ważny
   do 2026-11-30) to rezerwa bramki: gdy limit blokuje bramkę, proponujesz
   go właścicielowi zamiast czekania; na zwykłe briefy go nie zużywasz.
   Ogólnie przy kwalifikacji Codexa liczysz zużycie jego puli: bez długich
   przebiegów i bez wysokich effortów nieuzasadnionych briefem.

   **Terra (od 2026-11-04).** `gpt-6.1-terra` `max` jest kandydatem
   wszędzie tam, gdzie wybrałbyś Sola `high` albo `medium` (implementacja
   i testy ≤ 5 plików, research, recenzja niskiej i średniej stawki): indeks
   AA ≥ Sola `high`, a nasze przebiegi Codexa płacą głównie za wejście
   (~85 % kosztu Sola `high`), które u Terry kosztuje połowę — szacunkowo
   ~0,7 kosztu przebiegu, pewność niska (pomiary: archiwum). Terra
   `high`/`xhigh` są tańsze, ale słabsze o 5–8 pkt indeksu — nie zastępują
   Sola `high` bez powodu w briefie. Terra nie jest bramką z reguły 6
   (zostaje Sol `max`) i do potwierdzenia lokalnymi wynikami (≥ 5
   zaakceptowanych briefów Terry w rejestrze, rundy i potwierdzone
   znaleziska nie gorsze niż Sol `high`) nie recenzuje plików niezmiennika.
   Terra to rodzina Codex.

   Pary model–effort Codexa (żaden GPT-6 nie ma `minimal`; Luna bez
   `ultra`) i wymagania wersji CLI (GPT-6 ≥ 0.155, `gpt-6.1-sol`
   i `gpt-6.1-terra` ≥ 0.159.2) egzekwuje wrapper i opisuje skill
   `external-workers`.

8. **Muse — model i effort per archetyp briefu, twardy limit Wondera (od
   2026-10-20; kalibracja i limit we wrapperze od 2026-11-01).** Linia Muse
   ma dwa szczeble kosztu, bez pośredniego: Spark 1.3 contributor
   (≈ 0,045 $ po cenniku, ≈ 0,045 % tygodnia na przebieg `max`) i Wonder
   (≈ 3,2 $, ≈ 3,2 % tygodnia; Full i 1.0 tak samo — cennik nie daje
   Wonderowi trybu contributor, choć katalog podaje `-contributor`).
   Tydzień ≈ 100–115 $ po cenniku (pomiar 2026-11-04: 7 odczytów `museUsage`
   wobec kosztu sesji, pewność średnia). Pulę Muse wyczerpuje Wonder, nie
   Spark: 1 Wonder ≈ 70 Sparków, 80 % zużycia tygodnia do 04.11. Parę wyznacza archetyp briefu:

   | Archetyp briefu w linii Muse | Para | Dowód |
   | --- | --- | --- |
   | Wyjątek CZERWONEGO (plik niezmiennika `wykonawca-opus`); recenzja fali plików niezmiennika high-stakes | Wonder Full `max`, w limicie Wondera | najbliżej Opusa `xhigh`; recenzje 15–20.10: potwierdzone P1, 0 obalonych P0/P1 |
   | Implementacja bez niezmiennika (ekran bez Figmy, serwis, BE CRUD, testy), złożony brief bez niezmiennika, rewizje dokumentacji, audyt SCSS, QA Sphere (także w funkcji high-stakes), korekty `-K`, ponowna recenzja poprawek, recenzja niskiej i średniej stawki | Spark 1.3 `max` | 12–14.10: briefy 0–1 rundy z wykonania; Wonder Full dawał tu ten sam wynik za ~70× puli |
   | Operacyjne: worker przeglądarki (`pwcli`), zakup na PRE, pozycje ADO, korekta z gotową treścią (≤ 3 pliki) | Spark 1.3 `high` | mało rozumowania; 0,35 rundy z wykonania |
   | Sonda dostępu, podbicie wersji | Spark 1.3 `low` | — |

   **Wonder 1.0 nie ma archetypu** — za tę samą cenę bierzesz silniejszego
   Full; przydzielasz go tylko z powodem zapisanym w briefie i rejestrze,
   liczy się do limitu jak Full. Parę wyższą niż w tabeli bierzesz tylko
   z powodem zapisanym w briefie i we wpisie rejestru (np. Spark `high` →
   `max` po `NEED_FALLBACK`/`LOOP` przeglądarki, Spark → Wonder Full przy
   recenzji, której stawka okazała się high-stakes). Oszczędzasz modelem
   i krótszym briefem (reguła 15), nie zejściem z `max` na `xhigh`. Spark
   zawsze z sufiksem `-contributor` — bez niego kosztuje wg cennika 12–75×
   więcej.

   **Limit Wondera egzekwuje wrapper (od 2026-11-01).** `worker-run.ps1`
   (`worker-wonder-cap.ps1`) liczy rekordy `worker-status\spark-*.json`
   z modelem Wonder — Full i 1.0 razem, każdy status, także przerwane i 429
   — i odmawia startu ponad **10 przebiegów w tygodniu** (od poniedziałku
   00:00 UTC) albo **3 w dniu** (od północy lokalnej), czyli ~50 % puli
   na Wondera, reszta dla Sparka. Wyjątek CZERWONEGO mieści się w tym
   limicie — nie ma osobnej ścieżki. Obejście wyłącznie parametrem
   `-WonderPowod "<powód>"`, zapisywanym w rekordzie: tylko dla
   krytycznego briefu i z meldunkiem dla użytkownika, jak znacznik
   `[konieczny]` (reguła 2); koszt ani wygoda nie są powodem. Przed
   przebiegiem Wondera wrapper zapisuje w rekordzie odczyt
   `muse usage --json` (`museUsage`). Po limicie recenzja plików
   niezmiennika idzie do innej dopuszczonej rodziny (Sol `high` z uwagą na
   pulę Codexa przed bramką, reguła 7) albo czeka na następny dzień;
   wyjątek CZERWONEGO czeka. Brief Wondera trzyma kontekst krótko — diff
   plików niezmiennika i ich specyfikacja, bez przeglądu całego repo. 429
   z resetem w poniedziałek 00:00Z oznacza `zablokowany` do resetu
   (reguła 2). Pliki niezmiennika high-stakes poza wyjątkiem CZERWONEGO
   nadal pisze wyłącznie `wykonawca-opus` (decyzja właściciela
   2026-10-12; próba C2 — reguła 14) — wyższy indeks Wondera Full nie
   otwiera high-stakes. Ograniczenia narzędzi/uprawnień macierzy pozostają
   twarde; brak Figmy nie jest kosztem do skompensowania.

   **Muse natywnie na Windows (od 2026-11-01).** `muse` jest zainstalowany
   natywnie (`%LOCALAPPDATA%\Programs\muse`): wrapper z `-MuseHost windows`
   uruchamia binarkę wprost — bez tłumaczenia ścieżek, z zapisem na C:
   i z Node/dotnet bez interopu. Wrapper **zawsze** dodaje
   `--no-foreign-personal-context`: bez tej flagi Muse wczytuje globalny
   `CLAUDE.md` i skille Claude'a/Codexa jako własne reguły i zaczyna
   planować zamiast wykonać brief. MCP i skille Muse na Windows są
   skonfigurowane osobno od WSL (`%USERPROFILE%\.config\muse`). Domyślnym
   hostem wrappera Windows zostaje po sondzie na prawdziwym przebiegu;
   WSL (`-MuseHost wsl`) zostaje trybem awaryjnym. Mechanika: skill
   `external-workers`.

   Ocena po 10–15 istotnych briefach Muse w tym podziale: czy tydzień
   dociąga do niedzieli, ile przebiegów Wondera wobec limitu, rundy
   z wykonania per para, potwierdzone i obalone P0/P1 Sparka `max`
   w recenzjach średniej stawki i w QA Sphere funkcji high-stakes.
   Historia linii Muse i kalibracje — archiwum.

9. **Wynik obcego silnika zawsze waliduję** — czytam diff, uruchamiam `lint`,
   testy i build. Raport workera **nie jest dowodem** (zasada „evidence closes
   a task" obowiązuje tu podwójnie).
10. **Brief dla workera musi być samowystarczalny.** Muse i Codex startują bez
    kontekstu rozmowy. Braku kontekstu nie nadrobią domysłem — zrobią coś innego.
11. Jeśli zadanie jest **pytaniem, jednolinijkową zmianą albo czymś, gdzie
    napisanie briefu kosztuje więcej niż wykonanie** — robię je sam. Routing nie
    jest obowiązkiem delegowania.
12. **Zmiana pary po limicie lub niedostępności.** Architekt sam ponownie
    kwalifikuje brief i wybiera dopuszczoną parę model–effort, uwzględniając
    złożoność, niepewność, ryzyko, aktualną dostępność, faktyczne narzędzia
    i lokalne wyniki zaakceptowanych briefów oraz wszystkie twarde bramki.
    Melduje zmianę jednym zdaniem i nie pyta użytkownika o routing.
    Brak dopuszczonej pary oznacza blokadę briefu, nie obejście ograniczeń.

13. **Niezależna recenzja po każdej fali, adaptacyjny wybór recenzenta.**
    Przed rozpoczęciem zależnej fali kwalifikujesz i wybierasz recenzenta
    per brief: tylko odczyt, właściwy kontekst/narzędzia, zdolność odpowiednia
    do stawki oraz inna rodzina niż autor. Wyższa stawka wymaga wyższej
    klasy recenzji. Przy niskiej stawce preferujesz Sola `high` (albo
    Terrę `max`, reguła 7) albo Gemini `high` przed Muse (decyzja właściciela 2026-10-12: Spark
    zgłaszał najwięcej P0/P1 do obalenia; preferencja zostaje też ze
    względu na tygodniową pulę Muse); przy wyższej stawce Muse jest
    kandydatem z parą z tabeli reguły 8 — Wonder Full `max` dla plików
    niezmiennika (w limicie Wondera), Spark `max` dla średniej stawki —
    preferencja wśród dopuszczonych, nie stała kolejność. Sol jest
    kandydatem bez oczekiwania na limit, ale nie recenzuje Codexa; Muse nie
    recenzuje Muse (Wonder i Spark to jedna rodzina), Gemini nie recenzuje
    Gemini (konta A i B to jedna rodzina), a Fable nie recenzuje wcale. W mieszanej fali dzielisz zbiory
    zmian per autor i dla każdego zapewniasz inną rodzinę. Nie ograniczasz
    liczby potrzebnych recenzji; nie dublujesz ich równolegle.

    Model/native effort, uzasadnienie, pewność, dopuszczone alternatywy
    i status dostępności zapisujesz również dla recenzenta. Limit recenzenta
    prowadzi do ponownej kwalifikacji wg reguły 2; brak niezależnej
    bezpiecznej linii jest blokadą. Publiczny ranking ani historyczna
    przewaga Spark/Gemini nie tworzą wyłączności lub stałego fallbacku.

    Brief recenzenta wymaga sprawdzenia scenariusza P0/P1 przed zgłoszeniem
    i dosłownego cytatu linii, której znalezisko dotyczy. Architekt
    weryfikuje znaleziska względem repo i wymagań — każde P0/P1 obala albo
    potwierdza jednym poleceniem przed poprawką — sprawdza rzeczywisty diff,
    testy, format, build oraz wymagane dowody po fali (w pilotażu D obalanie
    i korekty prowadzi `koordynator-fali`, odbiór zostaje u architekta).
    Raport wykonawcy/recenzenta sam nie dowodzi ukończenia. Poprawki wracają
    do autora, o ile nadal się kwalifikuje; w przeciwnym razie oceniasz
    kandydatów ponownie. Odbiór poprawki pozostaje odpowiedzialnością
    architekta. Okresowa ocena routingu nie zastępuje recenzji kodu.
    Brief researchu żąda adresu źródła przy każdym twierdzeniu.

    Istotne briefy zapisujesz w `docs/model-routing-evaluation.md`
    w repo `Claude_Skills`; pola i szablon wpisu wg sekcji 3–4
    `docs/model-routing-evaluation.md`. Bez promptów, diffów, danych
    osobowych, poświadczeń i surowych tokenów.
    Tokeny pozostają w raporcie per ADO. Mechaniczne drobiazgi nie
    wymagają wpisu. Pierwszy przegląd po 10–15 istotnych briefach,
    kolejne po 10–15 lub istotnej zmianie modeli/pomiaru limitów;
    dodatkowy po istotnym błędzie lub kilku kosztownych poprawkach.
    Oceniasz per archetyp; mała próbka nie ustanawia rankingu.
    Datowane wyniki dawnych prób recenzji i researchu — archiwum; to
    materiał do oceny lokalnej, nie przypisanie recenzenta.

14. **Fale o rozłącznych celach i zachowane limity równoległości.**
    Architekt dzieli plan na `etap → fala → brief → linia`, dopisując
    model/native effort, powód, pewność, alternatywy i dostępność wykonawcy
    oraz recenzenta. Liczba briefów per linia opisuje obciążenie, nie
    poprawność planu. Nie rozdzielasz mechanicznie „FE do Sonneta,
    BE do Muse, i18n do Gemini”; kandydatów wybierasz wg bramek
    i dowodów danego briefu. Ekran high-stakes bez niezmiennika jest
    osobnym briefem od pliku niezmiennika wymagającego Opusa.

    Briefy jednej fali wysyłasz naraz, subagentów i wrappery w tle,
    każde osobnym wywołaniem wrappera, bez `Start-Job`. Cele/pliki
    nie mogą się nakładać. Zachowujesz najwyżej ~4 briefy z pętlą
    testów jednocześnie, do ~10 briefów na falę i rezerwę na 2–3 korekty.
    Muse bez limitu slotów nie omija rozłączności ani limitu pętli testów.

    Wykonawcy sprawdzają własne pliki, z cichym wyjściem i zwięzłym
    raportem: `npx --no-install eslint <pliki>`,
    `npx --no-install prettier --check <pliki>`,
    `ng test --include <spec>`. Zakaz gita zmieniającego stan,
    `npm install`, `npm run lint:fix`, `npm run format` i
    `npm run build`; przy > 1 wykonawcy BE także zakaz
    `dotnet build`/`dotnet test`. Brief każdej linii mówi to wprost,
    również nadpisując „Finishing Every Implementation” dla Claude'a.
    Architekt wykonuje pełną walidację po fali i odbiera niezależną
    recenzję przed zależną falą.

    Tory poboczne (Figma, dokumentacja, ADO) ruszają, gdy gotowa jest
    decyzja, od której zależą, i ich cele są rozłączne. Aktualizacja
    dokumentacji przy zmianie zachowania/API jest obowiązkowa.
    Wykonawcę dobierasz do briefu; Figma wymaga właściwego MCP,
    QA Sphere osobnej procedury. Samodzielne briefy nie polegają na
    kontekście głównej sesji. Równoległe operacje na jednej stronie
    przeglądarki/sekcji Figmy nie są rozłączne; weryfikujesz
    `location.href` przed każdym zrzutem.

    **Próby ograniczone.** Datowane warunki, modele/efforty i porównania
    kosztu prób dotyczą tylko opisanych prób, nie wszystkich briefów danej
    linii. Nie rozszerzają dostępu MCP, nie zmieniają architekta pilotażu
    i nie zastępują odbioru artefaktów. Kryterium ustalasz z właścicielem
    przed próbą; zmiana staje się domyślna dopiero po jego spełnieniu.

    - **Zamknięte** (dane: rejestr i archiwum): A/B linii Figmy
      (2026-10-12) — zostaje `wykonawca` Sonnet `high`; tester
      (2026-10-13) — `tester` na Haiku 5.5 `xhigh`. Przy testerze
      obserwujesz dalej: brief Buga (warunek „fałszywy czerwony”
      niesprawdzony), fałszywą zieleń i przebiegi > 300 tys. kontekstu.
    - **C2 — Sonnet `xhigh` na plikach niezmiennika (od 2026-11-01).**
      `wykonawca-sonnet-xhigh` wobec `wykonawca-opus`, po 3 briefy
      naprzemiennie w kolejnych funkcjach wysokiej stawki; ta sama para
      recenzenta (Wonder Full `max` w limicie albo Sol `high`), bramka Sol
      `max` bez zmian. Kryterium (właściciel, 2026-11-01): Sonnet przejmuje
      linię, jeśli potwierdzone P0/P1 (recenzja fali i bramka) ≤ wynik
      Opusa **i** rundy korekt ≤ wynik Opusa **i** koszt na brief ≤ 0,75×
      Opusa; inaczej zostaje Opus. Do rozstrzygnięcia pliki niezmiennika
      poza ramieniem próby pisze `wykonawca-opus`.
    - **D — koordynator fali (od 2026-11-01).** `koordynator-fali`
      wykonuje pakiety fal bez plików niezmiennika (reguła 4), 3 fale
      w kolejnych PBI. Kryterium (właściciel, 2026-11-01): rundy korekt
      i potwierdzone defekty nie wyższe niż linia bazowa fal tego
      archetypu z rejestru **i** koszt Claude'a na falę niższy o ≥ 30 %;
      inaczej pilotaż zamknięty, agent do `~/.claude/agents-archiwum/`.
    - **E3 — agenci bez globalnego `CLAUDE.md` (od 2026-11-01).**
      Definicje agentów poza `koordynator-fali` (pilotaż D, potrzebuje
      reguł routingu) mają `omitClaudeMd: true`; agenci piszący lub
      audytujący kod czytają jako pierwszy krok `AGENTS.md` repozytorium.
      A/B na 3–4 briefach: rundy i defekty nie gorsze niż linia bazowa —
      inaczej wycofanie.

15. **Długość kontekstu to główny koszt w puli Claude'a**: 54–81 % kosztu
    każdej linii to ponowne czytanie kontekstu przy każdym wywołaniu
    narzędzia, a wyjście, na które działa effort, to tylko 9–18 % (pomiar
    2026-09-28; liczby w archiwum). Stąd:
    - jeden brief = jedna warstwa (slice BE albo ekran FE albo testy), cel
      ≤ ~150 wywołań i ≤ ~300 tys. kontekstu; większą pracę dzielę na
      briefy w fali — koszt rośnie mniej więcej z kwadratem długości
      przebiegu, więc dwa krótsze kosztują razem mniej niż jeden długi;
    - brief każe uruchamiać sprawdzenia z cichym wyjściem (same błędy), bez
      zrzucania całych plików i pełnych logów do kontekstu;
    - **Weryfikacja w przeglądarce — najpierw `browser-check`** (od
      2026-10-04, decyzja użytkownika; projekty z UI webowym): scenariusz
      sesji uruchamia architekt (`D:\projects\DTCode\Claude_Skills\browser-check`),
      worker przeglądarkowy wchodzi tylko, gdy raport nie rozstrzyga, albo
      dla interakcji spoza scenariusza. Wiążące zasady (scenariusz nie jest
      testem E2E w repo, `testData` tylko syntetyczne, werdykt,
      `passedWithoutActions`, Playwright CLI w linii Muse i MCP
      `--isolated` w Gemini/Codex, brak zrzutów u subagentów Claude'a,
      osobne sesje, `location.href` przed zrzutem) są w sekcji wspólnej
      projektu („Browser checks”) i w `browser-check/CLI-WORKER.md`.
    - **strażnik kontekstu subagentów** (hook PostToolUse
      `~/.claude/bin/kontekst-hook.mjs`, dziennik
      `~/.claude/limity/kontekst.jsonl`; progi min(300 tys., 60 % okna)
      i min(450 tys., 80 % okna)): przy progu miękkim (raz) subagent
      kończy normalnie, jeśli zostało ~20 wywołań, inaczej domyka bieżącą
      jednostkę pracy i oddaje raport przekazania; przy twardym
      (powtarzanym co +50 tys.) nie zaczyna nowej jednostki. Nikogo nie
      przerywa w pół kroku (decyzja użytkownika: „bez utraty jakości”).
      Subagentów pilnuje strażnik, nie kompakcja — domyślna kompakcja
      subagenta jest stratnym streszczeniem, nie przekazaniem. Raport przekazania
      waliduję jak każdy wynik (diff zrobionego), a resztę zlecam
      **świeżemu agentowi tej samej linii**: pierwotny brief + raport
      przekazania (decyzje i pułapki dosłownie) + „nie powtarzaj
      zrobionego, zacznij od sprawdzenia stanu poleceniem X”. Gdy
      kontynuacje wymagają więcej poprawek niż briefy bez nich, podnoszę
      progi. Workerów zewnętrznych strażnik nie widzi — pilnuje ich podział
      briefu z pierwszego punktu (pomiar: `python
      ~/.claude/bin/kontekst-workerow.py` przy ocenie etapów);
    - raport wykonawcy jest zwięzły (co zmienione, dowody, odchylenia), bez
      wklejonego diffu — diff czytam sam, celowo i tylko potrzebne pliki.

Mechanika wywołań — komendy, host Muse, szablon briefu, pułapki:
skill **`external-workers`**.

**Wspólna sekcja w projektach (od 2026-09-28, decyzja użytkownika: wszystkie
projekty DTCode mają ten sam routing i zasady).** Każdy projekt ma w plikach
reguł identyczną sekcję „## Working Mode — Orchestrator + Subagents (both
stacks)” — angielskie streszczenie tego pliku. Źródło:
`D:\projects\DTCode\ZebraniFE\AGENTS.md` (od 2026-11-05; `.claude/CLAUDE.md`
w Zebrani to odchudzony plik architekta bez tej sekcji); po każdej zmianie routingu
tutaj poprawiam ją tam i uruchamiam `python ~/.claude/bin/sync-routing.py`
(`--check` tylko sprawdza), potem commit i push we wszystkich repo. Progów
hooka sekcja nie powtarza — odsyła do reguły 2. Skrypt ostrzega, gdy
`AGENTS.md` przekroczy 64 000 B (limit `muse`; ZebraniFE jest najbliżej).
**Skrypt nie obejmuje skilla `implement-ado-feature-zebrani`** — jego
źródło (`D:\projects\DTCode\Claude_Skills\Implement ADO Feature – Zebrani\SKILL.md`,
Fazy 1, 2 i 4b) niesie routing i po każdej zmianie tutaj poprawiam je ręcznie,
potem commit i push w `Claude_Skills`. Loadery w repo projektu (wzorzec
`implement-ado-feature-loader Zebrani.md`, kopie w ZebraniFE i ZebraniBE) są
celowo neutralne silnikowo i przy zmianie routingu ich nie ruszam
(od 2026-09-28 — wcześniejsze streszczenie w loaderze zostało w tyle o dwie
wersje routingu).

## external-workers — historia przeniesiona 2026-12-20

Źródło: dotychczasowy `D:\projects\DTCode\Claude_Skills\harness\skills\external-workers\SKILL.md`
(65 248 B, jeden plik, stan z 2026-12-19). Skill został rozbity na rdzeń `SKILL.md` i pliki
`muse.md`, `codex.md`, `gemini.md`, `mcp.md`, `koszt.md` oraz `szablony\`; obecny stan
mechaniki leży tam. Poniżej dosłownie akapity i sekcje, które są historią (dawne odczyty
AA, sondy, opisy minionych wersji CLI, narracje regresji i napraw), z podtytułem źródła.
Wcięcia i numery wersji bez zmian.

### SKILL.md, sekcja „Muse” — akapit „Modele linii (katalog muse 1.4.8, plan Power Usage, 2026-10-14)”

**Modele linii (katalog `muse` 1.4.8, plan Power Usage, 2026-10-14):**
`muse-wonder-full-1.0-contributor`, `muse-wonder-1.0-contributor` (oba
wydane 2026-10-12) i `muse-spark-1.3-contributor`, każdy z effortami
`minimal`–`max` (`ultra`/`none` jak niżej). Dostęp obu Wonderów potwierdzony
sondą przez wrapper (`model_completed.model` w `session.jsonl` sesji, tryb
`-Access read`, effort `minimal`, ~15–30 s). Wonder i Spark to **jedna
rodzina** (Meta) — dla rodziny recenzji to ta sama linia. **Sufiks
`-contributor` nie obniża ceny Wondera** (cennik z 2026-10-25): tryb contributor
ma tylko Spark (0,002 / 0,10 / 0,20 $ za 1M tokenów cache / wejście /
wyjście, standard 0,15 / 1,25 / 4,25 $), Wonder 1.0 kosztuje zawsze
standard 0,20 / 4,00 / 20,00 $, mimo że katalog i `model_completed.model`
podają `-contributor`. Spark wywołuj zawsze z `-contributor`. W tekstach
nazwa „Spark” zostaje tam, gdzie chodzi o model `muse-spark-1.3` albo
o nazwę silnika we wrapperze/panelu/raporcie tokenów (`spark`).

### SKILL.md, sekcja „Muse” — historia wartości domyślnych (fallback modelu i effortu)

Technicznym fallbackiem wrappera przy pominięciu flag jest `-Model muse-spark-1.3-contributor` (od 2026-10-20; 2026-10-14…19 `muse-wonder-full-1.0-contributor`), `-Effort max` (do 2026-10-12 `xhigh`) — nadpisywalne
parametrami i bez znaczenia routingowego. Routowany brief zawsze podaje wybór per brief jawnie (`-Model … -Effort …`). Wrapper sam załatwia cztery rzeczy, których pominięcie psuje
przebieg po cichu (opisane tu, żeby było wiadomo, co się psuje przy obejściu
wrappera):

(oraz, z akapitu o skali effortu Muse:)

Skala effortu: `minimal|low|medium|high|xhigh|max`, domyślnie `high`
w samym CLI (wrapper nadpisuje domyślną wartością `max` — od 2026-10-12 domyślny effort Sparka wg reguły 8 globalnego `CLAUDE.md`; brief i tak podaje effort jawnie).

### SKILL.md, sekcja „Narzędzia webowe Sparka (probe 2026-09-23)”

### Narzędzia webowe Sparka (probe 2026-09-23)

Wybór wykonawcy researchu jest per brief wg reguł routingu z globalnego `CLAUDE.md` — nie ma stałej trasy researchu (negatywna obserwacja z próby Gemini zakończonej
2026-09-24 — źródła bez adresów — jest miękkim sygnałem jakości, nie hard gate'em; Gemini nadal kwalifikuje się per brief). Miękkim sygnałem jest też to, że na ciężkiej stronie Spark
się urwał tam, gdzie inni doczytali treść (wersja `.md`). Spark ma
jednak sieć i przydaje się, gdy brief implementacyjny wymaga sprawdzenia
dokumentacji w trakcie. `muse exec` ma wbudowane `muse.web_search` i `muse.web_fetch`, włączone
domyślnie (`--disable-web-tools` je wyłącza). Probe z 2026-09-23: wyszukiwanie
działa, a Spark sam odróżnia źródła trzeciorzędne od producenta — nie uznał
daty premiery za fakt bez źródła producenta. Ale **fetch ucina duże strony**:
cennik Codexa (669 kB) urwał się na nawigacji, zanim doszedł do tabeli. W briefie
researchu żądaj adresu przy każdym twierdzeniu i jawnej informacji o ucięciu
strony; źródło ciężkie albo za JS-em dobieraj per brief do wymaganego źródła i sygnału live, bez stałej trasy. Własna wiedza
Sparka kończy się (wg niego samego) na 2026-01 — wszystko nowsze musi przyjść
z sieci.

### SKILL.md, sekcja „Codex” — „Obsługiwane modele”: historyczny kontekst pomiarów (2026-09-30)

  Historyczny kontekst pomiarów (2026-09-30, nie trasa): 6.1 Sol miał tę
  samą cenę i zwięzłość co 6 Sol, a II wyżej o 4–8 pkt na każdym efforcie (historyczny odczyt AA,
  2026-09-30; liczby nie routują wyboru).

### SKILL.md, sekcja „Codex” — „GPT-6 wymaga Codex CLI ≥ 0.155” (pełny wpis z historią wersji CLI: 0.153.4, 0.156.1, 0.159.2, 0.172.0)

- **GPT-6 wymaga Codex CLI ≥ 0.155.** Zmierzone 2026-09-23: na `codex-cli
  0.153.4` (npm) API odrzuca `gpt-6-luna` komunikatem „The 'gpt-6-luna' model
  is not supported when using Codex with a ChatGPT account" (CLI ostrzega
  wcześniej „Model metadata for `gpt-6-luna` not found") — komunikat myli,
  bo przyczyną jest wersja klienta, nie abonament. Ten sam brief na
  `0.155.0-alpha.16` (binarka rozszerzenia VS Code): exit 0. Aktualizacja:
  `npm install -g @openai/codex@latest` — **nigdy w trakcie cudzego
  przebiegu**: Windows nie podmieni działającego `codex.exe`; najpierw
  `Get-Process codex` i rekordy `running` w `worker-status` (jednorazowe
  sprawdzenie przed aktualizacją, nie odpytywanie przebiegu). Stan
  2026-09-23: npm-owe CLI na `0.156.1`, flagi wrappera (`exec -s -C -m -c
  --skip-git-repo-check`, `review --uncommitted/--base/--commit`) bez zmian,
  próby przez wrapper `gpt-6-sol` `medium` i `gpt-6-luna` `xhigh`: exit 0.
  Stan 2026-09-30: CLI `0.159.2`, próba `gpt-6.1-sol` `low` przez wrapper:
  exit 0 w 11 s (model przyszedł w katalogu klienta 0.159.2; na 0.156.1
  nie sprawdzony). Stan 2026-11-25: CLI `0.172.0` — `gpt-6.2-sol` jest
  w katalogu tego klienta, a 0.159.2 go nie widział (`app-server`
  `model/list`); flagi wrappera bez zmian, sondy `gpt-6.2-sol` `low`
  w `exec` (18 s) i `-Mode review` (22 s): exit 0.

### SKILL.md, sekcja „Codex” — „Skala effortu zależy od modelu” (pełny wpis z probe z 2026-09-16)

- **Skala effortu zależy od modelu** (tablica we wrapperze, z
  `supported_reasoning_levels` nowszego klienta, 2026-09-23 i 09-30):
  `gpt-6.3-astra`, `gpt-6.2-sol`, `gpt-6.2-astra`, `gpt-6.1-sol`, `gpt-6.1-terra`, `gpt-6-sol`,
  `gpt-6-astra`, `gpt-5.6-sol`, `gpt-5.6-terra`: `low|medium|high|xhigh|max|ultra`;
  `gpt-6-luna`, `gpt-5.6-luna`: `low|medium|high|xhigh|max` (bez `ultra`);
  `minimal` nie ma żaden. Effort spoza listy API odrzuca dopiero **po**
  starcie (2026-09-21: `minimal` na `gpt-5.6-luna` → HTTP 400 „Unsupported
  value… Supported values are: 'none', 'low', 'medium', 'high', 'xhigh', and
  'max'”, rekord `failed`), a CLI nie waliduje lokalnie. **Wrapper sprawdza
  parę model/effort przed startem** i przerywa z listą dozwolonych wartości —
  identycznie w `-Mode exec` i `-Mode review`, na effortcie efektywnym (po
  nadpisaniu z `-Passthru`). Model spoza tablicy przechodzi z ostrzeżeniem:
  tablica łapie literówkę w effortcie, nie blokuje nowych modeli — przy
  zmianie linii modeli uzupełnij ją. Probe z 2026-09-16 pokazał `ultra`
  „przyjęte" na Lunie 5.6 (nagłówek CLI, exit 0), ale lista API go nie
  wymienia — wrapper trzyma się listy API. Effort jest **stosowany**, nie
  tylko przyjmowany (2026-09-16: zadanie rozumowe bez narzędzi Luna 5.6 `low`
  policzyła źle (11), `xhigh` dobrze (12), przy 18,8 k vs 23,9 k tokenów); na
  GPT-6 stosowania effortu nie mierzono.

### SKILL.md, sekcja „Przegląd kodu (`-Mode review`)” — uzasadnienie zmiany i pomiar na żywo

`codex exec review` (przegląd kodu repozytorium przed pushem) idzie **przez
ten sam wrapper**, parametrem `-Mode review`, a nie jako gołe wywołanie CLI
obok niego. Powód zmiany: gołe `codex exec review` nie zostawia żadnego
rekordu stanu — dokładnie ta sama usterka co przy gołym `muse`/`codex exec`
opisana wyżej — więc panel VS Code "Worker Board" nie widzi w ogóle, że
przegląd trwa. Przegląd przed pushem potrafi iść kilkanaście minut, i to
właśnie wtedy najbardziej chce się sprawdzić, czy proces jeszcze żyje, czy już
padł. Zmierzone na żywo: dwa procesy `codex exec review` odpalone bez
wrappera chodziły ponad dwie minuty, a katalog stanu nie miał ani jednego
rekordu `running` — wszystkie leżące tam rekordy były `done`/`failed` ze
starszych, niepowiązanych przebiegów.

### SKILL.md, sekcja „Przegląd kodu (`-Mode review`)” — „Kodowanie stdin (naprawione 2026-09-16)”

**Kodowanie stdin (naprawione 2026-09-16):** wrapper ustawiał UTF-8 tylko dla
stdout/stderr; `StandardInputEncoding` dziedziczył kodowanie konsoli, więc
uruchomiony w tle (`Start-Job`, konsola Windows-1250) wysyłał brief z polskimi
znakami jako nieprawidłowe bajty — Codex odpowiadał `Failed to read prompt
from stdin: input is not valid UTF-8`. Teraz stdin jest jawnie UTF-8 bez BOM;
działa w pierwszym planie i w tle. **Uwaga (2026-09-16, drugi raz tego dnia):**
pierwsza wersja tej poprawki ustawiała `StandardInputEncoding` bezwarunkowo,
a .NET rzuca `StandardInputEncoding is only supported when standard input is
redirected` — Spark (brief przez `--prompt-file`, bez stdin) padał na starcie
z exit 1, zanim cokolwiek się uruchomiło. Kodowanie stdin ustawia się dziś
wyłącznie w gałęzi z `RedirectStandardInput = $true`.

### SKILL.md, sekcja „Gemini” / „Wykonawca” — regresja strażnika `dtcode-guard` ~2026-10-20 → 2026-11-02

  **Regresja ~2026-10-20 → 2026-11-02:** agy 1.4.x przemianował narzędzia,
  matcher znał tylko stare nazwy, więc zapis plików omijał kontrolę ścieżki
  (powłoka była pilnowana cały czas). Audyt dzienników przebiegów: poza
  DTCode/`%TEMP%` trafiał wyłącznie własny katalog agy
  `~/.gemini/antigravity-cli/brain/<rozmowa>/scratch`; ten katalog strażnik
  odrzuca — tak jak przed regresją — a agy przechodzi na inne miejsce.

### SKILL.md, sekcja „Gemini” / „Wykonawca” — dawne zdanie o leniwym wczytywaniu `AGENTS.md` (zastąpione sondą z 2026-12-20)

- Reguły projektu: agy wczytuje `AGENTS.md`/`GEMINI.md` leniwie, idąc
  w górę od otwieranego pliku — brief nadal każe przeczytać `AGENTS.md`
  (ścieżka bezwzględna) na starcie.

### SKILL.md, sekcja „Gemini” / „Pułapki zmierzone 2026-09-23” — dawne zdanie „`AGENTS.md` nie ładuje się sam” (sonda 2026-09-23, starsza wersja agy; zastąpione sondą z 2026-12-20 na agy 1.5.16)

- **`AGENTS.md` nie ładuje się sam** w trybie bez interfejsu, także
  w zaufanym katalogu (test: „NIE ZNAM ZASAD”). Brief każe go przeczytać
  (ścieżka bezwzględna) albo wkleja potrzebne sekcje.

### SKILL.md, sekcja „Gemini” / „Pułapki” — akapit „Pula AI Pro” w brzmieniu sprzed 2026-12-20 (z „Carbon tylko jako recenzent dodatkowy” i błędnym domyślnym modelem wrappera)

- **Pula AI Pro**: dwie grupy, „Gemini Models” (Flash i Pro) oraz „Claude
  and GPT models”, każda z oknem 5 h i tygodniem. Zużycie jest
  proporcjonalne do kosztu tokenów. W routingu są Gemini 4 Neon
  (`low`–`xhigh`) i Helium `low`–`high` (`medium` i `high` tylko do odczytu na B; od 2026-12-19 zamiast Hydrogena, który został w katalogu poza routingiem), którego token kosztuje połowę Neona (Carbon
  tylko jako recenzent dodatkowy). Domyślny model wrappera to
  `gemini-helium-low`, bo jest na obu kontach; wszystkie modele Gemini biorą z tej samej puli
  konta (właściciel, 2026-11-01 i 2026-11-24), a konta A i B mają pule
  osobne. Odczytu zapasu bez interfejsu dziś nie
  ma: `agy -p="/quota"` w trybie headless nie działa (sprawdzone
  2026-11-01). Sygnał dają tylko komunikaty wrappera.

### SKILL.md, sekcja „Konto B — WSL” — zdanie o zniknięciu modeli z katalogu (2026-12-19)

Innych identyfikatorów w `agy models` od 2026-12-19 nie ma: Gemini 3.x Flash,
Gemini 3.1 Pro, Claude 4.6 i GPT-OSS 120B zniknęły z katalogu konta A.

### SKILL.md, sekcja „Effort — co kosztuje na którym silniku” — odczyty AA, koszty zadań, widełki Plusa (2026-09-30), probe z 2026-09-16

Historyczny kontekst pomiarów, nie trasa (Artificial Analysis, API z 2026-09-23): Spark `xhigh` CI 76,5,
Spark `max` 75,8 — `max` nie daje nic ponad `xhigh` w kodowaniu, a kosztuje
więcej tokenów (nieaktualne: TB 2.1 był nasycony; TB4 z 2026-10-12 daje `max` 0,333
wobec `xhigh` 0,167 i od tego dnia `max` jest domyślnym effortem Sparka). **Coding Indexu GPT-6 Sol i Luny AA jeszcze nie policzył**
(modele z 2026-09-22), więc Codex porównuję Intelligence Indexem (II): Sol
`high` 42,8 vs `medium` 39,8 vs `low` 33,9; Luna `xhigh` 33,9 vs `high` 32,1
vs `low` 20,9 — Luna `xhigh` daje II o 13 pkt wyższy niż `low`, ale **nie
za tę samą cenę**: zużywa 69 M tokenów wyjścia na indeks zamiast 8 M, więc
zadanie kosztuje 0,04 $ zamiast 0,0045 $ (~9×). Cena tokenu nie mówi, ile
kosztuje zadanie — porównuj koszt zadania ze strony modelu na AA (2026-09-30:
Sonnet 5.5 `max` ma II Opusa 5.5 `xhigh`, ale 410 M tokenów i 7,62 $ wobec
100 M i 3,46 $). Historyczne koszty zadań indeksu AA (2026-09-30, sam koszt, nie trasa): Sol
6.1 `high` (0,32 $ na zadanie indeksu AA), `medium` (0,21 $), `low` (0,13 $), Luna `xhigh`
(0,04 $). Bez przypisań model-effort→rodzaj zadania — rolę wybiera per brief architekt wg reguł routingu z globalnego `CLAUDE.md`.
Historyczny II na 1 $ kosztu zadania (ceny API, 2026-09-30, nie trasa i bez stałej kolejności silników):
Sol 6.1 `high` 157, Spark `xhigh` 33 po cenie standardowej (tier contributor
12–21× taniej). Z liczb nie wyciągam procentu limitu subskrypcji ani stałej kolejności silników;
Nie ma stałej kolejności silników ani stałego przelewu na Codexa: Codex jest pełnoprawnym kandydatem per brief, którego
wybiera architekt per brief wg reguł routingu z globalnego `CLAUDE.md`; po blokadzie hooka, komunikacie o limicie lub rzeczywistym niepowodzeniu architekt odczytuje stan artefaktów i ponownie kwalifikuje kandydatów per brief; bez stałego fallbacku, a przy braku bezpiecznej linii stop i blokada. Historyczne widełki Plusa / 5 h wg oficjalnej strony cen
(`learn.chatgpt.com/docs/pricing`, odczyt 2026-09-30): GPT-6 Luna 350–3000 ·
GPT-6.1 Sol 15–160 (GPT-6 Sol 15–150) · GPT-6 Astra 5–45 (GPT-5.6: Luna 250–2000 · Terra 25–200 ·
Sol 10–100) — „depends on the model used, size and complexity of your tasks" (historyczne widełki, nie trasa; bez procentu limitu).

**Probe z 2026-09-16 (7 wiadomości Codexa, linia GPT-5.6):** Plus przyjmował
`xhigh`, `max` i `ultra` na Lunie i Terrze; effort był stosowany (Luna `low`
→ 11, `xhigh` → 12 na zadaniu rozumowym z prawdą 12; na zadaniu w repo
`xhigh` zrobił to samo w 3 wywołaniach narzędzi zamiast 6). Wg AA Luna 6
`max` ma II **37,3** (≈ Sonnet 5 `max` 38,2), ale start odpowiedzi ~100 s
wobec 9 s na `xhigh` — żaden effort nie jest stałym defaultem lekkiego wykonawcy ani masówki;
`max` na Lunie bywa opcją per brief, gdy poprawność jest ważniejsza niż czas
(decyzja per brief wg kanonicznego skilla, nie zmiana tabeli).

### SKILL.md, sekcja „Gemini” — dawny fallback modelu wrappera (błędny od 2026-12-19: Gemini 3.x Flash zniknął z katalogu; wrapper ma `gemini-helium-low`)

Technicznym fallbackiem wrappera przy pominięciu flag jest `-Model gemini-3.8-flash-high` (bez znaczenia routingowego; routowany brief zawsze podaje wybór per brief jawnie); effort jest częścią identyfikatora
modelu (`-low|-medium|-high|-xhigh`; `xhigh` od 2026-11-24 dla Gemini 4

### SKILL.md, sekcja „Muse” — „Dwa hosty (od 2026-11-01)”: dawne zdanie o domyślnym hoście (stan kodu 2026-12-20: domyślnie `wsl`, patrz `muse.md`)

**Dwa hosty (od 2026-11-01), parametr `-MuseHost windows|wsl`.** `muse`
1.4.14 jest zainstalowany natywnie (`%LOCALAPPDATA%\Programs\muse`,
zalogowany, piaskownica `windows_elevated`) i w WSL (dystrybucja
**Ubuntu**). Domyślną wartością parametru zostaje `windows` po sondzie
na prawdziwym przebiegu (G4 planu routingu 2026-11-01); do tego czasu
wrapper ma domyślnie `wsl`, a natywny host podajesz jawnie.

---

## 2026-12-20 — Carbon poza routingiem, recenzent dodatkowy Helium xhigh

**Odczyt AA (API, 20.12), indeks / koszt zadania indeksu.** Gemini 4 Carbon `high` 55 / 8,80 $. Gemini 4 Neon `high` 57 / 4,39 $, `xhigh` 59 / 7,52 $. Gemini Helium `xhigh` 55 / 3,80 $, `high` 50 / 2,28 $. Helium `xhigh` ma indeks Carbona `high` przy mniej niż połowie kosztu zadania.

**Rejestr (Carbon jako recenzent dodatkowy od 2026-11-24).** Ok. 12 planowanych przebiegów Carbona od listopada. Co najmniej 5 × 429 bez raportu. Co najmniej 4 razy właściciel go pominął, żeby nie czekać. Raz zastąpił go Opus. W przebiegach udanych: 4 potwierdzone P2 i 2 P3, żadnego potwierdzonego P0/P1.

**Decyzja właściciela (20.12).** Carbon wychodzi z routingu. Recenzentem dodatkowym feature'a high-stakes jest Gemini Helium `xhigh` na koncie B (`-Access read`), a przy blokadzie B Gemini 4 Neon `high` na koncie A. Czyta raz cały diff po recenzjach fal i poprawkach, przed bramką Sol, FE i BE osobno. Pliki napisane przez Gemini są wyłączone z czytania, a lista wyłączeń trafia do raportu i rejestru. Po 3 funkcjach architekt porównuje jego potwierdzone i obalone P0/P1 z bramką Sol i decyduje o utrzymaniu. Pewność niska: to porównanie z AA, bez lokalnych wyników Helium `xhigh` w recenzji.

**Zmienione:** globalny `CLAUDE.md` (twarde bramki, macierz, reguły 3 i 13).

**Zmienione reguły (CLAUDE.md do 2026-12-20, dosłownie, fragmenty; numery linii pliku sprzed diety).** Stary wiersz Gemini macierzy (linia 86) i akapit pod drabiną Gemini (linia 192) są w sekcji diety niżej.

>   - Gemini nigdy nie pisze plików niezmiennika; recenzuje je tylko Gemini 4 Neon `xhigh` w próbie G4 (reguła 14) i Gemini 4 Carbon `high` jako recenzent dodatkowy (reguła 13). Codex nie zastępuje tu Opusa.

> - **Recenzent.** Ma zdolności odpowiednie do stawki i jest z innej rodziny niż autor (jedyny wyjątek: recenzja zastępcza Claude → Claude, reguła 13). Rodziny: Claude (Sonnet, Opus, Haiku, Fable — także uruchomione przez `agy`), Codex (Sol, Terra, Luna, Astra), Muse (Wonder Full, Wonder, Spark) i Gemini (Neon, Carbon, Helium, Hydrogen, Flash). Fable nie recenzuje. Bramkę Sol i briefy Codexa w funkcji high-stakes opisują reguły 6–7.

> | Recenzent dodatkowy — Gemini 4 Carbon `high` | odczyt całego diffu feature'a high-stakes raz, przed bramką Sol, FE i BE osobno | reguła 13; nie zastępuje recenzji fal ani bramki; nie recenzuje pracy Gemini |

>    - Neon `xhigh` i Carbon `high` — tylko G4, audyt a11y i recenzent dodatkowy.

>     **Recenzent dodatkowy najwyższej klasy (właściciel, 2026-11-24).** Cały diff każdego feature'a high-stakes (pliki niezmiennika Opusa, kod Codexa, wyjątek CZERWONEGO Wondera) czyta dodatkowo Gemini 4 Carbon `high` (`-Access read`), raz, po recenzjach fal i poprawkach, przed bramką Sol; FE i BE osobno. Potwierdzone znaleziska poprawiasz przed bramką. Carbon nie zastępuje wymaganej recenzji ani bramki, nie liczy się do ich niezależności i nie recenzuje pracy Gemini. Daje drugą opinię modelu innego niż Neon z próby G4 (pomiar AA z 2026-11-24: archiwum). Po 3 funkcjach porównujesz jego potwierdzone i obalone P0/P1 z bramką Sol i decydujesz o utrzymaniu.

---

## Dieta CLAUDE.md 2026-12-20 — przeniesione fragmenty

Globalny `CLAUDE.md`: 52871 → 46411 B. Dieta przeniosła tutaj instrukcję API AA, liczby pomiarów i kalibracji, daty zmian katalogów modeli, uzasadnienia historyczne, opis prób zamkniętych i powtórzenia reguł (w pliku zostały odsyłacze do reguły). Normy zostały w pliku; część z nich ma krótszą formę bez zmiany sensu. Poniżej każdy akapit, z którego coś usunięto, cytowany w całości i dosłownie (numery linii pliku sprzed diety). Pełny plik sprzed diety: `D:\projects\DTCode\_robocze\instrukcje-analiza-3modele\fala1\CLAUDE-przed.md`.

### Wstęp — „Poza tym plikiem” i cztery silniki (linie 9–10, 13)

> **Poza tym plikiem (diety 2026-11-01 i 2026-11-05).** Normatywny jest wyłącznie ten plik.
> - **Archiwum** `D:\projects\DTCode\Claude_Skills\docs\routing-historia.md`: odczyty AA, kalibracje pul, tabele kosztu, przebiegi prób, uzasadnienia dawnych decyzji i dosłowne kopie tego pliku sprzed diet. Czytasz je przy przeglądzie routingu i przed zmianą reguły, nie przy zwykłym briefie. Nowe pomiary dopisujesz tam.
>
> […]
>
> Mam **cztery niezależne silniki na czterech abonamentach** (Gemini na dwóch kontach Google: A na Windows i B w WSL tylko do odczytu; konto C utracone 2026-12-02). Przy każdym zadaniu wykonawczym rozważam, **który z nich ma je wykonać**, zanim zrobię je sam albo odruchowo sięgnę po subagenta Claude'a.

### Wstęp — instrukcja API Artificial Analysis (linie 15–20)

> Dane do routingu: API Artificial Analysis — `GET https://artificialanalysis.ai/api/v2/language/models/free?page=N`, nagłówek `x-api-key` z `~/.claude/sekrety/artificialanalysis.env` (zmienna `AA_API_KEY`; od 2026-11-24).
> - Lista ma strony po 200 rekordów (`pagination.has_more`). Klucz jest darmowy: endpoint Pro `…/language/models` zwraca 403. Stary `/api/v2/data/*` zwraca 410 od 2026-11-05.
> - Każdy effort to osobny rekord; w AA kropka w nazwie modelu staje się łącznikiem (`gpt-6-2-sol-high`).
> - Rekord bez przyrostka to najwyższy effort: `max` u Claude'a, GPT i Muse, `xhigh` u Gemini 4 Neon, Gemini Helium i Hydrogen.
> - Terminal-Bench 4.0 i SciCode: od 2026-12-19 statyczny HTML `artificialanalysis.ai/evaluations/terminalbench-4-0` nie ma już pól `terminalBench40` i `scicode`; bez nowego źródła ich nie używasz.
> - Koszt zadania indeksu jest w API: `artificial_analysis_intelligence_index_cost.cost_per_task.total_cost`. Coding Index ma zawsze `null`, bo AA go już nie publikuje.

### Budżety — wiersze tabeli (linie 26–29)

> | Claude | Ultra (200 $/mies., dawne Max 20×; właściciel 2026-12-10) | **Jeden wspólny limit tygodnia** na wszystkie modele i apki (reset w niedzielę 04:00), dwa razy większy niż na Max 5×; Fable ma w nim osobny limit 50 %. Bez okna 5 h; dopóki Anthropic automatycznie nie zweryfikuje konta, działa limit tymczasowy i hook nadal pokazuje okno. Największa pula. Odczyt: `[limity Claude]`. | Model i effort, przede wszystkim długość kontekstu (reguła 15). |
> | Muse | ~100 $/mies. (właściciel 2026-11-04; tier Power Usage) | Okno 5 h i tydzień (reset w poniedziałek 00:00 UTC). Odczyt: `[pule]`; `allowance: null` → `nieznany`. 429 z resetem w poniedziałek 00:00Z = tydzień, z resetem za minuty–godziny = okno 5 h. | Model (Wonder ≈ 70 Sparków), potem kontekst; effort słabo. |
> | Codex | ChatGPT Plus | Okno 5 h i tydzień; waga wiadomości rośnie z modelem, kontekstem, effortem i narzędziami. Odczyt: `[pule]` z `codex app-server` (`account/rateLimits/read`) — procent obu okien, reset, darmowe resety (rezerwa bramki, reguły 6–7). | Model i effort. |
> | Gemini (`agy`) | Google AI Pro, dwa konta z osobnymi pulami: A na Windows (zapis i odczyt, MCP), B w WSL (tylko odczyt, bez MCP, wyłącznie Gemini Helium i Gemini 4 Hydrogen; wróciło 2026-12-02, właściciel). Konto C utracone 2026-12-02. | Okno 5 h i tydzień, osobno dla grup „Gemini” i „Claude and GPT”, per konto. Na A Gemini 4 Neon, Carbon i Helium, Claude 5.5 tylko w próbie CA (Gemini 3.8 Flash i GPT-OSS zniknęły z katalogu, 2026-12-19); wszystkie modele Gemini konta biorą z jednej puli (właściciel, 2026-11-01 i 2026-11-24). Wrapper sam wybiera B dla odczytu Helium, a A dla zapisu i modeli, których B nie ma (Neon, Carbon, Claude). Zapasu nie da się odczytać; wrapper zapisuje 429 per konto, a `[pule]` pokazuje `Gemini: A …, B …`. 429 blokuje tylko swoje konto do resetu; 503 wrapper ponawia. Pojemność: tydzień skończył się po ~50 przebiegach, głównie Neon `high` z zapisem (okno 26–29.11, jeden pomiar, pewność niska). | Model (token Helium kosztuje połowę Neona), potem effort (AA: zadanie Neona `low` ≈ ¼ `high`). |

### Budżety — akapit pod tabelą (linia 31)

> Limity **nie przelewają się** między silnikami. Wewnątrz Claude'a jest jedna pula: wszystkie modele, przeglądarka, apka i Claude Code. Słabszy model nie odblokowuje wyczerpanego limitu, tylko wolniej spala. Sesja architekta to ~70 % kosztu Claude'a — jej kontekst oszczędzasz najpierw.

### Twarde bramki — Narzędzia i kontekst (linia 51; powtórzenie reguły 10)

> - **Narzędzia i kontekst.** Repo FE/BE, uprawnienia i niezbędny kontekst są faktycznie dostępne. Wykonawca może bezpiecznie zapisać i zweryfikować własne pliki, recenzent ma tylko odczyt. Zewnętrzny worker dostaje samodzielny brief, bez dziedziczenia kontekstu sesji.

### Preferencje (linia 59; powtórzenie reguł 3 i 7)

> Wykonawcę i recenzenta wybierasz per brief według lokalnych wyników archetypu, spodziewanych korekt, czasu do akceptacji i wiarygodnego sygnału dostępności. Złożoność, nowość i zależności wpływają na effort. Codex jest pełnoprawnym kandydatem od planowania. Dotychczasowe wyniki Spark/Gemini w recenzji, Sola w researchu i Sparka w audycie SCSS to preferencje do ponownej oceny, nie wyłączność ani kolejność.

### Macierz — wstęp, wiersze z powtórzeniami reguł i akapit pod tabelą (linie 73, 78, 80–85, 87, 89, 93)

> Efforty to natywne konfiguracje linii. Przed wywołaniem potwierdzasz obsługę pary i narzędzi, bo nazwa modelu nie dowodzi dostępu. Sygnał dostępności podaje reguła 2: hook dla Claude'a, `[pule]` i komunikaty wrapperów dla reszty. Możliwość nie oznacza przydziału.
>
> […]
>
> | `koordynator-fali` — Sonnet 5.5 `high` (pilotaż D) | wykonanie pakietu fali architekta: briefy, walidacja, recenzje, obalanie P0/P1, korekty, raport | bez kodu, bez zmiany decyzji, bez fal z plikami niezmiennika; odbiór u architekta |
>
> […]
>
> | `wykonawca-sonnet-xhigh` — Sonnet 5.5 `xhigh` | pliki niezmiennika wyłącznie jako ramię próby C2, naprzemiennie z Opusem | poza próbą bez briefów |
> | `wykonawca` — Sonnet 5.5 `high` | Figma MCP, kontekst sesji, repo FE/BE | jedna warstwa; bez niezmienników Opusa; brief bez Figmy na równi z innymi liniami (reguła 3) |
> | `tester` — Haiku 5.5 `xhigh` | Vitest/AXE/xunit, czerwony test Buga; testy według wzorca dzieli ze Sparkiem `max` i Neonem `low`/`medium` (reguła 3) | test przed łatką w osobnym briefie; autor łatki nie edytuje testu |
> | `mechanik` / `zwiadowca` — Haiku 5.5 `low` | mechaniczne klucze i18n, rename, przeniesienie / fakty z repo (tylko odczyt); obie role dzieli z Gemini: Helium `low`/`medium`, Neon `low` (reguła 3) | bez implementacji high-stakes; oba mają wyjątek CZERWONEGO |
> | `audytor-a11y` — Opus `high` | delegowany audyt kontrastu, fokusu, tokenów; dzieli z Gemini 4 Neon `xhigh` (reguła 3) | audyt, nie implementacja |
> | Muse — `muse-spark-1.3-contributor`, `muse-wonder-full-1.0-contributor`, `muse-wonder-1.0-contributor`, `minimal…max`; para wg reguły 8 | `-Access write`: Node/dotnet, własne testy, przeglądarka przez `pwcli`; `-Access read`: audyt i recenzja | bez MCP na stałe (właściciel, 2026-11-26): brief wymagający MCP (ADO, Figma, Playwright MCP, QA Sphere, Mikrus) kwalifikujesz do innej linii; bez gita i `npm install`; high-stakes tylko jako wyjątek z reguły 2; Wonder w limicie (reguła 8); Wonder i Spark to jedna rodzina |
>
> […]
>
> | Codex — `gpt-6.2-sol` (`low…ultra`), `gpt-6-luna` (`low…max`); `gpt-6.3-astra` `high` tylko w próbie A6 | implementacja, testy, research; Figma (ekran z Figmy, makieta przez `use_figma`) i Playwright po potwierdzeniu; `-Mode review` do odczytu | implementacja i testy porcjami ≤ 5 plików, recenzja w całości; bez plików niezmiennika; high-stakes wg reguły 7; research bez powłoki |
>
> […]
>
> | Bramka końcowa — `gpt-6.2-sol` `max` | odczyt całego feature'a high-stakes po recenzjach fal; FE i BE równolegle przy zapasie okna 5 h, inaczej sekwencyjnie | reguła 6; limit blokuje bramkę bez obniżania pary; w próbie A6 dodatkowo `gpt-6.3-astra` `high` na tym samym diffie |
>
> […]
>
> Agenci Claude'a nie recenzują pracy Claude'a (wyjątek: recenzja zastępcza, reguła 13). Muse nie recenzuje Muse, Gemini nie recenzuje Gemini, Codex nie recenzuje Codexa.

### Macierz — wiersz Gemini (linia 86; zmieniony też decyzją z 2026-12-20 o Carbonie)

> | Gemini — `agy`, konto A (Windows, zapis i odczyt) i konto B (WSL, tylko odczyt, bez MCP, wyłącznie Helium i Hydrogen; wrapper kieruje tam odczyt Helium sam): `gemini-4-neon-low/medium/high/xhigh`, `gemini-helium-low`, `gemini-helium-medium/high` (tylko odczyt na B), `claude-sonnet-5-5-high` tylko w próbie CA. Carbon `high` wyłącznie jako recenzent dodatkowy (reguła 13); Hydrogen i Orchestrator poza routingiem (AA 2026-12-19: Helium ma na każdym stopniu wyższy indeks przy tym samym albo niższym koszcie zadania); Helium `xhigh` poza routingiem do lokalnych wyników (kandydat na recenzję średniej stawki na B: AA 55 przy 3,80 $ wobec Neona `high` 57 przy 4,39 $) | zapis, własny lint/test, MCP ADO/Playwright/Angular/QA Sphere/Mikrus/Figma, odczyt `D:\projects\DTCode` i WWW. Helium i Neon to **linia balansująca z drabiną kosztu** (właściciel, 2026-12-02, Helium od 2026-12-19; reguła 3): wykonawca bez niezmiennika (także ekran z Figmy i makieta w Figmie), recenzja niskiej i średniej stawki, research, fakty z repo, mechanika, testy według wzorca, audyt dokumentów, recenzja QA Sphere — każde na najniższym stopniu, który udźwignie brief | nigdy pisanie plików niezmiennika; recenzja plików niezmiennika tylko Neon `xhigh` w próbie G4. Pula B bierze odczyt Helium (`low` proste fakty z repo, `medium`/`high` zamiast Neona `low`/`medium`); Neon, Carbon, zapis, Figma i MCP biorą z puli A; 429 blokuje tylko swoje konto. Wolumen idzie na tanie stopnie, żeby pule starczyły na G4 i Carbon |

### Koszt — zasady stałe (linie 99–101)

> - **Claude:** koszt to głównie ponowne czytanie kontekstu; effort działa na 9–18 % kosztu, więc jest dźwignią jakości (reguła 15). Odczyt cache Sonneta 5.5 kosztuje połowę Opusa (0,10 wobec 0,20 $ za 1M, cennik od 2026-10-07), ale główną oszczędnością jest krótszy kontekst; Haiku czyta ~20× taniej.
> - **Muse:** dźwignią jest model, potem kontekst, effort na końcu.
> - **Recenzja:** ~80 % kosztu to czytanie kodu, więc dźwignią jest wybór diffów.

### Reguła 2 — Źródła (linia 145)

>    **Źródła.** Nie pytasz o ręczne `/usage`. Hook `~/.claude/bin/limity-hook.mjs` czyta endpoint co ≤ 90 s i dopisuje `[limity Claude]` oraz `[pule]` (Codex, Muse, Gemini; `~/.claude/limity/pule.json` odświeża w tle `limity-pul.py`, najwyżej co 10 min); wrappery dostarczają rzeczywiste komunikaty i raporty.

### Reguła 3 — brief bez Figmy i hook briefów (linia 176)

>    **Brief bez Figmy i bez niezmiennika — Sonnet na równi z innymi liniami (właściciel, 2026-12-10, plan Ultra).** Kwalifikujesz go do `wykonawca`, Sparka `max`, Gemini 4 Neon (`medium`, złożony `high`) albo krótkiego briefu Codexa (≤ 5 plików) według lokalnych wyników archetypu, czasu do akceptacji i zapasu pul; żadna linia nie ma pierwszeństwa. Gdy Claude wyprzedza tempo tygodnia, obowiązuje reguła 2. Recenzja innej rodziny i odbiór bez zmian. Hook `~/.claude/bin/brief-hook.mjs` (od 2026-12-02) odrzuca start `wykonawca-opus` i `wykonawca-sonnet-xhigh` bez sekcji „Pliki niezmiennika” albo znacznika `[za trudny dla Sonneta: …]`; dziennik odmów `~/.claude/limity/brief-hook.jsonl`.

### Reguła 3 — drabina Gemini: nagłówek i akapit pod listą (linie 184, 192)

>    **Drabina Gemini (właściciel, 2026-12-02; Helium zamiast Hydrogena od 2026-12-19).** Pula Google liczy koszt tokenów: token Helium kosztuje połowę Neona, a niższy effort tnie tokeny rozumowania (pomiary AA z 2026-12-02 i 2026-12-19: archiwum). Stopień dobierasz najniższy, który udźwignie brief:
>
> […]
>
>    Tanie stopnie balansują inne pule: gdy Claude wyprzedza tempo tygodnia, przejmują najpierw jego pracę pomocniczą (`zwiadowca`, `mechanik`, `tester`, `wykonawca` bez Figmy), a przy małym zapasie Codexa jego recenzje. Mocne stopnie zostawiasz stawce, która ich wymaga, żeby pula starczyła na G4 i Carbon.

### Reguła 3 — powtórzenia na końcu reguły (linia 198)

>    Fale mają rozłączne pliki, jedna warstwa na brief. Wykonawca sprawdza własne pliki i raportuje zwięźle; architekt odbiera artefakty i pełne sprawdzenia fali. Koszt korekt i czas do akceptacji liczą się razem z pierwszym przebiegiem. Indeks ani cena tokenu nie są dowodem jakości.

### Reguła 6 — nagłówek i przebieg bramki (linie 213, 218)

> 6. **Bramka high-stakes — `gpt-6.2-sol` `max` (od 2026-10-05; Sol 6.2 od 2026-11-25, właściciel).**
>
> […]
>
>      - Przy sygnale ostrzegawczym albo bez odczytu idą **sekwencyjnie**: w 1603-G-1 dwie równoległe bramki na dużym diffie wyczerpały okno Plus.

### Reguła 7 — niezależność bramki i Terra (linie 233, 240)

>    Pliki niezmiennika pisze wyłącznie `wykonawca-opus` (wyjątki: CZERWONY, C2), więc bramka Sol jest wobec nich niezależna. W funkcji high-stakes Codex może pisać briefy bez niezmiennika (ekrany, szablony, style, i18n, testy); ich niezależność daje recenzja fali spoza Codexa. Limit to ponowna kwalifikacja (reguła 2).
>
> […]
>
>    **Terra poza routingiem (właściciel, 2026-11-25).** Sol 6.2 `high` i `medium` mają w AA wyższy indeks i niższy koszt zadania niż `gpt-6.1-terra` `max`. Nowy model linii Terra wraca do oceny dopiero, gdy wyjdzie.

### Reguła 8 — koszt Muse i powtórzenie o plikach niezmiennika (linie 242, 259)

> 8. **Muse — para per archetyp, twardy limit Wondera (od 2026-10-20; limit we wrapperze od 2026-11-01).** Spark 1.3 contributor kosztuje ≈ 0,05 % tygodnia na przebieg `max`. Wonder (Full i 1.0 po tej samej cenie, bez trybu contributor) kosztuje ≈ 3 %, czyli ≈ 70 Sparków — to Wonder wyczerpuje pulę. Spark zawsze z sufiksem `-contributor`, bez niego kosztuje 12–75× więcej.
>
> […]
>
>    Pliki niezmiennika poza wyjątkiem CZERWONEGO pisze wyłącznie `wykonawca-opus` (właściciel, 2026-10-12; próba C2); wyższy indeks Wondera nie otwiera high-stakes. Ocena po 10–15 istotnych briefach Muse w tym podziale obejmuje: czy tydzień dociąga do niedzieli, Wondery wobec limitu, rundy z wykonania per para oraz potwierdzone i obalone P0/P1 Sparka `max` w recenzjach średniej stawki i w QA Sphere.

### Reguła 13 — jednostka i wybór recenzenta (linie 283, 286–287)

>     Rekordy z 08–16.11 pokazują, że recenzje, korekty i kontynuacje zajmowały 2–3× więcej czasu przebiegów niż pierwsza implementacja.
>
> […]
>
>     - **Niska stawka:** preferujesz Sola `high` albo Gemini 4 Neon `medium` przed Muse (właściciel, 2026-10-12: Spark zgłaszał najwięcej P0/P1 do obalenia, a tygodniowa pula Muse jest cenna). Codexa wybierasz, gdy `[pule]` zostawia zapas na bramkę.
>     - **Wyższa stawka:** Muse z parą z reguły 8 — Wonder Full `max` dla plików niezmiennika (w próbie G4 naprzemiennie z Neonem `xhigh`); dla średniej stawki Spark `max`, Gemini 4 Neon `high` (właściciel, 2026-11-24) albo Sol `high` przy zapasie na bramkę.

### Reguła 14 — przykłady z #2913 (linie 312, 321, 334)

>     - Decyzja należy do właściciela i zapada w planie. Przykład: #2913 urósł z walidatora FE do migracji 12 kolumn i trwał 10,6 h aktywnej pracy.
>
> […]
>
>     **Potok zamiast szeregu (od 2026-11-16).** W #2913 przez 75 % aktywnego czasu w tle działało dokładnie jedno zadanie.
>
> […]
>
>     - Pełnego zestawu nie uruchamia, chyba że wymaga tego oracle briefu, np. powtórzenia testu niestabilnego. W #2913 wykonawcy wywołali `dotnet test` ok. 37 razy, a pełny zestaw trwa ok. 12–13 min.

### Reguła 14 — próby zamknięte i odczyt AA w próbie A6 (linie 344–346, 367)

>     - **Zamknięte** (rejestr i archiwum):
>       - Figma — zostaje `wykonawca` Sonnet `high`;
>       - tester — Haiku 5.5 `xhigh`; dalej obserwujesz brief Buga („fałszywy czerwony”), fałszywą zieleń i przebiegi > 300 tys.
>
> […]
>
>       Po jednej funkcji wynik idzie do właściciela: zmiana bramki, przedłużenie próby albo powrót do samego Sola. AA z 2026-12-11: Astra 6.3 `high` 58 przy 2,39 $ za zadanie wobec Sola 6.2 `max` 54 przy 1,14 $ (archiwum).

### Reguła 15 — pomiary kosztu i kontekstu (linie 369, 377, 383, 385)

> 15. **Długość kontekstu to główny koszt Claude'a:** 54–81 % to ponowne czytanie kontekstu, wyjście tylko 9–18 %.
>
> […]
>
>     - Kontynuacja po progu to błąd podziału: zapisujesz ją w rejestrze i następny plan dzielisz drobniej. W #2913 trzy kontynuacje kosztowały ok. 1,7 h. Sprawdzenia mają ciche wyjście (same błędy), bez całych plików i logów. Raport wykonawcy jest zwięzły (co zmienione, dowody, odchylenia), bez wklejonego diffu — diff czytasz sam, tylko potrzebne pliki.
>
> […]
>
>     - kompakcja sesji głównej przy `autoCompactWindow` 300 tys. (subagenci 400 tys. we frontmatterze, żeby strażnik kontekstu zdążył przed kompakcją), a hook PreCompact `kompakcja-hook.mjs` każe zachować decyzje, briefy w toku i znaleziska, bez treści plików (od 2026-12-02; pomiar: architekt 61 pp tygodnia 22–29.11, archiwum);
>
> […]
>
>     - po resecie tygodnia hook SessionStart `pomiar-tygodnia-hook.mjs` raz podaje pp per grupa z `~/.claude/bin/pula-tygodnie.py` (stawka 24,4 $/pp od planu Ultra, do sprawdzenia po tygodniu 13–20.12; tabele w `~/.claude/limity/pomiar-tygodnia/`); porównujesz z bazą 22–29.11 (51 pp w tej stawce), dopisujesz wpis do archiwum i sprawdzasz rundy w rejestrze (od 2026-12-02);

---

## 2026-12-20 — protokoły prób do routing-proby.md, sekcje ogólne z projektów

Protokoły prób C2, D, E3, G4, CA i A6 oraz prób zamkniętych (Figma, tester) przeszły dosłownie z reguły 14 globalnego `CLAUDE.md` do normatywnego `D:\projects\DTCode\Claude_Skills\docs\routing-proby.md` (w regule 14 został spis z jednym zdaniem na próbę), sekcje ogólne plików architekta projektów (plan po polsku, kontrakt briefu, push z numerem elementu ADO, dokumentacja jako źródło prawdy, wdrożenia i GitHub Environments, dwa stosy) — do nowej sekcji „Praca architekta we wszystkich projektach”, a akapit o `sync-routing.py` i `working-mode-architekt.md` zastąpiła sekcja „Reguły projektów — jedno źródło”.

**Przeniesione liczby AA (dosłownie, reguła 13, „Recenzent dodatkowy”):**

> Pewność niska (AA 2026-12-20: Helium `xhigh` 55 przy 3,80 $ za zadanie).

W regule został wniosek: „Pewność niska (porównanie z AA, bez lokalnych wyników).”

---

## 2026-12-21 — Claude Opus 5.6 i Sonnet 5.6 w miejsce 5.5

**Fakty (dokumentacja Anthropic, przegląd modeli, 2026-12-21).** `claude-opus-5-6` i `claude-sonnet-5-6`, ceny bez zmian wobec 5.5: Opus 4 / 20 $ za MTok, Sonnet 2 / 10 $, odczyt cache 5 % ceny wejścia (Opus 0,20 $, Sonnet 0,10 $). Domyślny effort w API `medium` u obu (Sonnet 5.5 miał `high`), okno 1 mln, wyjście 128 tys. Haiku 5.5 bez następcy.

**Odczyt AA (2026-12-21, `/api/v2/language/models/free`): Intelligence Index / koszt zadania w $.**

| Model | `low` | `medium` | `high` | `xhigh` | rekord bez przyrostka |
| --- | --- | --- | --- | --- | --- |
| Opus 5.5 | 32 / 1,16 | 45 / 2,91 | 48 / 4,17 | 54 / 7,40 | 55 / 12,22 |
| Opus 5.6 | 59 / 1,42 | 59 / 1,58 | 61 / 2,12 | 62 / 3,35 | 65 / 11,37 |
| Sonnet 5.5 | 23 / 0,63 | 28 / 0,94 | 38 / 1,98 | 46 / 4,96 | 52 / 12,25 |
| Sonnet 5.6 | 46 / 0,55 | 49 / 0,73 | 54 / 1,40 | 57 / 2,80 | 59 / 7,82 |
| Haiku 5.5 | 17 / 0,18 | 22 / 0,46 | 26 / 0,84 | 31 / 1,33 | 34 / 2,28 |

Przy każdym efforcie 5.6 ma wyższy indeks i, poza Opusem `low`, niższy koszt zadania niż 5.5. Tabela producenta z dnia premiery (kontekst, nie dowód): FrontierCode 2.0 Opus 5.6 `xhigh` 57,6 %, Sonnet 5.6 `xhigh` 52,1 %, Gemini 4 Neon `high` 46,2 %, GPT-6.3 Astra 44,1 %.

**Klienty Claude Code.** 2.1.353 (rozszerzenie VS Code Insiders, aplikacja desktopowa i CLI z npm) odrzuca oba ID przed wywołaniem API (`[claude-code:unrecognized_model]`). 2.1.354 (npm i Marketplace, 2026-12-21) przyjmuje `claude-opus-5-6` i `claude-sonnet-5-6` z `--effort xhigh`, a aliasy `opus` i `sonnet` wskazują w nim 5.6; sesja architekta (`"model": "opus"` w ustawieniach) przechodzi więc sama po aktualizacji klienta. Tryb `--bare` nie czyta poświadczeń abonamentu (`Not logged in`), więc próbę modelu robisz bez niego. `agy models` (1.5.16) ma nadal tylko Claude Opus i Sonnet 5.5.

**Decyzje.**
- Wszystkie linie Opusa i Sonneta przechodzą na 5.6 z tymi samymi effortami: `wykonawca-opus` i `audytor-a11y` → `claude-opus-5-6`, `wykonawca`, `wykonawca-sonnet-xhigh` i `koordynator-fali` → `claude-sonnet-5-6`. Haiku bez zmian. Pewność niska: brak lokalnych wyników 5.6, a następca w tej samej linii przy tym samym effortcie nie obniża jakości wobec AA.
- Próba C2 liczy się od nowa na parze 5.6 (właściciel, 2026-12-21); nierozliczone 3:3 na 5.5 zostaje historią. D biegnie dalej z modelem w rejestrze. CA zostaje na `claude-sonnet-5-5-high` w `agy`, dopóki `agy` nie da Sonneta 5.6.
- Effort architekta bez zmian (`xhigh`, reguła 4). Pomiar lokalny 14–21.12 (62 transkrypty, 17 799 żądań Opusa po cenniku API): odczyt cache 47 %, zapis cache 34 %, wyjście razem z myśleniem 19 %. Effort działa głównie na wyjście, więc przejście z `xhigh` na `high` oszczędza rząd kilku procent kosztu architekta, nie różnicę kosztu zadania z AA (3,35 → 2,12 $). Zmiana effortu architekta wymaga decyzji właściciela, najlepiej jako próba z kryterium ustalonym przed nią.
- `claude-okna-5h.py`: dopisane ceny `opus-5-6` oraz `sonnet-5-6` i `sonnet-5-5` z odczytem cache 0,10 $ (wcześniej Sonnet 5.5 wpadał pod klucz `sonnet-5` z 0,20 $, a Opus 5.6 pod `opus-5` z cenami Opusa 5).

## 2026-12-22 — klauzula stopu z progiem i kontrakt wykonawcy w stylu STE (próba S1)

**Decyzja (właściciel, 2026-12-22).** Klauzula stopu dostaje próg i osobną wersję dla recenzji, audytu i researchu, a `reguly/kontrakt-wykonawcy.md` jest przepisany w stylu ASD-STE100 bez zmiany pozostałych reguł. Skryptu sprawdzającego brief nie budujemy. Protokół i kryteria: `routing-proby.md`, S1.

**Dawna klauzula wykonawcy i recenzenta (do 2026-12-22):** „Jeśli założenie tej specyfikacji jest błędne, STOP i zgłoś to, zamiast wykonywać ją dosłownie.” Zostaje przy plikach niezmiennika i u `mechanik`.

**Pomiar klauzuli.** Rejestr od 16 do 21.12: 11 przebiegów Codexa bez wyniku, które nowa klauzula najpewniej by przepuściła (ocena architekta po opisach, nie pomiar): 9 recenzji i prac nad drobną nieścisłością, 2 budowy raportu HTML. Kontrprzykład: raz Codex zatrzymał się mimo podobnej wskazówki. Większość zatrzymań wykonawców była słuszna.

**Pomiar kontraktu.** Średnie zdanie 21,6 → 11,4 słowa, najdłuższe 61 → 23, zdań ponad 25 słów 9 z 30 → 0 z 69, rozmiar 4089 → 4956 B (po poprawkach z recenzji Muse).

**Pomiar odrzuconego skryptu.** Prototyp na 293 briefach z 7–21.12: 2200 ścieżek, 22 oznaczone, najwyżej 6 prawdziwych błędów w 6 briefach (2 %); 1970 nazw z kodu, 67 oznaczonych, żadnego pewnego błędu. Briefów subagentów niezapisanych do pliku pomiar nie obejmuje.

## 2026-12-22 — bramka high-stakes: Astra `high` zamiast Sola `max`

**Decyzja (właściciel, 2026-12-22).** Bramką jest na stałe `gpt-6.3-astra` `high`, a próba A6 jest zamknięta. Protokół i wyniki trzech funkcji: `routing-proby.md`, „Próby zamknięte”.

**Dawna reguła 6 (do 2026-12-22):** bramka `gpt-6.2-sol` `max`; `gpt-6.3-astra` czytała ten sam diff tylko w próbie A6.

**Skutek dla prób w toku.** C2 i G4 porównują ramiona także przez wynik bramki. Wyniki sprzed 2026-12-22 pochodzą od Sola `max`, więc przy rozliczeniu podajesz bramkę każdej funkcji.

## 2026-12-24 — Muse Ember 1.1 w próbie obok Sparka 1.3 (próba EM)

**Decyzja (właściciel, 2026-12-24).** Ember 1.1 `max` wchodzi do próby obok Sparka 1.3 `max` w implementacji i testach; recenzje zostają u Sparka. Kryterium zatwierdzone tego samego dnia z jedną zmianą: ocenę, który model lepiej nadaje się do naszych zastosowań, robi Opus 5.6 `xhigh`, a wynikiem może być kombinacja obu modeli. Protokół i kryterium: `routing-proby.md`, EM.

**Odczyt AA (strony modeli, 2026-12-24).** Obecny indeks (v5.1.1) nie ma wyniku Sparka 1.3, bo AA oznacza go jako wycofany, więc porównanie opiera się na testach składowych. Ember 1.1 w indeksie: `max` 37, `xhigh` 36, `high` 34 (artykuł premierowy podaje 41, bez wersji indeksu).

| Test | Ember 1.1 `max` | Ember 1.1 `high` | Spark 1.3 `max` |
| --- | --- | --- | --- |
| Terminal-Bench 4.1 | 54,0 % | 41,9 % | 33,3 % |
| FrontierCode-AA 2.0 | 29,7 % | 25,9 % | 23,1 % |
| Terminal-Bench-Science 0.1 | 29,0 % | 25,7 % | 11,0 % |
| AA-Briefcase v1.1 (Elo) | 1568 | 1431 | 1581 |
| HLE-Diamond | 29,0 % | 27,6 % | 33,7 % |
| AA-Omniscience, trafność | 25,0 % | brak | 38,0 % |
| Prędkość, tokeny/s | 286 | 280 | 114 |

Ember jest mocniejszy w kodowaniu i pracy w terminalu, słabszy w wiedzy, dlatego próba nie obejmuje recenzji, audytów ani dokumentacji. Uwaga z 2026-11-24 („podobny indeks” do Sparka) dotyczyła starszego Embera (Terminal-Bench 4.0: 0,409).

**Cennik za 1M (cache / wejście / wyjście).** Ember 1.1 standard 0,002 / 0,07 / 0,35 $; Spark 1.3 contributor 0,002 / 0,10 / 0,20 $ (zrzut z 2026-10-25). Wejście jest tańsze, wyjście droższe.

**Sonda dostępu (wrapper, host Windows, `low`, `-Access read`).** `muse-ember-1.1-contributor` i `muse-ember-1.1` odpowiadają (`spark-20261224-102444-12096`, `spark-20261224-102456-13808`), a zmyśloną nazwę `muse-ember-9.9-contributor` serwer odrzuca („does not exist or you lack access”), więc nazwa jest sprawdzana przy wywołaniu. Przyjęcie sufiksu nie dowodzi zniżki contributor. Zapisu i narzędzi sonda nie sprawdzała.

**Linia bazowa Sparka `max` z rejestru (wpisy per brief, 2026-11-01…12-15).** Implementacja: 81 wpisów, średnio 0,77 rundy, 35 bez korekt; testy: 18 wpisów, średnio 0,67, 9 bez korekt. Pewność niska: archetyp przypisał skrypt po słowach, a od 2026-12-14 wpisy są zbiorcze i nie dają rund per brief. Dlatego próba porównuje dwa ramiona prowadzone równolegle, a nie Embera z historią.

### Wynik próby EM (2026-12-24)

**Przebieg.** Właściciel zlecił próbę od razu, na prawdziwych briefach z historii. Oba modele (`max`, `-Access write`, host Windows) dostały te same 9 briefów w osobnych kopiach repozytoriów cofniętych do stanu sprzed zmiany, po jednym przebiegu na brief. Ukryte testy pochodziły z commitów wzorcowych. Oceniał Opus 5.6 `xhigh` w dwóch osobnych przebiegach (BE oraz FE z testem) bez nazw modeli, z literami A/B losowanymi w każdym zadaniu; po odsłonięciu autorów napisał rekomendację.

| Zadanie | Ukryte testy Ember / Spark | Werdykt | Korekta | Czas (min) | Koszt (¢) |
| --- | --- | --- | --- | --- | --- |
| F1 kontrast Tag (ZebraniFE) | 11/11, 11/11 | remis | — | 3,5 / 1,9 | 1,50 / 1,07 |
| F2 logotyp < 16 px (MPLRT_FE) | 146/146, 146/146 | remis | — | 4,2 / 4,8 | 1,61 / 1,45 |
| F3 sekcja Instrukcja (MPLRT_FE) | 14/16, 16/16 | Spark, duża | obaj | 5,1 / 13,2 | 2,73 / 5,39 |
| F4 opisy podstron (MPLRT_FE) | 67/67, 67/67 | Spark, mała | — | 7,9 / 10,6 | 3,42 / 4,15 |
| T1 test `afterRouterScroll` | 7 z 8 mutantów u obu | remis | — | 6,5 / 7,6 | 2,72 / 2,52 |
| B1 miejscowość siedziby (DTCodeBE) | 16/16, 16/16 | remis | — | 5,6 / 5,7 | 1,16 / 1,07 |
| B2 zapisy zakończone (MPLRT_BE) | 83/83, 83/83 | remis | — | 4,3 / 6,0 | 2,96 / 2,64 |
| B3 ocena dla laika (DTCodeBE) | 1090/1090, 1089/1089 | Ember, mała | Spark | 7,0 / 6,8 | 2,98 / 2,88 |
| B4 ponowna ocena (DTCodeBE) | 20/21, 24/24 | Spark, mała | — | 4,6 / 11,0 | 2,57 / 4,34 |
| Razem | | Spark 3, Ember 1, remis 5 | Ember 1, Spark 2 | 48,7 / 67,6 | 21,7 / 25,5 |

**Potwierdzone wady.**
- Ember, F3, P0: `path: string | null` we wspólnym typie sekcji psuje `editor.routes.ts` (8 × TS2322), `ng build` pada. Własne testy 46/46 tego nie wykryły, bo `ng test --include` nie sprawdza typów w innych plikach. Brief zakazywał pełnego builda i nie prosił o `tsc`. Do tego P2: własne klasy zamiast wskazanej klasy projektu.
- Spark, B3, 2 × P2: prompt bez limitu liczby i długości ryzyk oraz zepsute polskie znaki w opisie enuma; testy, build i format tego nie wykryły. F3, P2: link nie wypełnia wyższego kafla (z odczytu CSS, tak samo w rozwiązaniu wzorcowym).
- Ember, B4, P3 i luka briefu: przy pustej liście zapisuje czas żądania oceny. Spark to zauważył i naprawił.

**Kryterium.** Rundy korekt: spełnione (1 wobec 2). P0/P1 i defekty: niespełnione (P0/P1 1 wobec 0). Koszt: spełnione (0,85×), ale przewaga pochodzi z F3 i B4; w pozostałych siedmiu zadaniach Ember jest o ok. 4 % droższy. Mediana czasu 5,1 wobec 6,8 min nie rozstrzyga, bo nie ma remisu.

**Rekomendacja Opusa.** FE: Spark, pewność średnia. BE i testy: zostaje Spark, pewność niska, bo przewagi nie ma. Podziału na warstwy nie poleca.

**Ograniczenia.** Jeden przebieg na zadanie, zadania z zaakceptowanych prac Sparka, bardzo dokładne briefy (stąd remisy), obie oceny od jednego modelu. Jeden ukryty test B2 odrzucony dla obu, bo sprawdzał regułę spoza briefu.

**Decyzja właściciela (2026-12-24).** Próba zamknięta, zostaje Spark 1.3 `max`, Ember 1.1 poza routingiem. Briefy FE dostają kontrolę typów (`routing-szczegoly.md`, § Reguła 14).

**Wybór polecenia kontroli typów.** `npx --no-install ngc -p tsconfig.app.json --noEmit` zamiast proponowanego `tsc`. Oba wykrywają błąd Embera z F3. Błąd wstawiony na próbę w szablonie HTML wykrył tylko `ngc`; `tsc` skończył kodem 0. Na bieżącym kodzie 8 repozytoriów FE `ngc` kończy się kodem 0 w 7–23 s i niczego nie zapisuje.

**Propozycje niewdrożone.** Przy zmianie wspólnego typu lista miejsc użycia w raporcie; wyszukiwanie zepsutych polskich znaków w diffie przy odbiorze.

Materiał (briefy, diffy A/B, klucz, skrypty, ukryte testy, raporty Opusa): `D:\projects\DTCode\_robocze\EM-ocena\`, kopie repozytoriów: `D:\projects\DTCode\_robocze\EM\`.
