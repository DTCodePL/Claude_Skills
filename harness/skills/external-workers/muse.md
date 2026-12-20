# Muse (`-Engine spark`) — mechanika wywołania

Rdzeń i tabela parametrów: `SKILL.md`. Tu: wszystko, co dotyczy tylko Muse.
Wonder i Spark to **jedna rodzina** (Meta) — dla rodziny recenzji to ta sama linia.

## Hosty: `-MuseHost windows|wsl`

`muse` 1.4.14 jest zainstalowany natywnie (`%LOCALAPPDATA%\Programs\muse`,
zalogowany, piaskownica `windows_elevated`) i w WSL (dystrybucja **Ubuntu**).

- **Domyślny host to `wsl`** (blok `param` wrappera: `[string]$MuseHost = 'wsl'`;
  komentarz w kodzie: domyślną wartość przełącza architekt po sondzie). Natywny host
  podajesz jawnie: `-MuseHost windows`. Rekord stanu niesie pole `museHost`.
- **`windows`**: wrapper uruchamia binarkę `muse-bin-<wersja z .muse-version>.exe`
  wprost, nie przez `muse.cmd` — PID w rekordzie należy do muse (przycisk „Zabij”
  w panelu działa) i nie ma dwóch warstw cytowania. Ścieżki zostają w formacie
  Windows, `MUSE_RELEASE_INFO` ustawiana jest jak w launcherze. Znikają
  ograniczenia WSL: zapis na C: działa, Node i dotnet działają bez interopu, a
  `/tmp` nie znika.
- **`wsl`**: wrapper wywołuje `wsl.exe -d Ubuntu -- bash -lc 'muse exec …'`.
  Uwagi o `-d Ubuntu`, ścieżkach `/mnt/…`, interopie i `cmd.exe /c` dotyczą tylko
  tego hosta.
- **Konfiguracja skilli jest osobna per host** (te same 10 skilli na Windows i w
  WSL). Po zmianie konfiguracji jednego hosta sprawdź drugi.

## Co wrapper robi sam (pominięcie psuje przebieg po cichu)

- **`--no-foreign-personal-context`** zawsze, na obu hostach. Bez niej natywny
  muse wczytuje globalny `~/.claude/CLAUDE.md` oraz skille `~/.claude/skills` i
  `~/.codex/skills` (w tym skill `external-workers`) jako reguły osobiste i
  wykonawca zaczyna planować i delegować zamiast wykonać brief (sonda
  `--provider echo`, 2026-11-01).
- **`--session-id`**: własny GUID generowany przed startem, zapisywany jako
  `workerSessionId`. Muse zapisuje sesję pod id, którego z zewnątrz nie da się
  przewidzieć (`~/.local/share/muse/sessions/RRRR/MM/DD/<id>/session.jsonl`;
  w WSL widoczne z Windows jako
  `\\wsl.localhost\Ubuntu\home\<user>\.local\share\muse\sessions\…`; zdarzenia
  `model_completed` niosą model i zużycie tokenów; `~/.config/muse` to tylko
  `auth.json`/`settings.json`/`trust.json`).
- **`--trust-workspace`**: bez niego Muse **pomija `AGENTS.md`** i skille projektu
  (`workspace is untrusted, so it is skipped`) i pracuje, nie znając konwencji
  repo — bez zgłoszenia błędu.
- **`--approval-mode never`**: inaczej worker zawiesi się na pytaniu o zgodę,
  którego nikt nie zobaczy.
- **`-d Ubuntu`** (host `wsl`): domyślną dystrybucją jest `docker-desktop`, w
  której `muse` nie istnieje.
- **Ścieżki WSL** (host `wsl`): `D:\projects\X` → `/mnt/d/projects/X`, także
  `--workspace` i `--prompt-file` (`ConvertTo-WslPath`). Ręczne wywołanie robi to
  samodzielnie.
- **`-DryRun`** na tym silniku wypisuje plik wykonywalny, argumenty i zmiany
  środowiska bez startu procesu.

Dodatkowe flagi CLI (np. `--max-model-steps <N>`, `--json`) przechodzą przez
`-Passthru`. Model Muse podaje się wyłącznie przez `-Model`.

## Modele, effort, domyślne wartości

- Katalog (muse 1.4.8+, plan Power Usage): `muse-wonder-full-1.0-contributor`,
  `muse-wonder-1.0-contributor` (oba od 2026-10-12) i `muse-spark-1.3-contributor`,
  każdy z effortami `minimal`–`max`.
- **Cena.** Sufiks `-contributor` **nie obniża ceny Wondera**: tryb contributor ma
  tylko Spark (0,002 / 0,10 / 0,20 $ za 1M tokenów cache / wejście / wyjście;
  standard 0,15 / 1,25 / 4,25 $), Wonder 1.0 kosztuje zawsze standard
  0,20 / 4,00 / 20,00 $, choć katalog i `model_completed.model` podają
  `-contributor`. Spark wywołuj zawsze z `-contributor`.
- Skala effortu: `minimal|low|medium|high|xhigh|max`; CLI domyślnie `high`, wrapper
  domyślnie `max`. **`none` i `ultra` wrapper odrzuca przed startem**: `none` CLI
  odrzuca z providerem `meta`, a `ultra` przy zamkniętej bramce
  `ultra_reasoning_effort` biegnie po cichu jako `xhigh` (katalog
  `~/.local/share/muse/model-catalog/` w WSL zna tylko `minimal`–`max`).
- Techniczny fallback przy pominięciu flag: `-Model muse-spark-1.3-contributor`,
  `-Effort max` (bez znaczenia routingowego; routowany brief podaje parę jawnie).
- W tekstach „Spark” oznacza model `muse-spark-1.3` albo nazwę silnika we
  wrapperze/panelu/raporcie tokenów (`spark`).

## Limity: tydzień, okno 5 h, Wonder

- Pula ma okno 5 h i limit tygodniowy z resetem w poniedziałek 00:00 UTC.
  429 „Subscription quota exhausted. Your usage window resets at …” rozróżniasz po
  czasie resetu: poniedziałek 00:00:00Z = tydzień (linia `zablokowany` do resetu),
  kilka minut do kilku godzin = okno 5 h.
- Zapas: `muse usage --json` (od 1.4.14); hook pokazuje go w linii `[pule]`.
  `allowance: null` z `reason: server_sent_no_usage` = brak danych od serwera,
  czyli sygnał `nieznany`.
- Koszt przebiegu liczysz z `payload.event.usage` zdarzeń `model_completed`
  (`input_tokens` zawiera `cache_read_tokens`). Kalibracja kosztu: `koszt.md`.
- **Limit Wondera egzekwuje wrapper** (`worker-wonder-cap.ps1`, od 2026-11-01):
  - przed startem modelu z `wonder` w nazwie liczy rekordy
    `worker-status\spark-*.json` z modelem Wonder (każdy status, także
    `failed`/`killed` i 429; obejmuje też przebiegi sprzed wprowadzenia limitu w
    bieżącym tygodniu);
  - odmawia startu (`exit 1`), gdy zapisanych jest już 10 przebiegów od
    poniedziałku 00:00 UTC albo 3 od lokalnej północy; komunikat podaje liczniki
    i terminy resetu;
  - obejście daje tylko `-WonderPowod "<powód, ≥ 10 znaków>"`, zapisywany w
    rekordzie (`wonderPowod`); wolno go użyć wyłącznie dla krytycznego briefu i z
    meldunkiem dla użytkownika — koszt ani wygoda nie są powodem;
  - przed przebiegiem Wondera wrapper zapisuje w rekordzie odczyt
    `muse usage --json` (`museUsage`; limit 20 s, błąd nie przerywa przebiegu).

## `-Access`, Node, MCP, skille

- **`-Access write` (domyślnie)** dopisuje `--disable-sandbox`. Piaskownica muse
  blokuje interop WSL→Windows (`UtilBindVsockAnyPort:309: socket failed`, zmierzone
  2026-09-24), a bez interopu Muse nie ma Node. Po jej wyłączeniu Muse uruchamia
  Node z Windows: `cmd.exe /c "cd /d D:\projects\X && npx --no-install eslint <pliki>"`,
  `prettier --check`, `ng test --include` — ma pętlę lint/test. Sieć działa w obu
  trybach (w piaskownicy przez proxy). `dotnet` przez interop nie był sprawdzany.
- **`-Access read`** dopisuje `--disable-write --disable-shell` — recenzja jest
  tylko do odczytu twardo, nie z samej treści briefu. Wrapper przerywa przed
  startem, gdy `-Passthru` próbuje to obejść (`--disable-sandbox`, `--yolo`).
- **Muse nie ma MCP** (decyzja właściciela 2026-11-26, na stałe, także po
  usunięciu problemu ze schematami; tabela i Figma: `mcp.md`). Bezpośredni powód
  techniczny: API Muse odrzuca schematy narzędzi z `$ref` („Recursive JSON schemas
  are not currently supported”), a taki ma `wit_work_item_write` z
  `@azure-devops/mcp` 2.11.0. Serwery MCP usunięto z konfiguracji Muse na obu
  hostach. Kopie zapasowe (`settings.json.bak-*`) zawierają tokeny i nie kopiuje
  się ich nigdzie.
- **Przeglądarka:** Muse steruje nią przez `pwcli` (Playwright CLI) — `mcp.md`.
- **Reguły projektu:** Muse czyta wyłącznie `AGENTS.md`. Przy dwóch plikach reguł
  ostrzega `rules file at .claude/CLAUDE.md is ignored this session because
  AGENTS.md takes precedence` — tak ma być (w Zebrani od 2026-11-05 pełne reguły
  są w `AGENTS.md`, a `.claude/CLAUDE.md` to odchudzony plik architekta; regułę dla
  workerów zmieniasz w `AGENTS.md`).
- **Skille** zainstalowane `muse skills install <katalog> --scope user` (kopia, nie
  dowiązanie — po aktualizacji źródła zainstaluj ponownie): `figma-design-to-code`,
  `figma-use`, `figma-implement-motion`, `frontend-design`, `systematic-debugging`,
  `verification-before-completion`, `dtcode-design`, `zebrani-design`,
  `tachoping-design`, `ustawozerca-design`. Celowo bez skilli procesowych
  superpowers (brainstorming, planowanie, subagenci) i bez `external-workers` —
  wykonawca bez interfejsu zacząłby planować, dopytywać albo delegować zamiast
  wykonać brief. `muse skills import --from claude` nic nie znajduje (szuka
  `~/.claude` w katalogu domowym WSL, a skille leżą na Windows).
- Wbudowany skill muse `git` sam zakazuje commit/push/reset bez wyraźnej prośby,
  ale Muse nie ma hooka jak Gemini, więc zakaz gita i `npm install` w briefie
  zostaje.

## Recenzja przez Muse (tylko mechanika wywołania)

Muse może recenzować diff wyłącznie gdy per brief został wybrany jako recenzent
(reguły routingu z globalnego `CLAUDE.md`: recenzent z innej rodziny niż autor,
kompetentny do stawki i zakresu, tylko do odczytu) — nigdy własne ani własnej
rodziny. Muse nie ma `-Mode review`; recenzję puszczam z **`-Access read`**
(brak zapisu i powłoki), więc diff dostarcza architekt: `git diff HEAD -- <pliki>`
wklejony do briefu plus lista nowych plików do przeczytania.

- `-Repo` to repozytorium (`--trust-workspace` wczyta `AGENTS.md`); `-Effort` z
  briefu (wybór per brief, nie stałe `xhigh`).
- Po przebiegu `git status` w repo — recenzja niczego nie zmienia. Zmianę w plikach
  innego trwającego briefu przypisujesz jemu; każda inna zmiana w drzewie oznacza
  przebieg odrzucony albo do wyjaśnienia.
- Szablon: `szablony\recenzja-muse.md`.
- Odwrotnie: diff Gemini może recenzować Muse z `-Access read` (inna rodzina),
  wyłącznie gdy per brief tak wybrano i spełnia kwalifikację recenzenta; effort z
  briefu.

## Narzędzia webowe Muse

`muse exec` ma wbudowane `muse.web_search` i `muse.web_fetch`, włączone domyślnie
(`--disable-web-tools` je wyłącza). Muse ma więc sieć i przydaje się, gdy brief
implementacyjny wymaga sprawdzenia dokumentacji w trakcie. Wyszukiwanie działa
(sonda 2026-09-23), a Muse sam odróżnia źródła trzeciorzędne od producenta.

- **Fetch ucina duże strony** (cennik Codexa, 669 kB, urwał się na nawigacji przed
  tabelą; na ciężkiej stronie Muse urwał się tam, gdzie inni doczytali wersję `.md`).
- W briefie researchu żądaj adresu przy każdym twierdzeniu i jawnej informacji o
  ucięciu strony; źródło ciężkie albo za JS-em dobieraj per brief do wymaganego
  źródła i sygnału live.
- Własna wiedza Muse kończy się (wg niego) na 2026-01 — wszystko nowsze musi
  przyjść z sieci.
- Wybór wykonawcy researchu jest per brief wg reguł routingu — nie ma stałej trasy.
