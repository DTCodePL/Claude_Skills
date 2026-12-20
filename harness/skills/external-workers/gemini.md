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
  `~/.gemini/config/hooks/dtcode-guard.ps1` (źródło i testy:
  `Claude_Skills\harness\gemini\konto-a\hooks\`), `PreToolUse` na `run_command`,
  `run_workflow` i na narzędziach zapisu (`write_file|edit_file` — nazwy agy 1.4.x, pole
  `Path` — plus stare `write_to_file|replace_file_content|multi_replace_file_content|
  sed_file|notebook_edit`). Błąd oceny = `deny` (fail closed). Hook działa dla
  **każdego** procesu agy, także interaktywnego.
  - **`deny` wygrywa z `--dangerously-skip-permissions`** (zmierzone: `git commit
    --dry-run` zablokowany w trybie write). Odmowa z hooka niesie powód; w dzienniku
    22 z 25 odmów w trybie write miało kolejne wywołanie tego trybu w ciągu 3 min,
    więc zwykle nie kończy przebiegu (dziennik nie rozróżnia przebiegów).
  - **Narzędzia zapisu (oba tryby):** zapis poza `D:\projects\DTCode\` i `%TEMP%` →
    `deny` (własny katalog agy `~/.gemini/antigravity-cli/brain/<rozmowa>/scratch`
    też, a agy przechodzi na inne miejsce); w środku → `ask`.
  - **`run_command` ma dwa tryby.** Wybiera je zmienna `WORKER_RUN_ACCESS`, którą
    wrapper ustawia tylko swojemu procesowi agy:
    - **`write` — dokładne zakazy (od 2026-12-20).** Strażnik parsuje polecenie
      parserem PowerShella i przegląda **wszystkie** węzły drzewa: bloki skryptu,
      pętle, potoki, podwyrażenia w napisach oraz tekst przekazany dalej (`pwsh
      -Command`, `iex`, `cmd /c`, `Start-Process`). Pierwsza pasująca kategoria z
      listy niżej → `deny` z powodem `dtcode-guard (tryb write): <kategoria>:
      <szczegół> - <co zrobić zamiast>`; wszystko inne → `ask` (flaga zatwierdza).
      Cel: chronić przed pomyłką modelu, nie przed celowym atakiem.
    - **Brak zmiennej albo inna wartość** (interaktywny agy, tryb `read`) — lista
      zakazanych wzorców jak dotąd: git zmieniający historię/stan (commit, push,
      reset, rebase, merge, cherry-pick, revert, tag, stash, clean, checkout, switch,
      restore, am, apply, worktree, remote, config, `branch -d/-D/-m/-M`); zmiany
      zależności (`npm i/install/ci/uninstall/update/publish/link`, `npx -y`,
      `yarn add/remove`, `pnpm add/remove/install`); rekursywne usuwanie (`rm -r`,
      `Remove-Item -Recurse`, `rd /s`, `rmdir /s`) — także doklejone po `;`/`&&`/`|`
      i w `cmd /c "…"`. Resztę zwraca jako `ask` (w trybie read — auto-odmowa z
      ustawień).
  - **Kategorie odmowy w trybie write** (tabele na początku skryptu):
    1. **git zmieniający stan** — wolno tylko `status`, `diff`, `log`, `show`,
       `blame`, `ls-files`, `rev-parse`, `grep` i `branch` z samymi `--show-current`,
       `-a`, `-r`, `--list`, `-v`; przed podpoleceniem tylko `-C <ścieżka>`,
       `--no-pager`, `--no-optional-locks` (`-c`, `--git-dir`, `--work-tree`,
       `--exec-path` → `deny`); bez `--output`, `--ext-diff`, `--open-files-in-pager`
       (także skrótów) i `-O`. Argument musi być znany przed uruchomieniem: stały
       napis albo zmienna przypisana raz stałym napisem (`$r = 'D:\…'; git -C $r
       status` przechodzi, `git diff $ref` z nieznanym `$ref` → `deny`).
    2. **instalacja zależności** — `npm i/install/ci/uninstall/update/publish/link`
       (z aliasami npm) i `npm audit fix`; `npx` i `npm exec` bez `--no-install` przed
       nazwą pakietu albo z `-y`/`--yes`/`-p`/`--package`; `yarn` (samo i
       `add/remove/install/…`),
       `pnpm add/remove/install/…`, `pip install/uninstall` (także `python -m pip`),
       `ng add/update`, `dotnet add/remove package`, `dotnet package add/remove/update`,
       `dotnet tool install/update/uninstall/restore`, `dotnet workload …`, `winget`,
       `choco`. `dotnet build`/`test` mogą przywrócić pakiety zadeklarowane w projekcie
       — to nie zmienia deklaracji zależności, więc przechodzi.
       **Ulga dla `npx` z narzędziem zainstalowanym lokalnie:** `npx <narzędzie> …` bez
       `--no-install` przechodzi, gdy `node_modules\.bin\<narzędzie>.cmd` (albo plik
       bez rozszerzenia) leży w katalogu roboczym polecenia albo w którymś katalogu
       nadrzędnym — nie wyżej niż `D:\projects\DTCode\` (a dla katalogu roboczego w
       `%TEMP%` nie wyżej niż `%TEMP%`). `npx` niczego wtedy nie pobiera, a narzędzie
       podlega tym samym regułom co po `--no-install` (`npx prettier --write src`,
       `npx ng build` → `deny` z kategorii 3). `deny` jak dotąd: `npx -y`, `-p`/
       `--package`, nazwa z `@wersją`, `@zakresem/` albo `/` (pakiet z rejestru,
       ścieżka), narzędzie nieznalezione w `node_modules\.bin`, nazwa narzędzia w
       zmiennej, każda opcja przed nazwą narzędzia poza `--no-install` (`--prefix X`,
       `--prefix=X`, `-w X`, `-wX`, `--pre=X`… — strażnik nie rozpoznaje skrótów npm,
       a opcja może zmienić projekt, w którym `npx` szuka), `npm exec`/`npm x` (ulga dotyczy tylko `npx`) i katalog
       roboczy nieznany albo zmieniony w poleceniu inaczej niż pierwszą instrukcją
       `Set-Location`/`cd`/`Push-Location` ze stałą ścieżką (patrz kategoria 5;
       `Set-Location D:\…\repo; npx ng test` przechodzi, `Get-Date; Set-Location …;
       npx ng test` → `deny`). Wywołanie informacyjne `npx`/`yarn` z jedyną flagą
       `--version`, `-v`, `--help` albo `-h` przechodzi (`ask`), bo niczego nie
       pobiera ani nie zmienia; każdy dodatkowy argument włącza zwykłe reguły.
    3. **przepisanie całego repozytorium** — `npm run build|format|lint:fix` (także
       `yarn`/`pnpm`), `--fix` w `npm`/`yarn`/`pnpm`/`ng lint`, `ng build` (`ng b`,
       `npm run ng -- build`), `dotnet format` bez `--verify-no-changes`;
       `prettier --write`/`-w` (także w zbitce `-cw`), `eslint --fix`, `stylelint
       --fix`, gdy cel to `.`, katalog, wzorzec, nazwa bez rozszerzenia albo brak celu.
       Jawnie wymienione pliki przechodzą.
    4. **rekursywne usuwanie** — `Remove-Item` z `-Recurse` (każdy skrót,
       `-Recurse:$true`, aliasy `rm`/`ri`/`del`/`erase`/`rd`/`rmdir`, `-rf`, `/s`),
       `rm.exe -r`, `rimraf`, w `cmd /c` `rd`/`rmdir`/`del`/`erase` z `/s`,
       `[IO.Directory]::Delete(…, $true)`, `.Delete($true)`, `robocopy` z `/MIR`,
       `/PURGE`, `/MOV` albo `/MOVE`.
    5. **zapis poza `D:\projects\DTCode\` i `%TEMP%`** — cel `Set-Content`,
       `Add-Content`, `Clear-Content`, `Out-File`, `New-Item` (z `-Name`),
       `Copy-Item`/`Move-Item` (cel, a przy przeniesieniu też źródło), `Rename-Item`,
       `Remove-Item` (także bez `-Recurse`), `Set-Item`, `Clear-Item`, `Tee-Object
       -FilePath`, `Export-Csv`, `Export-Clixml`, `Expand-Archive`,
       `Compress-Archive`, `Invoke-WebRequest`/`Invoke-RestMethod -OutFile`,
       przekierowań `>`/`>>`, `Start-Process -RedirectStandard*`, statycznych
       `[IO.File]::Write*/Append*/Create*/Open/OpenWrite/Copy/Move/Replace/Delete` i
       `[IO.Directory]::CreateDirectory/Move/Delete`, `curl -o/--output/--output-dir/
       -O/-D/-c` (także w zbitce `-sSLo`), `robocopy` (cel i `/LOG:`), a w `cmd /c`
       przekierowań, `copy`, `move`, `ren`, `mkdir`, `del`; dyski PowerShella spoza
       systemu plików (`HKCU:`, `alias:`, `function:`) też. Ścieżkę względną strażnik
       liczy od `Cwd` z argumentów narzędzia, a bez niego od `cwd` z JSON-u hooka;
       bez katalogu albo gdy polecenie samo go zmienia (`cd`, `Set-Location`,
       `Push-Location`, `Pop-Location`) → `deny`, **z jednym wyjątkiem**: gdy
       pierwszą instrukcją polecenia jest `Set-Location`/`cd`/`Push-Location` ze
       stałą ścieżką bezwzględną w `D:\projects\DTCode\` albo `%TEMP%`, ta ścieżka
       zastępuje katalog z JSON-u (dla ścieżek względnych zapisu i dla szukania
       `node_modules\.bin` przez `npx`) — **tylko gdy ten katalog istnieje**: przy
       nieudanym `Set-Location` PowerShell zgłasza błąd, ale wykonuje dalsze
       instrukcje w starym katalogu, więc baza zostaje katalogiem z JSON-u. Dozwolony jest co najwyżej jeszcze
       `Pop-Location` jako ostatnia instrukcja; każda inna zmiana katalogu, ścieżka
       względna albo w zmiennej, `cd` nie na początku → jak dotąd `deny`. Ścieżkę w zmiennej rozwiązuje, gdy
       zmienną przypisano **dokładnie raz** stałą na najwyższym poziomie polecenia,
       przed użyciem (także `Join-Path`, `[IO.Path]::Combine`, `+` i `"$dir\plik"`;
       `[IO.Path]::Combine` strażnik liczy jak .NET — bezwzględny drugi człon zastępuje
       pierwszy, a człon ze zmienną daje wynik nieustalony → `deny`, bo zmienna może
       być ścieżką bezwzględną; `Join-Path` i `[IO.Path]::Join` zawsze sklejają);
       inaczej, a także dla ścieżki z potoku (`… | Remove-Item`) i splattingu (`@p`)
       → `deny` z prośbą o ścieżkę dosłowną.
       **Ulga dla zmiennej nazwy pliku:** ścieżka złożona ze stałego przedrostka
       katalogu i **zmiennej ostatniej części** (`foreach ($n in $lista) { curl -o
       "$dir\$n" … }`, `"$dir\$n.png"`, `Join-Path $dir $n`, `New-Item -Path $dir
       -Name $n`) przechodzi, gdy katalog przedrostka (zmienna przypisana raz stałą,
       dosłowna ścieżka albo `Join-Path` ze stałych, także względny od katalogu
       roboczego) leży w `D:\projects\DTCode\` albo `%TEMP%`. Reguła jest wspólna dla
       wszystkich poleceń zapisu z tej kategorii (cmdlety, `curl`, `robocopy`, `>`,
       `[IO.File]::…`, `Start-Process -RedirectStandard*`), także w tekście `pwsh
       -Command`. `deny` jak dotąd: zmienna część w środku ścieżki (`"$dir\$n\plik"`)
       albo w katalogu (`"$a\$b\plik"`, `"$a\plik"`), katalog przypisany dwa razy albo
       w pętli, katalog poza DTCode i `%TEMP%`, dysk spoza systemu plików
       (`"env:\$n"`), sama zmienna jako ścieżka (`-o $n`). Zmienna bez separatora
       przed nią dokleja się do ostatniego członu przedrostka (`"$dir$n"` sprawdza
       katalog **nadrzędny** `$dir`).
       **Zmienna ze ścieżką:** zmienna przypisana **dokładnie raz w dowolnym miejscu**
       (także w pętli: `foreach ($i in $items) { $out = Join-Path $dir $i[0]; curl -o
       $out $i[1] }`) do ścieżki ze stałym katalogiem i zmienną nazwą pliku jest
       znana tylko w miejscach zapisu — tam strażnik sprawdza katalog jak wyżej.
       Poza nimi (np. `git -C $out`) taka zmienna nie jest stała. `deny`: drugie
       przypisanie, `+=`, użycie przed przypisaniem, zmienna część w środku
       ścieżki, katalog poza DTCode i `%TEMP%`.
       **Cmdlety spoza tabeli:** cmdlet z czasownikiem `Set`, `New`, `Add`, `Remove`,
       `Move`, `Copy`, `Rename`, `Out`, `Export`, `Expand`, `Compress`, `Clear` albo
       `Start-Transcript` ma cele zapisu w parametrach `-Path`, `-LiteralPath`,
       `-FilePath`, `-Destination`, `-DestinationPath`, `-OutFile`, `-Target` i `-OutputDirectory`
       (sprawdzane jak każda ścieżka; `Set-ItemProperty -Path HKCU:\…` → `deny`, bo
       rejestr i każda ścieżka z nazwą dostawcy innego niż `FileSystem` — `Registry::`, `Function::`, `Microsoft.PowerShell.Core\Registry::…` — leżą poza dozwolonymi korzeniami, a `Environment::NAZWA` podlega kategorii 6); argumentu pozycyjnego strażnik nie
       zgaduje, a cmdlet bez parametru ścieżki (`Out-String`, `Set-Variable`) przechodzi.
       `Set-Location` i `Push-Location` są wyjęte, bo tylko zmieniają katalog.
       **Dowiązania:** `New-Item -ItemType SymbolicLink|Junction|HardLink` (także
       `-Type`, `-It`), `[IO.File]::CreateSymbolicLink` i
       `[IO.Directory]::CreateSymbolicLink` `.CreateAsSymbolicLink()`, `fsutil hardlink|reparsepoint` (podpolecenie `fsutil` w zmiennej też `deny`) oraz `mklink` w `cmd /c` → `deny` bez względu na cel, bo worktree
       usunięte przez junction skasowało już `node_modules` repozytorium; dowiązania
       tworzy tylko architekt.
       **Konstruktory .NET:** pierwszy argument `New-Object System.IO.StreamWriter` i
       `IO.FileStream` (nazwa pełna albo skrócona), `[IO.StreamWriter]::new(…)` oraz
       `[IO.FileStream]::new(…)` to cel zapisu; strumień podany zamiast ścieżki daje
       `deny` jak każda ścieżka w zmiennej.
       **Programy:** `xcopy` (cel to ostatni argument; bez celu katalog roboczy),
       `expand` (ostatni argument), `tar -x` (katalog z `-C`/`--directory`, także skrót `--dir` i alias `--cd`, a bez
       niego roboczy; z `-P`, `--absolute-paths` i jej skrótami oraz `--insecure` zawsze `deny`) i `tar -c` (plik z `-f`/`--file`; `-f -` to stdout); `tar -t`
       niczego nie zapisuje. `Expand-Archive` sprawdza `-DestinationPath`.
    6. **podmiana uruchamianego programu** — przypisanie (`=`, `+=`, wielokrotne, z
       rzutowaniem, zmienna pętli `foreach`), `Set-Item`/`Set-Content`/`New-Item
       Env:…`, `[Environment]::SetEnvironmentVariable`, `setx` i `cmd /c set` dla
       `PATH`, `PATHEXT`, `PSModulePath`, `COMSPEC`, `NODE_OPTIONS`, `NODE_PATH`,
       `GIT_*`, `PYTHON*`, `npm_config_*` (każda wielkość liter). Odczyt wolno.
    7. **polecenie ukryte w tekście** — stały tekst dla PowerShella (`pwsh`/
       `powershell -Command` z każdym skrótem, `iex`, `[scriptblock]::Create`,
       `$ExecutionContext.InvokeCommand.InvokeScript`, `.AddScript()`) strażnik
       rozbiera i sprawdza tymi samymi regułami (do 4 poziomów zagnieżdżenia), tekst
       `cmd /c` — słowo po słowie (segmenty `&&`, `||`, `&`, `|`, przekierowania,
       `set`, `start`, `call`), a `Start-Process` i `[Diagnostics.Process]::Start` —
       program i argumenty. `deny`: tekst albo program dynamiczny (`& $cmd`, `iex
       "git $x"`), `-EncodedCommand`/`-e`, `-CommandWithArgs`/`-cwa`, polecenia ze
       standardowego wejścia (`pwsh`, `cmd`, `bash` bez pliku i tekstu), `wsl`,
       `bash -c`/`sh -c`, `npx -c`, aliasy (`Set-Alias`/`sal`, `New-Alias`/`nal`,
       `Import-Alias`, przypisanie do `${alias:…}` i `${function:…}`).
    8. **narzędzie harnessu** — `harness.py --instaluj` (także skrót `--inst` i
       argument w zmiennej), każde wywołanie `worker-run.ps1` (`&`, `pwsh -File`,
       `Start-Process`), `qas.py folders|push|update|retire` (zapis w QA Sphere robi
       architekt; `context`, `lint`, `table`, `verify` przechodzą).
    9. **błąd składni** polecenia, także w tekście `pwsh -c` i `iex`.
    10. **zmiana bazy danych** — `dotnet ef database update|drop` i `dotnet ef
        migrations remove` (także `dotnet-ef`, `dotnet tool run dotnet-ef`, opcje przed
        grupą, dowolna wielkość liter); `migrations add|list|script` przechodzą.
  - **Przechodzi (`ask`)** wszystko inne, m.in. `python`/`node`/`pwsh -File` z
    dowolnym skryptem (także doraźnym w `_robocze`), `python -c`, `node -e`, `pwsh
    -Command` ze stałym tekstem, `curl` do dowolnego hosta, metody .NET i
    `New-Object` spoza kategorii 5, odczyty plików, `dotnet build|test|run`,
    `npm test`, `ng test`.
  - **`run_workflow`** (narzędzie agy: krótki skrypt Pythona w `Script` albo
    `ScriptPath`, który może uruchamiać agentów i wołać narzędzia przez `call_tool`;
    `builtin/skills/run-workflow/SKILL.md`) → `ask` w każdym trybie, z wpisem w
    dzienniku — parytet z `python -c`. Narzędzia wołane z workflow przechodzą przez
    te same hooki. W trybie odczytu odpowiedź `ask` dla `run_workflow` oddaje decyzję
    uprawnieniom agy, które tego narzędzia nie dopuszczają, więc kończy się odmową jak
    przed zmianą.
  - **Świadome luki** — strażnik chroni przed pomyłką workera, nie przed celowym
    atakiem:
    - kod w skryptach (`python plik.py`, `node`, `pwsh -File`, `bash plik.sh`), kod
      podany wprost (`python -c`, `node -e`) i skrypt `run_workflow` — strażnik nie
      zagląda do środka; kod testów, lintera i budowania z repo (`npm test`,
      `dotnet test`, konfiguracja eslint) też może wykonać cokolwiek;
    - agy przy błędzie, przekroczeniu czasu albo złym JSON-ie hooka **przepuszcza**
      wywołanie (`builtin/skills/agy-customizations/docs/hooks.md`, „Error
      Handling”: fail open) — dlatego strażnik sam łapie każdy wyjątek i odpowiada
      `deny`, a jedno wywołanie trwa ułamek sekundy (limit w `hooks.json`: 10 s);
    - usuwanie pojedynczego elementu metodą: `.Delete()` bez argumentu i
      `| % Delete`;
    - programy zapisujące pliki własnymi opcjami spoza listy (np. `sort /o`,
      `7z x`), obiekty .NET zapisujące pliki inną drogą niż wymienione konstruktory,
      `sqlcmd` i inne klienty baz danych;
    - narzędzia agy spoza matchera: `send_command_input` (interaktywne powłoki i tak
      są odrzucane), `notebook_execution` (parytet z `python -c`),
      `execute_browser_javascript` (bez dostępu do plików);
    - `run_workflow` może uruchamiać kolejnych agentów (ich narzędzia przechodzą
      przez hooki);
    - zmienna nazwa pliku (`"$dir\$n"`) może zawierać `..\` albo ścieżkę bezwzględną i
      wyjść poza katalog przedrostka — strażnik sprawdza tylko stały katalog przed
      nią, wartości zmiennej nie zna (pomyłka modelu, nie atak); dla `Remove-Item`
      zmienna z `*` oznacza grupę plików w tym katalogu;
    - flaga podana zmienną w argumentach `npx`, `npm`, `ng`, `dotnet`, `curl`
      (`$a = '--fix'`) — liczą się tylko stałe;
    - zmienna środowiska zmieniona w poleceniu i użyta w tekście `pwsh -c` (tekst
      widzi wartość z procesu agy);
    - formy, których model nie pisze przez pomyłkę: `New-Object` przez splatting
      (`New-Object @p`) albo z typem w zmiennej, `New-Item -ItemType $zmienna`,
      `tar` z literami opcji `f` i `C` w jednym bloku (`tar xfC a.tar katalog`),
      `tar -r`/`-u` (dopisywanie do archiwum), dowiązania zapisane w rozpakowywanym
      archiwum;
    - odczyt plików spoza DTCode powłoką.
  - **Dziennik:** `~/.gemini/config/hooks/dtcode-guard.log`, linia na decyzję:
    znacznik czasu, `access=` (tryb), `cwd=` (katalog roboczy: `Cwd` z argumentów
    narzędzia albo `cwd` z JSON-u hooka; `(brak)`, gdy go nie ma), potem polecenie
    (`CommandLine=`), skrypt workflow (`tool=run_workflow ScriptPath= Script=`) albo
    ścieżka narzędzia zapisu, decyzja i powód. Zapisywany po wypisaniu decyzji,
    „best effort” — błąd zapisu nie zmienia decyzji. Powyżej 5 MB przechodzi w
    `dtcode-guard.log.1` (nadpisując poprzedni) i zaczyna się nowy. Zmienna
    `DTCODE_GUARD_LOG` zmienia ścieżkę (testy). Znacznik czasu ma końcówkę `Z`, ale
    jest czasem lokalnym.
  - **Testy:** `pwsh -NoProfile -File
    D:\projects\DTCode\Claude_Skills\harness\gemini\konto-a\hooks\dtcode-guard.tests.ps1`
    → `OK n/n` albo lista błędów i kod `1` (4–7 min). Każdy przypadek uruchamia
    strażnika jako proces z JSON-em na stdin, z dziennikiem w `%TEMP%`. Dla każdej
    kategorii są odmowy (także obejścia: skróty, aliasy, `pwsh -c`, `iex`, `cmd /c`,
    `Start-Process`, potok, pętla) i niegroźni sąsiedzi (`ask`); odmowa musi przyjść
    z kategorii, którą przypadek sprawdza. `harness.py` instaluje tylko pliki z jawnej
    listy, więc testów nie instaluje.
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

### `AGENTS.md` w Antigravity (sondy 2026-12-20, `agy` 1.5.16, konto A)

- **Automatyczne wczytanie** (sonda bez wywołań narzędzi): `agy` **sam wczytuje**
  `AGENTS.md` workspace'u jako regułę użytkownika (`<user_rules>`,
  blok `<RULE[…\AGENTS.md]>`) i **ucina ją po ok. 24 000 B** (znacznik `<truncated
  19971 bytes>` przy pliku 43 880 B).
- **Jawny odczyt czyta cały plik** (sonda 2026-12-20, Gemini 4 Neon `low`, konto A):
  `read_file` oddaje najwyżej 46 080 B na wywołanie i sam podaje `ByteOffset` dalszej
  części; model doczytał 52 920 B `ZebraniFE/AGENTS.md` w dwóch wywołaniach i
  zacytował zdania z końca pliku. Ucina się tylko automatyczne wczytanie reguł.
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
  Strażnik `~gemini2/.gemini/config/hooks.json` (matcher `.*`) → `dtcode-guard-ro.sh`
  (osobny skrypt; reguły `dtcode-guard.ps1` z konta A go nie
  dotyczą): lista dozwolonych narzędzi odczytu (`ask`, decydują uprawnienia), każde
  inne `deny`, błąd parsowania `deny`. Dziennik:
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
