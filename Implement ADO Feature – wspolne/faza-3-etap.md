## Faza 3 — Implementacja etapu (linie wykonują, sesja główna waliduje)

Czytasz ten plik przed pierwszą walidacją etapu albo przed dowodem Buga, razem z sekcją «Faza 3» z `fazy-projektu.md`.

Implementację wykonują linie z Fazy 2 wg briefów — **sesja główna nie pisze
kodu** poza drobną korektą z Fazy 2 (krok 4b). Jej robota w tej fazie to walidacja dowodów raz na falę: diff,
`fala-odbior.py` (Faza 2, krok 3 — `npm run lint` / `npm test` /
`npm run build` albo `dotnet build` / `dotnet test` w jednym poleceniu),
zrzuty na ekranach odniesienia projektu (patrz Fakty projektu, «Ekrany
odniesienia»). Playwright MCP w sesji
architekta nie używasz (od 2026-11-05). Dowód
w przeglądarce dajesz sam narzędziem **`browser-check`**
(`D:\projects\DTCode\Claude_Skills\browser-check`, `README.md` i `FLOWS.md`):
FE i BE projektu (uruchomienie, porty i katalogi — patrz Fakty projektu,
«Porty lokalne» i «Repozytoria») uruchamiasz sam w tle — gdy nie wstają
lokalnie, zatrzymujesz się i zgłaszasz
brak dowodu. Potem `node browser-check.mjs
<bezwzględna ścieżka scenariusza> --out <katalog w scratchpadzie>`
z kluczem `TYPESAFE_API_KEY` ze zmiennych użytkownika, gdy scenariusz ma
`flows` (`[Environment]::GetEnvironmentVariable('TYPESAFE_API_KEY','User')`,
nigdy nie wypisywany).
Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 3».
Exit 0 nie dowodzi czystości: oglądasz PNG i czytasz
`consoleErrors`, `pageErrors`, `failedRequests` w `report.json`; PASS
z `passedWithoutActions` to wada scenariusza (asercje spełnione na starcie).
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
subagentowi Claude'a przy 300 tys. kontekstu domknąć bieżącą jednostkę
pracy i oddać raport przekazania, a przy 450 tys. nie zaczynać nowej.
Haiku 5.5 (`claude-haiku-5-5`) ma okno 1 mln tokenów i progi domyślne.
Taki raport walidujesz jak każdy wynik — diff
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

Gdy work item to **Bug**, najpierw porównaj zgłoszenie z obowiązującą
dokumentacją produktową.

- Dokument opisuje zachowanie, którego oczekuje zgłoszenie, a kod od niego
  odbiega. To błąd. Poprawka przywraca zachowanie opisane w dokumencie.
- Zgłoszenie żąda zachowania innego niż dokument albo nazywa błędem to,
  co dokument opisuje. To zmiana wymagania. **STOP przed czerwonym testem
  i łatką.** Zapytaj właściciela o decyzję i przytocz fragmenty zgłoszenia
  oraz dokumentu.
- Dokumentacja nie opisuje zachowania. Po potwierdzeniu błędu stosuj
  poniższą procedurę, a brak opisu wpisz do dziennika rozbieżności zgodnie
  z sekcją „Dokumentacja produktowa” w `rdzen.md`.

Jeśli zgłoszenie dotyczy błędu, obowiązuje poniższa kolejność.

1. **Najpierw test, który udowadnia błąd — osobny brief testowy.**
   Czerwony test Buga pisze zawsze nazwany agent `tester` (reguła 3).
   Recenzenta kwalifikujesz osobno wg Fazy 2. Gdy `tester` jest
   zablokowany, zgłaszasz brak warunku.
   Zautomatyzowany test (spec Vitest / test xunit; **nigdy test E2E
   Playwright w kodzie repo** — patrz Fakty projektu, «Testy E2E»; błąd widoczny
   tylko w przeglądarce → wyjątek niżej) odtwarzający
   dokładnie scenariusz ze zgłoszenia i asertujący **zachowanie poprawne**.
   Brief cytuje sekcję „Oczekiwane” ze zgłoszenia dosłownie, bez parafrazy
   (Bug #3893: „fokus bez zmian” w planie ukryło błąd, którego test nie złapał).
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

- Zasadę dwóch rąk (dowód i łatka u różnych wykonawców) opisuje `rdzen.md`, Faza 1, punkt o Bugu.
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
  (osobne `testData` albo sprzątnięcie). Zapisz wartości `actual` asercji
  z obu przebiegów do komentarza pieczętującego Buga (Faza 6, pkt 4).
- **Błąd czysto wizualny.** Worker przeglądarkowy otwiera tę samą trasę
  na `baseUrl` z briefu przed łatką i po niej. Ustawia rozmiar okna
  zgodnie z każdym viewportem z tabeli (Fakty projektu, «Ekrany odniesienia»).
  Używa przełącznika motywu w interfejsie aplikacji. Gdy na ekranie go brak,
  dodaje lub usuwa klasę motywu na elemencie wskazanym w tym samym wierszu
  tabeli. Po przeładowaniu w razie potrzeby ustawia motyw ponownie. Po
  przełączeniu motywu i po przeładowaniu czeka na przerysowanie, zanim
  odczyta styl. Porównuje wyliczony styl z oczekiwaną wartością tokenu
  przez `browser_evaluate` w MCP albo
  `--raw eval` w CLI. Zapisuje pary wartości i zrzutów BEFORE/AFTER osobno
  dla każdej kombinacji viewport × motyw. W BEFORE zapisuje też błędy
  konsoli do porównania. Łatka rusza po potwierdzeniu rozbieżności w BEFORE.
  W AFTER worker powtarza te same asercje, potwierdza
  zgodność stylu z tokenem w każdej kombinacji i sprawdza, czy w konsoli
  nie ma nowych błędów względem BEFORE.
- Część błędu, którą da się złapać testem jednostkowym, nadal dostaje
  czerwony test w repo.
