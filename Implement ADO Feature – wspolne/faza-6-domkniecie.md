## Faza 6 — Domknięcie po potwierdzeniu

Czytasz ten plik po potwierdzeniu właściciela, razem z sekcją «Faza 6» z `fazy-projektu.md`.

Wykonaj w tej kolejności:

1. **Commit i push** na `main`. Umieść numer work itemu ADO (PBI albo Bug)
   w nazwie gałęzi i w komunikacie commita. Dokumentację produktową commitujesz
   i pushujesz w tym samym kroku w repo `Dokumentacja` — nigdy „później”;
   `git add` tylko pliki dokumentacji z dziennika i z Fazy 4c (w tym repo
   też bywa cudza praca w toku). Przed commitem dziennik rozbieżności ma
   wyłącznie wpisy `zamknięty`.
   Do commita wchodzą jawnie także pliki wersji z procedury SemVer:
   `version.json` oraz manifesty zmienionych repo (FE: `package.json`
   i `package-lock.json`; BE: plik `.csproj` (patrz Fakty projektu,
   «Repozytoria») — jak reszta plików zadania.
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
   `git add` **jawnie, tylko pliki z briefów
   tego zadania** — w drzewie bywa cudza praca w toku z równoległej sesji,
   nigdy `git add -A`.
   **Wdrożenie na PRE po pushu jest wyłącznie ręczne.** Za zgodą właściciela
   uruchamiasz `.github\workflows\deploy-preprod.yml` przez
   `workflow_dispatch` w każdym zmienionym repo kodu (patrz Fakty projektu,
   «Repozytoria»). Czekasz na przebiegi i sprawdzasz wersję na żywo (pkt 5).
   Sam push niczego nie wdraża.
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
2. **Statusy tasków deweloperskich** PBI (FE/BE/DB itd. — nie taski testerskie,
   te zostają otwarte, zwykle już przypisane do testera):
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
   `Done` dla zrobionych (z `In Progress` ustawionego w Fazie 1b),
   `Rejected` z komentarzem uzasadniającym dla pominiętych (zwykle już
   ustawione w Fazie 1b — tu tylko te, które wypadły z zakresu później).
   - **Task „Figma” zamykaj tylko wtedy, gdy makiety rzeczywiście istnieją
     — i sprawdź to, zanim ustawisz `Done`.** Dowodem jest makieta w pliku
     Figma, nie opis taska ani link w PBI:
     pobierz metadane wskazanych
     node-id (`mcp__claude_ai_Figma__get_metadata`, ew. `get_screenshot`)
     i potwierdź, że każda kompozycja wymieniona w opisie taska (strony,
     zestawy komponentów, warianty ekranów projektu (patrz Fakty projektu,
     «Figma») itp.) faktycznie tam jest. Makiety z Fazy 1 zwykle już to spełniają —
     wtedy Figma idzie do `Done` w tym samym batchu co FE/BE/DB. Jeśli
     opis obiecuje więcej, niż plik zawiera, task zostaje otwarty, a w
     komentarzu wpisz, czego brakuje. PBI bez warstwy UI → `Rejected`
     z uzasadnieniem, jak każdy inny nieadekwatny task.
     Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
   - **Gdy work item to Bug**, sub-taski to `Fix` i `Retest` (patrz skill ADO
     projektu — Fakty projektu, «Skille i loadery»): `Fix` → `Done`, `Retest`
     zostaje otwarty dla testera.
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
3. **Przypadki testowe w QA Sphere — skill `qasphere-test-generator`, po
   pushu, przed przekazaniem testerowi** (decyzja właściciela 2026-10-13).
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
     bramie; linki do makiet z planu, wyłącznie jako `links`; adres PRE,
     wymagana rola i sposób uzyskania dostępu; znane defekty i świadome
     pominięcia; zakres przeglądu (id i ścieżki folderów) i zmiany
     zachowania z dziennika rozbieżności, które mogą unieważnić istniejące
     przypadki. Dla Buga:
     przypadek regresji z krokami odtworzenia z planu, opisujący poprawne
     zachowanie, oraz werdykty dla przypadków, których dotyczy łatka.
     Hasła kont demo PRE z plików seed (np. `*.demo@zebrani.pl`) wolno wpisywać w przypadkach QA Sphere, briefach i raportach — decyzja właściciela 2026-12-20: to tylko środowisko demo, UX ponad bezpieczeństwo. Hasła innych kont, tokeny i klucze — nigdy.
     Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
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
4. **Komentarz pieczętujący Buga — obowiązkowy, przed zmianą stanu.** Po
   naprawieniu buga dodaj do work itemu Buga (`wit_work_item_comment_write`)
   komentarz z **nazwą i lokalizacją testu, który go pieczętuje**, w stałym
   układzie:
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
   - **Test pieczętujący:** `<ścieżka pliku od korzenia repo>` ›
     `<describe/klasa>` › `<nazwa testu>` (repo FE / BE projektu — patrz Fakty
     projektu, «Repozytoria»);
   - **Przed łatką:** czerwony — wklej komunikat asercji z przebiegu na
     kodzie bez poprawki;
   - **Po łatce:** zielony, test bez zmian; wynik całego pakietu
     (`npm test` / `dotnet test` — liczby);
   - **Commit:** hash, nazwa gałęzi i komunikat z `(Bug #<numer>)`.

   Bez tego komentarza nie przechodzisz do pkt 5 — tester ma wiedzieć, co
   dokładnie chroni tę naprawę i gdzie to znaleźć, bez czytania diffu. Jeśli
   zaszedł wyjątek przeglądarkowy z Fazy 3, komentarz mówi to wprost
   i zamiast testu podaje kroki odtworzenia oraz dowód BEFORE i AFTER
   zgodny z Fazą 3. Dla błędu interaktywnego podaj nazwę scenariusza,
   SHA-256, statusy i spisane wartości `actual` z BEFORE (`FAIL`) oraz
   AFTER (`PASS`). Dla błędu wizualnego podaj asercje i wartości stylu.
   Dołącz zrzuty BEFORE/AFTER, wskaż autora dowodu i autora łatki oraz podaj
   wynik całego pakietu (`npm test` / `dotnet test` — liczby) i hash commita.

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
   - Odczyt: endpointy wersji PRE projektu (patrz Fakty projektu, «Środowiska
   i PRE»).
   - Warunek rozpoczęcia retestu: live zawiera commit funkcji/fix po obu wymaganych stronach; numer i commit porównane do komentarza; FE w otwartej karcie może być starszy niż aktualny endpoint — odświeżyć i sprawdzić wersję ZAŁADOWANEGO FE.
   Przypadki testowe QA Sphere (projekt <klucz projektu>, folder "<ścieżka od korzenia projektu>"): nowe <seq, …>; zaktualizowane <seq, …>; wycofane — oznaczone [Removed], nie wykonywać <seq, …>; https://dtcode.eu1.qasphere.com/project/<klucz projektu>/tcase/<seq> — albo "brak — <powód pominięcia lub blokady>".
   ```
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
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

6. **Stan PBI / Buga → "Ready for tests".** Przed zapisem zweryfikuj dokładną
   nazwę stanu dla typu work itemu (`Task`, `Product Backlog Item` i `Bug`
   mogą się różnić) przez `mcp__azure-devops__wit_work_item`
   `action: get_type`, żeby nie trafić błędem API na literówkę w nazwie stanu.
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
7. **Przypisanie PBI / Buga** (`System.AssignedTo`). Przypisz PBI albo Bug
   przez `System.AssignedTo` zgodnie z wierszem «Tester» w Faktach projektu;
   wyjątek projektowy z pkt 2 stosujesz, jeżeli dotyczy.
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 6».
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
   Jeśli zestaw QA Sphere jest niedokończony (Krok 7 skilla), oznacz jego
   katalog plikiem `.zachowaj` przed sprzątaniem i podaj ścieżkę w komunikacie.
   Przed wysłaniem komunikatu architekt usuwa wyłącznie katalogi `_robocze`
   wymienione w `~/.claude/worker-status/tasks/<numer>-robocze.md`
   (sekcja „Pliki pracy” w `rdzen.md`). Używa zapisanych pełnych ścieżek,
   bez wzorców, i pomija katalogi z plikiem `.zachowaj`. Po sprzątaniu usuwa
   sam plik ewidencji.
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
