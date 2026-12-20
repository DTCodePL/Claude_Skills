# Gemini (Antigravity CLI `agy`) — mechanika wywołania

Rdzeń i tabela parametrów: `SKILL.md`. Pilot od 2026-09-23.

## Konta i modele

**Dwa konta Google AI Pro z osobnymi pulami (od 2026-12-02).**

- **Konto A** — `agy` natywnie na Windows: zapis, odczyt i MCP. Binarka
  `%LOCALAPPDATA%\agy\bin\agy.exe` (1.5.16). Modele z `agy models` (stan 2026-12-19):
  `gemini-4-neon-low…xhigh`, `gemini-4-carbon-low…high`, `gemini-helium-low…xhigh`,
  `gemini-4-hydrogen-low…xhigh`, `gemini-pro-orchestrator[-neon]`, Claude Opus i
  Sonnet 5.5 `low…high`. Gemini 3.x Flash, Gemini 3.1 Pro, Claude 4.6 i GPT-OSS 120B
  zniknęły z katalogu (2026-12-19); Argon wykreślony z dokumentacji 2026-11-25 na
  polecenie właściciela.
- **Konto B** — WSL, użytkownik `gemini2`: tylko odczyt, bez MCP, wyłącznie Gemini
  Helium (od 2026-12-19) i Gemini 4 Hydrogen (`agy models` jako `gemini2`:
  `gemini-helium-low…xhigh`, `gemini-4-hydrogen-low…xhigh`, bez Neona). Wróciło
  2026-12-02 (właściciel; adres dawnego konta C). Konto C utracone 2026-12-02.
  Binarka `agy` 1.5.22. Szczegóły niżej.
- Poza routingiem: Hydrogen (od 2026-12-19, zastąpiony przez Helium), Orchestrator oraz **Gemini 4 Carbon
  (poza routingiem od 2026-12-20; model jest w katalogu konta A)**. W routingu są
  Neon i Helium (reguły z globalnego `CLAUDE.md`; Helium `medium`, `high` i `xhigh` tylko do
  odczytu na B).
- **Recenzent dodatkowy feature'a high-stakes** (reguła 13): Gemini Helium `xhigh` na
  koncie B z `-Access read`; przy blokadzie B — Gemini 4 Neon `high` na koncie A.
- `-Access` ustala wyłącznie uprawnienia (mechanika wrappera); rolę i zadanie niesie
  brief. **`read`** (techniczny default wrappera): tylko odczyt (np. recenzja);
  **`write`**: tryb zapisu (wykonawca, od 2026-09-24; **nigdy briefy wysokiej
  stawki** — twarda bramka z globalnego `CLAUDE.md` i listy niezmienników projektu).

```powershell
& "$env:USERPROFILE\.claude\bin\worker-run.ps1" `
  -Engine gemini `
  -Title "Research PBI #1234 — wzorzec X" `
  -BriefFile C:\...\brief.md `
  -Repo D:\projects\DTCode\ZebraniFE `
  -Model gemini-helium-low
```

## Jak wrapper wywołuje `agy`

- Techniczny fallback modelu: **`gemini-helium-low`** (jest na obu kontach; bez znaczenia
  routingowego, routowany brief podaje wybór jawnie). Effort jest częścią
  identyfikatora modelu (`-low|-medium|-high|-xhigh`; Neon, Helium i Hydrogen mają
  `low`–`xhigh`, Carbon `low`–`high`); `-Effort` sprzeczny z sufiksem wrapper odrzuca przed startem. Model bez
  sufiksu przyjmuje `-Effort low|medium|high` (idzie jako `--effort`).
- Komenda: `agy -p= --input-format stream-json --output-format stream-json --model …
  --print-timeout <-TimeoutMinutes>m`, katalog roboczy = repo (to jest workspace
  `agy`; flagi `--cd` nie ma). Brief idzie przez stdin jako jedna linia NDJSON
  `{"event":"user","message":{"role":"user","content":[{"type":"text","text":…}]}}`.
  Samo `-p` bez wartości kończy się błędem („-p took "--model" as its prompt”), a
  inne kształty wejścia — „missing the "event" / "message" field”.
- `workerSessionId` = `conversation_id` z **ostatniego** zdarzenia `result` (z
  zapasem na pierwsze `init`): próba przerwana przez 503 emituje własne `init` z
  innym `conversation_id`, więc „pierwsze `init`” wskazywałoby nieudaną,
  zerotokenową próbę.
- Zużycie tokenów jest wyłącznie w końcowym zdarzeniu `result` (`input_tokens`,
  `output_tokens` z `thinking_tokens` w środku, osobno `cache_read_tokens`);
  `token-report.py` czyta je z logu wrappera.
- `-TimeoutMinutes` (domyślnie 30) steruje `--print-timeout`. `WORKER_RUN_AGY_EXE`
  podmienia binarkę (hak testowy; plik `.ps1` wrapper uruchamia przez `pwsh`), co
  pozwala testować ponowienia i puste tury bez zużywania limitu.
- Panel VS Code „Worker Board” pokazuje `gemini` od wersji 0.9.0 (tokeny z logu
  wrappera: suma kroków w trakcie, `result` na końcu).
- Start procesu ~25–30 s; sama tura od 2 s (jedno słowo) do ~45 s (research z trzema
  stronami).
- Rozmowy: `~/.gemini/antigravity-cli/brain/<id>/.system_generated/logs/transcript*.jsonl`
  (kroki bez zużycia) i `conversations/<id>.db`.

## Uprawnienia (konto A)

`~/.gemini/antigravity-cli/settings.json`, `permissions.allow`:
`read_file(D:\projects\DTCode)`, `read_url(*)` oraz (od 2026-09-24)
`mcp(angular/list_projects)`, `mcp(angular/get_best_practices)`,
`mcp(angular/search_documentation)` — recenzent widzi serwery MCP, a odrzucone
narzędzie zeruje całą turę. W trybie `read` każde narzędzie spoza listy jest
**automatycznie odrzucane** — zapis i powłoka nie przejdą. Składnia reguł
(z `builtin/skills/agy-customizations/SKILL.md`): `command(<prefiks>)`,
`read_file(<ścieżka>)`, `write_file(<ścieżka>)`, `mcp(<serwer>/<narzędzie>)` —
prefiksowa, więc `command(git diff)` przepuściłaby polecenie doklejone po `;`.
`agy` nie ma pliku ustawień na przebieg — tryb przełącza flaga.

## Wykonawca (`-Access write`, od 2026-09-24)

- **Nigdy brief wysokiej stawki** (sesja, płatności, PIN, migracje danych, naliczanie
  pieczątek i nagród, kody jednorazowe, limity prób) — twarda bramka z globalnego
  `CLAUDE.md` i listy niezmienników projektu.
- Wrapper dopisuje **`--dangerously-skip-permissions`** i ustawia dziecku
  `WORKER_RUN_ACCESS=write`. Gemini zapisuje pliki i uruchamia Node natywnie
  (`npx --no-install eslint`, `ng test --include`) — ma pętlę lint/test.
- **Hook strażnika `dtcode-guard`**: `~/.gemini/config/hooks.json` →
  `~/.gemini/config/hooks/dtcode-guard.ps1` (log `dtcode-guard.log` obok),
  `PreToolUse` na `run_command` i na narzędziach zapisu (`write_file|edit_file` —
  nazwy agy 1.4.x, pole `Path` — plus stare `write_to_file|replace_file_content|
  multi_replace_file_content|sed_file|notebook_edit`). Błąd hooka = `deny` (fail
  closed). Hook działa dla **każdego** procesu agy, także interaktywnego.
  - **`deny` wygrywa z `--dangerously-skip-permissions`** (zmierzone: `git commit
    --dry-run` zablokowany w trybie write).
  - Zawsze odrzuca: git zmieniający historię/stan (commit, push, reset, rebase,
    merge, cherry-pick, revert, tag, stash, clean, checkout, switch, restore, am,
    apply, worktree, remote, config, `branch -d/-D/-m/-M`); zmiany zależności
    (`npm i/install/ci/uninstall/update/publish/link`, `npx -y`, `yarn add/remove`,
    `pnpm add/remove/install`); rekursywne usuwanie (`rm -r`, `Remove-Item -Recurse`,
    `rd /s`, `rmdir /s`, `del /s`) — także doklejone po `;`/`&&`/`|` i w `cmd /c "…"`;
    zapis poza `D:\projects\DTCode\` i `%TEMP%` (własny katalog agy
    `~/.gemini/antigravity-cli/brain/<rozmowa>/scratch` też odrzuca, a agy przechodzi
    na inne miejsce).
  - Resztę zwraca jako `ask`: w trybie write przechodzi (flaga zatwierdza), w trybie
    read — auto-odmowa z ustawień.
- **Pułapka `hooks.json` na Windows:** komenda hooka idzie przez `cmd /c`, a
  cudzysłowy wokół ścieżki skryptu psują parsowanie — skrypt się nie uruchamia, polski
  komunikat błędu w złej stronie kodowej wywala agy błędem protobuf/UTF-8 i **pada
  cały przebieg** (exit 3). Ścieżka bez spacji, bez cudzysłowów.
- **Nazwy narzędzi dla hooka bierz z `tool_name` w zdarzeniach `step_update` (log
  przebiegu) albo z dziennika strażnika — nie z listy `tools` w zdarzeniu `init`.**
  Od agy 1.4.x `init` podaje nazwy wyświetlane (`view_file`, `write_to_file`,
  `replace_file_content`, `read_url_content`), a model, transkrypt, uprawnienia i hook
  widzą wewnętrzne (`read_file`, `write_file`, `edit_file`, `read_url`; `run_command`
  bez zmian, pole `CommandLine`). `list_dir`, `grep_search` i `find_by_name` z `init`
  nie są dostępne dla modelu — katalogi agent listuje powłoką. **Po każdej
  aktualizacji agy:** sonda zapisu/edycji w DTCode (przechodzi) i poza nim (odmowa w
  `dtcode-guard.log`); ostatnio sprawdzone 2026-11-02 na agy 1.4.12 przez wrapper z
  `-Access write`.
- **MCP** i narzędzia: `mcp.md`.
- Recenzja diffu Gemini przez Muse z `-Access read` — `muse.md` (wyłącznie gdy per
  brief tak wybrano).
- Szablon wykonawcy: `szablony\wykonawca-gemini.md`.

### Skille Gemini i dowiązania

Skille leżą w `~/.gemini/config/skills/` jako dowiązania (junction) do źródeł Claude'a
— ten sam zestaw co u Muse. Dowiązania do wtyczek niosą wersję w ścieżce (np.
`figma\2.2.211`, `superpowers\7.0.2`, `frontend-design\1.1.1`) i **zrywają się po
aktualizacji wtyczki**. Naprawę robi architekt: ponownie tworzy junction na nową
wersję.

Stan sprawdzony 2026-12-20: dowiązania `figma-*`, `frontend-design`,
`systematic-debugging`, `verification-before-completion`, `dtcode-design`,
`zebrani-design` i `tachoping-design` wskazują istniejące katalogi z `SKILL.md`;
dowiązania `ustawozerca-design` nie ma w katalogu.

### `AGENTS.md` w Antigravity (sonda 2026-12-20, `agy` 1.5.16, konto A, bez wywołań narzędzi)

- `agy` **sam wczytuje** `AGENTS.md` workspace'u jako regułę użytkownika (`<user_rules>`,
  blok `<RULE[…\AGENTS.md]>`) i **ucina ją po ok. 24 000 B** (znacznik `<truncated
  19971 bytes>` przy pliku 43 880 B).
- Wniosek dla briefów: **brief Gemini nadal każe przeczytać cały `AGENTS.md`
  ścieżką bezwzględną** (albo wkleja potrzebne sekcje), bo automatycznie wczytany
  początek jest ucięty.
- **Niesprawdzone:** konto B (`agy` 1.5.22) nie było sondowane; nie zakładaj, że
  zachowuje się tak samo.

## Pułapki

- **Odrzucone narzędzie kończy turę pustą odpowiedzią przy exit 0** (`"response":""`
  + `denied_actions`) — agent się nie ratuje. Wrapper oznacza taki przebieg `failed` z
  `exitCode` 3; w briefie zakazuj wprost poleceń powłoki i zapisu (przy `read`).
- **Ścieżki względne nie działają**: `view_file` odrzuca `src/app/…` („must be an
  absolute path”), a agent potrafi potem krążyć ponad 10 min. Każda ścieżka w briefie
  — bezwzględna (`D:\projects\DTCode\ZebraniFE\src\…`).
- **503 „Eligibility check failed: UNAVAILABLE”.** Każdy proces `agy` przed wysłaniem
  promptu sprawdza uprawnienia konta przez `v1internal:loadCodeAssist` na
  `daily-cloudcode-pa.googleapis.com` (tier, onboarding, projekt, region); gdy
  werdykt nie przyjdzie w 60 s, CLI woła go ponownie, dostaje 503 i **nie wysyła
  promptu** — zero tokenów, exit 1, ~65–75 s straty. To przejściowa niedostępność
  usługi kont Google, **nie** limit (wyczerpanie puli to `429 RESOURCE_EXHAUSTED`) i
  nie współbieżność. Nie ma udokumentowanego ustawienia czasu werdyktu ani ponowień
  kontroli. **Nie ruszać:** `CLOUD_CODE_URL` (tylko zgłoszenia społeczności, w issue
  #1016 dał 429), klucza `GEMINI_API_KEY` (inna ścieżka, bez puli AI Pro).
  - Obsługa: wrapper ponawia cały proces wyłącznie przy tej sekwencji z
    `num_turns = 0` (prompt nie poszedł, więc ponowienie nie powtarza skutków) — do 3
    prób, po 20 s i 40 s plus losowe 0–9 s, w jednym rekordzie i jednym logu.
  - Po trzeciej porażce architekt ponownie kwalifikuje kandydatów per brief wg reguł
    routingu (bez automatycznej trasy na Sola).
  - W przerwie między ponowieniami rekord wskazuje PID samego wrappera — inaczej panel
    uznałby przebieg za przerwany (`Stale`) i dopuścił do sprzątania.
  - Na przyszłość: jeden długo żyjący proces `stream-json` (kilka briefów po kolei)
    robi kontrolę raz; `usage` w kolejnych `result` jest wtedy skumulowane.
- **Pula AI Pro:** dwie grupy, „Gemini Models” oraz „Claude and GPT models”, każda z
  oknem 5 h i tygodniem. Zużycie jest proporcjonalne do kosztu tokenów (token Helium
  kosztuje połowę Neona); wszystkie modele Gemini biorą z tej samej puli konta
  (właściciel, 2026-11-01 i 2026-11-24), a konta A i B mają pule osobne. Odczytu
  zapasu bez interfejsu nie ma: `agy -p="/quota"` w trybie headless nie działa
  (sprawdzone 2026-11-01). Sygnał dają tylko komunikaty wrappera i `[pule]`.

## Konto B — WSL (`-GeminiHost wsl`) i blokady 429

**Wszystko, co umie B, idzie najpierw na B**, żeby pula A została na zapis, Figmę i
MCP — to mechanizm wrappera, nie pamięć architekta:

- **Domyślne konto:** bez `-GeminiHost` wrapper bierze `wsl` (B) dla `-Access read` i
  `windows` (A) dla `-Access write`.
- **Modele tylko-A:** prefiksy `gemini-4-neon-`, `gemini-4-carbon-`,
  `gemini-pro-orchestrator`, `claude-opus-5-5-`, `claude-sonnet-5-5-` (lista
  `$GeminiOnlyAModelPrefixes`; prefiks Carbona zostaje w niej jako fakt kodu, model
  jest poza routingiem) bez `-GeminiHost` idą na A także przy odczycie, bez
  `-GeminiPowod`; jawne `-GeminiHost wsl` z takim modelem wrapper odrzuca. Recenzja
  Neonem idzie więc na A bez dodatkowych parametrów. Gdy B dostanie Neona albo inny
  model (sprawdzasz `agy models` jako `gemini2`), skracasz listę ręcznie.
- **Odczyt na A tylko z powodem:** `-GeminiHost windows -Access read` modelem, który
  ma też B, wymaga `-GeminiPowod "<powód>"` (min. 10 znaków; pole rekordu
  `geminiPowod`). Dopuszczalne powody: B `zablokowane`, 3 × 503 na B, brief wymaga MCP
  (Playwright, ADO, QA Sphere, Angular, Figma) albo pliku spoza `D:\projects\DTCode`,
  którego nie da się skopiować do `_robocze`. Koszt ani wygoda nie są powodem.
- **Blokady 429:** po każdym przebiegu wrapper zapisuje stan konta w
  `~/.claude/limity/gemini-konta.json` (sekcje `windows` i `wsl`): 429 „Individual
  quota reached … Resets in 9h29m48s” → `blockedUntil`; udany przebieg → `lastOkAt` i
  wyczyszczona blokada. Hook dopisuje do `[pule]` segment `Gemini: A …, B …` (moduł
  `limity-gemini.mjs`). Przed startem wrapper odmawia konta z `blockedUntil` w
  przyszłości (także `-DryRun`) i podaje gotowe polecenie dla drugiego konta.
  Nieaktualną blokadę usuwasz ręcznie z pliku.
- **Wrapper nigdy nie przełącza kont sam** — żadnej rotacji ani ponowienia na drugim
  koncie po 429 (za rotację Google blokował konta); zmiana konta to nowe wywołanie
  architekta z powodem w rekordzie. A i B to **jedna rodzina**: B nie recenzuje pracy
  A.
- **Próba CA:** Claude przez `agy` (tylko A) liczy się w puli „Claude and GPT”, ale
  429 zapisuje się dla całego konta A. Po takim 429 sprawdzasz w logu model i — jeśli
  Claude — usuwasz `blockedUntil` sekcji `windows`.
- **Izolacja.** Dystrybucja `Ubuntu`, użytkownik `gemini2` bez hasła i `sudo`, katalog
  domowy `700`. Binarka `/home/gemini2/.local/bin/agy` (1.5.22 z instalatora
  `antigravity.google/cli/install.sh`, aktualizuje się sama). Token w
  `~gemini2/.gemini/antigravity-cli/antigravity-oauth-token` (`600`); na Windows `agy`
  trzyma token A w Menedżerze poświadczeń, jednym na użytkownika, dlatego drugie konto
  musi żyć w WSL.
- **Uprawnienia** `~gemini2/.gemini/antigravity-cli/settings.json`:
  `read_file(/mnt/d/projects/DTCode)`, `read_url(*)`, zaufane katalogi repo, bez MCP.
  Strażnik `~gemini2/.gemini/config/hooks.json` (matcher `.*`) → `dtcode-guard-ro.sh`:
  lista dozwolonych narzędzi odczytu (`ask`, decydują uprawnienia), każde inne `deny`,
  błąd parsowania `deny`. Dziennik:
  `~gemini2/.gemini/config/hooks/dtcode-guard-ro.log`. Źródła plików konfiguracji:
  `~/.claude/kopie/2026-12-02/gemini2/`.
- **Brak WWW na B (2026-12-16; research: patrz niżej).** Mimo `read_url(*)` w
  uprawnieniach model w trybie bez okna nie dostaje narzędzia do pobierania stron, a
  `search_web` jest odrzucane (pusta tura, exit 3, albo STOP z raportem).
- **Wrapper:** `wsl.exe -d Ubuntu -u gemini2 --cd /mnt/d/projects/DTCode/<repo> -e
  /home/gemini2/.local/bin/agy -p= …` — `-e`, nie `--` (powłoka Linuksa rozwija `$`).
  Odmowy przed startem: `-Access write`, `--dangerously-skip-permissions` w Passthru,
  `-Repo` spoza `D:\projects\DTCode`, nieprzetłumaczalna ścieżka w briefie, blokada
  429. Testy: `worker-run-gemini-host.tests.ps1` (hak `WORKER_RUN_GEMINI_WSL_EXE`).
- **Brief** ma zwykłe ścieżki Windows; wrapper tłumaczy `D:\projects\DTCode…` na
  `/mnt/d/projects/DTCode/…` w tekście wysłanym do `agy` (pole `geminiPathsTranslated`),
  bloki ogrodzone zostawia. Każdą ścieżkę bezwzględną dawaj w backtickach, jedną na
  pozycję listy — tekst w nawiasie za ścieżką wrapper bierze za jej ciąg dalszy i
  odmawia. Na B model nie ma listowania ani grepa: brief podaje dokładne ścieżki
  plików. Materiał spoza `D:\projects\DTCode` kopiujesz do `_robocze`. Bez MCP i bez
  pętli testów.
- **Logowanie od nowa:** w PowerShell `wsl -d Ubuntu -u gemini2 --cd ~`, potem `agy`;
  adres otwórz w **oknie prywatnym** i zaloguj się kontem B — w zwykłym oknie Google
  podsuwa konto A. Sprawdzenie: `applyAuthResult: email=…` w
  `~gemini2/.gemini/antigravity-cli/log/cli-*.log` nie może wskazywać konta A.
  Wylogowanie = usunięcie pliku tokenu.
- **Z Git Bash:** `MSYS_NO_PATHCONV=1 wsl.exe … -e bash …`; pliki w katalogu `gemini2`
  zmieniasz jako root skryptem z pliku.

### Research na koncie B (bez WWW)

B nie ma WWW. **Strony pobiera Claude** (właściciel, 2026-12-17) do
`D:\projects\DTCode\_robocze\<zadanie>\` jako tekst, a worker na B czyta te pliki.

1. Claude pobiera strony (np. `WebFetch`) i zapisuje każdą jako osobny plik tekstowy.
2. Brief podaje **dokładne ścieżki** tych plików i **adres oryginału** przy każdym, do
   cytowania w odpowiedzi.
3. Worker nie otwiera adresów, tylko pliki; twierdzenia cytuje z adresem oryginału.
4. Szablon: `szablony\research-gemini-b.md`. Dla konta A (które ma WWW) jest
   `szablony\recenzja-research-gemini-a.md`.
