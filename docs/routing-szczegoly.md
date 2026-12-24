# Szczegóły reguł routingu

Plik normatywny razem z globalnym `CLAUDE.md` (źródło: `D:\projects\DTCode\Claude_Skills\harness\CLAUDE.md`). Rdzeń trzyma zasady, twarde bramki, zakazy, wyzwalacze i każdą regułę 1–15 z warunkami, które zmieniają decyzję architekta; tutaj leżą uzasadnienia, parametry, listy stopni i przydziałów, mechanika hooków i wrapperów, procedury krok po kroku, kryteria ocen pilotaży i progi liczbowe. Kiedy go czytasz: rdzeń, akapit „Poza tym plikiem”. Zmieniając regułę obecną w obu plikach, poprawiasz oba.

Fragmenty przeniesiono z rdzenia 2026-12-20 dosłownie albo z minimalnymi zmianami (wcięcia, nagłówki, „globalny `CLAUDE.md`” zamiast „ten plik”). Sekcje idą w kolejności rdzenia; w rdzeniu w miejscu każdego fragmentu zostało sedno reguły z jej warunkami i odsyłacz „(szczegóły: § …)” (korekta 2026-12-20 po recenzji). Protokoły prób: `routing-proby.md`; pomiary i dawne wersje: archiwum `routing-historia.md`.

## Budżety — cztery osobne kieszenie

| Silnik | Liczenie i odczyt zapasu |
| --- | --- |
| Claude | **Jeden limit tygodnia** na wszystkie modele, apki, przeglądarkę i Claude Code (reset w niedzielę 04:00); Fable ma w nim osobny limit 50 %. Bez okna 5 h; do automatycznej weryfikacji konta działa limit tymczasowy, a hook pokazuje okno. Największa pula. Odczyt: `[limity Claude]`. |
| Muse | Okno 5 h i tydzień (reset w poniedziałek 00:00 UTC). Odczyt: `[pule]`; `allowance: null` → `nieznany`. 429 z resetem w poniedziałek 00:00Z = tydzień, z resetem za minuty–godziny = okno 5 h. |
| Codex | Okno 5 h i tydzień; waga wiadomości rośnie z modelem, kontekstem, effortem i narzędziami. Odczyt: `[pule]` (procent obu okien, reset, darmowe resety). |
| Gemini (`agy`) | Okno 5 h i tydzień per konto, osobno dla grup „Gemini” i „Claude and GPT”; modele Gemini konta biorą z jednej puli (2026-11-01, 2026-11-24). Wrapper kieruje odczyt Helium na B, a zapis i modele spoza B na A. Zapasu nie da się odczytać: wrapper zapisuje 429 per konto, a `[pule]` pokazuje `Gemini: A …, B …`. 429 blokuje tylko swoje konto do resetu; 503 wrapper ponawia. |

## Preferencje — wyłącznie wśród dopuszczonych kandydatów

Dotychczasowe wyniki Spark/Gemini w recenzji, Sola w researchu i Sparka w audycie SCSS to preferencje do ponownej oceny, nie wyłączność ani kolejność.

## Koszt — zasady stałe

- **Claude:** Odczyt cache Sonneta kosztuje połowę Opusa, a Haiku wielokrotnie mniej.
- **Modele agentów przypięte pełnym ID:** `claude-opus-5-6` (`wykonawca-opus`, `audytor-a11y`) i `claude-sonnet-5-6` (`wykonawca`, `wykonawca-sonnet-xhigh`, `koordynator-fali`) od 2026-12-21, oba od Claude Code 2.1.354, oraz `claude-haiku-5-5` (`tester`, `mechanik`, `zwiadowca`; ≥ 2.1.296; starszy klient pod aliasem `haiku` daje Haiku 4.5). Klient, który nie zna ID, odrzuca wywołanie agenta (`unrecognized_model`), więc nowe ID instalujesz dopiero wtedy, gdy wszystkie klienty — rozszerzenie VS Code, aplikacja desktopowa i CLI z npm — mają wersję, która je zna. Sesja architekta biegnie pod aliasem `opus` z ustawień; od 2.1.354 wskazuje on Opusa 5.6.

## Reguła 2 — Sygnały dostępności i ponowna kwalifikacja

**Źródła.** Nie pytasz o ręczne `/usage`. Hook `~/.claude/bin/limity-hook.mjs` dopisuje `[limity Claude]` (odczyt co ≤ 90 s) oraz `[pule]` (Codex, Muse, Gemini; odświeżane w tle najwyżej co 10 min). Wrappery dostarczają rzeczywiste komunikaty i raporty.

**Tempo tygodnia** (od 2026-11-01; reguła stała od 2026-12-18). Hook podaje wyprzedzenie zużycia wobec tempa liniowego. Powyżej +10 pp fazy bez niezmiennika idą do `koordynator-fali`, recenzje poza Wonderem, briefy bez Figmy poza Claude'a. Powyżej +20 pp na Opusie zostaje tylko projekt, pliki niezmiennika i odbiór. To wskazówka, nie blokada; progi ŻÓŁTY i CZERWONY bez zmian.

**Po limicie albo rzeczywistym niepowodzeniu** nie ma stałej kolejności fallbacków. Odbierasz stan artefaktów, aktualizujesz sygnał, ponownie kwalifikujesz (reguła 12) i zapisujesz nową parę, powód, pewność i alternatywy. Figma nadal wymaga MCP, recenzja innej rodziny (wyjątek: recenzja zastępcza, reguła 13), a testy właściwego oracle. Bramka zachowuje parę (reguła 6). Gemini po 3 × 503 to rzeczywiste niepowodzenie. Po resecie kwalifikujesz od nowa, bez automatycznego powrotu do dawnego przydziału.

## Reguła 3 — Kwalifikacja zamiast stałego przydziału

**Rozkład pracy pomocniczej (2026-11-24).** Celem jest używanie także innych silników, nie przeniesienie całej pracy z Claude'a:
- testy według istniejącego wzorca: `tester`, Spark `max` albo Neon `low`/`medium`; czerwony test Buga zostaje u `tester`;
- fakty z repo: `zwiadowca`, Helium `low` (proste: gdzie leży, kto używa) albo Helium `medium` na B lub Neon `low` (wymaga zrozumienia); tylko odczyt, wynik ze ścieżką i linią;
- mechaniczne edycje z gotową treścią (klucze i18n, rename, przeniesienie): `mechanik` albo Helium `low` (`-Access write`; wyrocznia: diff i lint);
- delegowany audyt a11y: `audytor-a11y` albo Neon `xhigh` (odczyt), z innej rodziny niż autor audytowanego kodu.

**Drabina Gemini (2026-12-02).** Pula Google liczy koszt tokenów, a niższy effort tnie tokeny rozumowania. Bierzesz najniższy stopień, który udźwignie brief:
- Helium `low` — mechanika z gotową treścią, proste fakty z repo;
- Helium `medium` i `high` — tylko odczyt bez MCP na koncie B, zamiast Neona `low` i `medium`: fakty wymagające zrozumienia i audyt dokumentów (`medium`), research i recenzja niskiej stawki (`high`);
- Neon `low` — fakty wymagające zrozumienia, audyt dokumentów, testy według wzorca;
- Neon `medium` — wykonawca bez Figmy, research, recenzja niskiej stawki;
- Neon `high` — ekran z Figmy i makieta, złożony brief, recenzja średniej stawki;
- Neon `xhigh` — tylko G4 i audyt a11y;
- Helium `xhigh` (B) albo Neon `high` (A) — recenzent dodatkowy.

Tanie stopnie balansują inne pule: gdy Claude wyprzedza tempo tygodnia, przejmują najpierw jego pracę pomocniczą (`zwiadowca`, `mechanik`, `tester`, `wykonawca` bez Figmy), a przy małym zapasie Codexa jego recenzje. Mocne stopnie zostawiasz stawce, która ich wymaga, żeby pule starczyły na G4 i recenzenta dodatkowego.

**Konto B najpierw dla odczytu (2026-12-02).** Odczyt bez MCP na poziomie Neona `low` albo `medium` dostaje najpierw Helium `medium` albo `high` na B, żeby pula A została na zapis, Figmę, MCP, recenzję średniej stawki i G4. Neona na A bierzesz, gdy brief wymaga MCP albo mocniejszego odczytu, albo gdy B jest zablokowane. Pewność niska (porównanie z AA, bez lokalnych wyników). Po 5 briefach per archetyp porównujesz z Neonem rundy oraz potwierdzone i obalone P0/P1.

## Reguła 4 — Architekt — Opus `xhigh` w pierwszym pilotażu

**Pilotaż D — koordynator fali (od 2026-11-01).** Falę bez plików niezmiennika architekt może przekazać `koordynator-fali` jako pakiet: komplet briefów, wykonawca i recenzent per brief z alternatywami, polecenia walidacji, kryteria odbioru. Koordynator uruchamia briefy, waliduje diff i ciche sprawdzenia, zleca recenzje, obala albo potwierdza P0/P1, odsyła korekty do autora i oddaje zwięzły raport z dosłownymi odpowiedziami na pytanie „Co uważasz za błędne w tej specyfikacji?”. Nie pisze kodu i nie zmienia decyzji. Odbiór fali (pełne lint/test/build, raport, wyrywkowy diff) zostaje u architekta.

## Reguła 6 — Bramka high-stakes — `gpt-6.3-astra` `high`

- **Przebieg.** Cały diff w jednym przebiegu, bez porcji; przy dużym diffie osobno FE i BE, każde w całości. Raz na feature, nie na etap. FE i BE puszczasz **równolegle**, gdy `[pule]` pokazuje zapas okna 5 h Codexa na oba przebiegi (od 2026-11-16); przy sygnale ostrzegawczym albo bez odczytu **sekwencyjnie**.
- **Para bez zmian.** Nie obniżasz modelu ani effortu dla oszczędności ani po limicie; limit nie uprawnia do słabszej bramki. Bramka nie czyni Astry wyborem dla zwykłych briefów. Starsze Astry (`gpt-6-astra`, `gpt-6.2-astra`) nie są bramką (`max` nie mieści się w Plus; 2026-10-05).
- **Poprawki po bramce.** Tę samą parę puszczasz na sam diff poprawek, aż nie zgłosi potwierdzonego P0/P1. Astra bywa łagodniejsza w ocenie wagi (PBI ZEB #3623: defekt P1 oznaczony jako P2), więc jej P2 w plikach niezmiennika sprawdzasz jak P1.

## Reguła 7 — Codex — od planowania, z kosztem i effortem per brief

**Pula Codexa (Plus, najmniejsza).** Zapas tylko z `[pule]`, procentów nie szacujesz; bez długich przebiegów i nieuzasadnionych wysokich effortów. W funkcji high-stakes:
- Codex dostaje tylko krótkie briefy bez niezmiennika (≤ 5 plików, effort ≤ `high`), gdy tydzień zostawia zapas na bramkę; cięższe idą gdzie indziej;
- po pierwszym komunikacie limitu przed bramką nie dostaje kolejnych briefów tej funkcji;
- **darmowy pełny reset**, gdy `[pule]` go pokazuje, to rezerwa bramki: proponujesz go właścicielowi zamiast czekania, nie zużywasz na zwykłe briefy.

## Reguła 8 — Muse — para per archetyp, twardy limit Wondera

| Archetyp briefu | Para |
| --- | --- |
| Wyjątek CZERWONEGO (plik niezmiennika `wykonawca-opus`); recenzja fali plików niezmiennika high-stakes (w próbie G4 naprzemiennie z Neonem `xhigh`) | Wonder Full `max`, w limicie |
| Implementacja bez niezmiennika (ekran bez Figmy, serwis, BE CRUD, testy), złożony brief bez niezmiennika, dokumentacja, audyt SCSS, korekty `-K`, ponowna recenzja poprawek, recenzja niskiej i średniej stawki | Spark 1.3 `max` |
| Operacyjne: worker przeglądarki (`pwcli`), zakup na PRE, korekta z gotową treścią (≤ 3 pliki) | Spark 1.3 `high` |
| Sonda dostępu, podbicie wersji | Spark 1.3 `low` |

**Ember 1.1 poza routingiem (właściciel, 2026-12-24, próba EM).** Na 9 briefach z historii Spark `max` wygrał 3, Ember 1, a 5 było remisem; w jednym zadaniu FE aplikacja z kodem Embera się nie budowała. Nowy model linii Ember oceniasz od nowa, gdy wyjdzie.

Wonder 1.0 nie ma archetypu — za tę cenę bierzesz Full. Wonder 1.0 i parę wyższą niż w tabeli przydzielasz tylko z powodem w briefie i rejestrze, np. Spark `high` → `max` po `NEED_FALLBACK`/`LOOP` przeglądarki albo Spark → Wonder Full, gdy recenzja okazała się high-stakes. Oszczędzasz modelem i krótszym briefem, nie zejściem z `max`.

**Limit Wondera egzekwuje wrapper:**
- Full i 1.0 razem, każdy status — najwyżej **10 w tygodniu** (od poniedziałku 00:00 UTC) i **3 w dniu** (od północy lokalnej); wyjątek CZERWONEGO mieści się w limicie;
- obejście tylko przez `-WonderPowod "<powód>"` dla krytycznego briefu, z meldunkiem dla użytkownika; koszt ani wygoda nie są powodem;
- po limicie recenzja plików niezmiennika idzie do innej rodziny (Sol `high`, z uwagą na pulę przed bramką) albo czeka do jutra; wyjątek CZERWONEGO czeka;
- brief Wondera trzyma kontekst krótko: diff plików niezmiennika i ich specyfikacja.

Ocena po 10–15 istotnych briefach Muse w tym podziale obejmuje: czy tydzień dociąga do niedzieli, Wondery wobec limitu, rundy z wykonania per para oraz potwierdzone i obalone P0/P1 Sparka `max` w recenzjach średniej stawki.

## Reguła 11 — Pytanie, zmianę jednolinijkową albo zadanie tańsze od briefu robisz sam

**Drobna korekta (od 2026-11-16).** Potwierdzone znalezisko recenzji albo odbioru poprawiasz sam, bez briefu korekty, gdy dotyczy plików bez niezmiennika, treść poprawki jest znana, a zmiana ma do ~10 linii w ≤ 2 plikach. Dowodem są ciche sprawdzenia tych plików: lint, spec albo `dotnet test --filter`. Ponownej recenzji nie zlecasz, chyba że poprawka zmienia logikę poza wskazanym miejscem. Pliki niezmiennika zawsze wracają do `wykonawca-opus`.

## Reguła 13 — Niezależna recenzja po każdej fali

**Wybór recenzenta** per jednostka recenzji, przed zależną falą: tylko odczyt, właściwy kontekst, zdolność do stawki, inna rodzina niż autor; wyższa stawka wymaga wyższej klasy. Przy niskiej stawce preferujesz Sola `high`, Gemini 4 Neon `medium` albo Helium `high` na koncie B (drabina Gemini, reguła 3) przed Muse (2026-10-12); Codexa wybierasz, gdy `[pule]` zostawia zapas na bramkę. Przy średniej stawce: Spark `max`, Gemini 4 Neon `high` (2026-11-24) albo Sol `high` przy zapasie na bramkę.

To preferencje, nie kolejność. Ranking ani historyczna przewaga nie tworzą wyłączności ani stałego fallbacku.

**Recenzent dodatkowy (właściciel, 2026-12-20).** Cały diff każdego feature'a high-stakes czyta raz Gemini Helium `xhigh` na koncie B (`-Access read`), a przy blokadzie B Gemini 4 Neon `high` na koncie A. Czyta po recenzjach fal i poprawkach, przed bramką, FE i BE osobno, z wyłączeniem plików napisanych przez Gemini. Recenzent podaje listę pominiętych plików Gemini w raporcie, a architekt wpisuje ją do rejestru. Potwierdzone znaleziska poprawiasz przed bramką. Nie zastępuje recenzji fal ani bramki i nie liczy się do ich niezależności. Po 3 funkcjach porównujesz jego potwierdzone i obalone P0/P1 z bramką i decydujesz o utrzymaniu. Pewność niska (porównanie z AA, bez lokalnych wyników). Carbon poza routingiem: w rejestrze nie dał żadnego potwierdzonego P0/P1, a limity blokowały go wielokrotnie.

**Recenzja zastępcza Claude → Claude (2026-12-15).** Gdy każda inna rodzina zdolna do stawki jest `zablokowana` rzeczywistym limitem (Codex, oba konta Gemini, Muse — ze źródłem i czasem), pracę Claude'a recenzuje agent Claude'a, zamiast czekać na reset. Recenzent ma inny model niż autor (kod Opusa → `wykonawca` Sonnet; kod Sonneta albo Haiku → agent Opusa), tylko odczyt, świeży kontekst i ten sam brief recenzji. Dotyczy recenzji fal, także plików niezmiennika; nie zastępuje bramki ani recenzenta dodatkowego. Gdy choć jedna inna rodzina jest dostępna, recenzuje ona. Rejestr oznacza taką recenzję jako zastępczą.

**Brief recenzenta** wymaga sprawdzenia scenariusza P0/P1 przed zgłoszeniem i dosłownego cytatu linii. Recenzję uruchamiasz od razu po odbiorze jej jednostki (brief niezmiennika albo ostatni brief rodziny w fali). Biegnie równolegle z następną niezależną falą; czeka na nią tylko fala zależna od recenzowanych plików. Brief researchu żąda adresu źródła przy każdym twierdzeniu.

**Weryfikacja.** Znaleziska weryfikujesz względem repo i wymagań; każde P0/P1 obalasz albo potwierdzasz jednym poleceniem przed poprawką (w pilotażu D robi to koordynator). Sprawdzasz rzeczywisty diff, testy, format, build i dowody; raport sam nie dowodzi ukończenia. Poprawki wracają do autora, jeśli nadal się kwalifikuje; inaczej oceniasz kandydatów ponownie. Wyjątkiem jest drobna korekta z reguły 11. Odbiór poprawki należy do architekta. Ocena routingu nie zastępuje recenzji kodu.

**Rejestr** istotnych briefów prowadzisz w `Claude_Skills/docs/model-routing-evaluation.md` (pola: sekcje 3–4). Bez promptów, diffów, danych osobowych, poświadczeń i surowych tokenów; tokeny zostają w raporcie per ADO; drobiazgi bez wpisu. Przegląd po 10–15 istotnych briefach, po zmianie modeli lub pomiaru limitów, po istotnym błędzie albo kilku kosztownych poprawkach. Oceniasz per archetyp; mała próbka nie ustanawia rankingu.

## Reguła 14 — Fale o rozłącznych celach

**Zakres PBI (od 2026-11-16).** Gdy plan odkryje pracę ponad treść PBI, która podnosi klasę stawki (migracja danych, plik niezmiennika albo dołączenie innego PBI), rekomendujesz podział: najpierw zakres PBI z własną bramą, rozszerzenie osobnym PBI. Łączenie rekomendujesz tylko wtedy, gdy nie podnosi stawki prostszej części. Decyzja należy do właściciela i zapada w planie.

**Testy BE (od 2026-11-16).** Jedyny wykonawca BE w fali uruchamia `dotnet build` i `dotnet test --filter <klasy testów briefu>`. Pełnego zestawu nie uruchamia, chyba że wymaga tego oracle briefu, np. powtórzenia testu niestabilnego. Architekt uruchamia pełny zestaw (`fala-odbior --pelny`) raz po każdej fali BE i raz przed bramą Sol albo bramą potwierdzenia. Korekty między odbiorami sprawdzasz `dotnet build` i `--filter` dotkniętych klas.

**Kontrola typów w briefie FE (właściciel, 2026-12-24).** Każdy brief FE, który zmienia kod aplikacji (`.ts` albo `.html` poza testami), ma w sprawdzeniach `npx --no-install ngc -p tsconfig.app.json --noEmit`.
- **Dlaczego:** `ng test --include` sprawdza typy tylko w plikach, które wciąga spec. W próbie EM testy były zielone, a aplikacja się nie budowała, bo zmiana wspólnego typu zepsuła trasy w innym pliku.
- **Dlaczego `ngc`, a nie `tsc`:** `tsc` nie sprawdza szablonów. `ngc` sprawdza kod i szablony, niczego nie zapisuje i trwa 7–23 s (zmierzone na 8 repozytoriach FE).
- **Błąd z własnej zmiany** wykonawca usuwa w plikach swojego briefu. Pliku spoza briefu nie rusza: zgłasza błąd z `plik:linia`. W fali równoległej może to być niedokończona praca innego briefu.
- Pełny build dalej robi architekt po fali.

**Tory poboczne.** Równoległe operacje na jednej stronie przeglądarki albo sekcji Figmy nie są rozłączne; przed zrzutem sprawdzasz `location.href`.

**Spis prób** (protokoły i kryteria: `D:\projects\DTCode\Claude_Skills\docs\routing-proby.md`):
- **C2** (od 2026-11-01, od 2026-12-21 od nowa na parze 5.6): `wykonawca-sonnet-xhigh` wobec `wykonawca-opus` na plikach niezmiennika.
- **D** (od 2026-11-01): `koordynator-fali` z pakietem fali bez plików niezmiennika wobec linii bazowej archetypu.
- **E3** (od 2026-11-01): agenci poza `koordynator-fali` z `omitClaudeMd: true` (piszący albo audytujący kod czytają najpierw `AGENTS.md` repo) wobec linii bazowej.
- **G4** (od 2026-11-24): Gemini 4 Neon `xhigh` wobec Wonder Full `max` w recenzji plików niezmiennika.
- **CA** (od 2026-11-24): `claude-sonnet-5-5-high` przez `agy` wobec linii bazowej archetypu w briefach bez niezmiennika i bez Figmy.
- **S1** (od 2026-12-22): klauzula stopu z progiem i kontrakt wykonawcy w stylu STE wobec dawnych wersji, na 30 kolejnych briefach.
- **Zamknięte:** EM (2026-12-24; zostaje Spark 1.3 `max`, Ember 1.1 poza routingiem), A6 (2026-12-22; bramką jest `gpt-6.3-astra` `high`), Figma (2026-10-12; zostaje `wykonawca` Sonnet `high`) i tester (2026-10-13; `tester` na Haiku 5.5 `xhigh`); przy `tester` dalej obserwujesz brief Buga („fałszywy czerwony”), fałszywą zieleń i przebiegi > 300 tys.

## Reguła 15 — Długość kontekstu to główny koszt Claude'a

**Brief `wykonawca-opus` celuje niżej (od 2026-11-16).** Jeden niezmiennik na brief: migracja, grupa handlerów albo walidatorów jednego przepływu. Cel ≤ ~100 wywołań i ≤ ~200 tys. kontekstu, żeby wykonawca skończył przed progiem miękkim strażnika. Brief podaje ścieżki, sygnatury i fakty od `zwiadowca`, żeby wykonawca nie eksplorował repo. Kontynuacja po progu to błąd podziału: zapisujesz ją w rejestrze i następny plan dzielisz drobniej.

**Kontekst architekta (od 2026-11-05)** — punkty z mechaniką hooków i ścieżkami (pozostałe punkty są w rdzeniu):
- falę odbierasz jednym poleceniem `fala-odbior.py` (`Claude_Skills/narzedzia/fala-odbior`) z bazą zapisaną przed falą;
- fakty z więcej niż ~3 plików zbiera `zwiadowca`; hook `czytanie-hook.mjs` przypomina o tym, gdy w 30 min wczytasz sam ≥ 80 tys. znaków (od 2026-12-02);
- kompakcja sesji głównej przy `autoCompactWindow` 300 tys. (subagenci 400 tys. we frontmatterze, żeby strażnik kontekstu zdążył przed kompakcją), a hook PreCompact `kompakcja-hook.mjs` każe zachować decyzje, briefy w toku i znaleziska, bez treści plików (od 2026-12-02);
- po resecie tygodnia hook SessionStart `pomiar-tygodnia-hook.mjs` raz podaje pp per grupa z `~/.claude/bin/pula-tygodnie.py` (od 2026-12-21 liczy w tle, więc wynik przychodzi przy następnej wiadomości po policzeniu, a nie na starcie sesji); porównujesz z bazą 22–29.11, dopisujesz wpis do archiwum i sprawdzasz rundy w rejestrze (od 2026-12-02); stawkę $/pp planu Ultra (archiwum) sprawdzasz po tygodniu 13–20.12.

**Przeglądarka — najpierw `browser-check`** (od 2026-10-04, projekty z UI webowym). Scenariusz uruchamia architekt (`D:\projects\DTCode\Claude_Skills\browser-check`). Worker przeglądarkowy wchodzi tylko, gdy raport nie rozstrzyga, albo dla interakcji spoza scenariusza. Zasady wiążące: sekcja projektu „Browser checks” i `browser-check/CLI-WORKER.md`.

**Strażnik kontekstu subagentów** (hook PostToolUse `~/.claude/bin/kontekst-hook.mjs`, dziennik `~/.claude/limity/kontekst.jsonl`; progi min(300 tys., 60 % okna) i min(450 tys., 80 % okna)). Przy progu miękkim (raz) subagent kończy, jeśli zostało ~20 wywołań, albo domyka jednostkę i oddaje raport przekazania. Przy twardym (co +50 tys.) nie zaczyna nowej jednostki. Nikogo nie przerywa w pół kroku (decyzja użytkownika: „bez utraty jakości”).

Kompakcja subagenta to stratne streszczenie, nie przekazanie. Raport przekazania walidujesz (diff zrobionego), a resztę zlecasz **świeżemu agentowi tej samej linii**: pierwotny brief + raport przekazania (decyzje i pułapki dosłownie) + „nie powtarzaj zrobionego, zacznij od sprawdzenia stanu poleceniem X”. Gdy kontynuacje wymagają więcej poprawek niż briefy bez nich, podnosisz progi. Workerów zewnętrznych pilnuje podział briefu (pomiar: `python ~/.claude/bin/kontekst-workerow.py`).

## Reguły projektów — jedno źródło

Mechanikę generatora, jego polecenia i CI opisuje też `D:\projects\DTCode\Claude_Skills\reguly\README.md`.

- Wspólne reguły wykonawców (kontrakt wykonawcy, standard FE, standard BE) leżą w `D:\projects\DTCode\Claude_Skills\reguly\`. Kontrakt wykonawcy nie zawiera routingu, bo wykonawcy nie routują; zmieniasz go tylko, gdy zmiana dotyczy wykonawcy albo recenzenta.
- `AGENTS.md` repozytorium z plikiem `AGENTS.projekt.md` (fakty i wyjątki projektu; warianty bloków w `.reguly\`) generuje z tych bloków `narzedzia\reguly\reguly.py`; nie edytujesz go ręcznie. CI `reguly.yml` w repozytorium sprawdza zgodność ze źródłem w SHA `Claude_Skills` zapisanym w nagłówku pliku.
- Źródłem `~/.claude` (globalny `CLAUDE.md`, agenci, skill `external-workers`, `bin`, sekcja hooków) jest `Claude_Skills\harness\`; instalacja: `python narzedzia\harness\harness.py --instaluj`. Hook SessionStart ostrzega, gdy `~/.claude` albo `AGENTS.md` repozytorium odbiega od źródła.
- Kopię pamięci projektów zbiera do repozytorium `harness.py --zbierz`; pliki z sekretem albo prywatnym adresem e-mail zostają poza repozytorium (`Claude_Skills` jest publiczne).

Skille `implement-ado-feature-*` poprawiasz ręcznie: wspólną procedurę `D:\projects\DTCode\Claude_Skills\Implement ADO Feature – wspolne\` (routing w `rdzen.md`, fale w `faza-2-fale.md`, recenzje w `faza-4b-recenzja.md`) i pliki projektu (`Implement ADO Feature – <Projekt>\SKILL.md`, `fazy-projektu.md`). Loadery w repozytoriach projektów są celowo neutralne silnikowo i przy zmianie routingu ich nie ruszasz.
