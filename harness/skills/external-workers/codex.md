# Codex — mechanika wywołania

Rdzeń i tabela parametrów: `SKILL.md`. Codex działa natywnie na Windows,
zalogowany kontem ChatGPT (Plus). Domyślny model z `~/.codex/config.toml` dotyczy
tylko interaktywnego CLI i apki; wrapper zawsze podaje model i effort jawnie.

```powershell
& "$env:USERPROFILE\.claude\bin\worker-run.ps1" `
  -Engine codex `
  -Title "Krotki opis widoczny na karcie w panelu" `
  -BriefFile C:\...\brief.md `
  -Repo D:\projects\MyApp `
  -Model gpt-6-luna -Effort xhigh
```

Techniczny fallback przy pominięciu flag: `-Model gpt-6.2-sol`, `-Effort medium` (bez
znaczenia routingowego; routowany brief podaje parę jawnie).

## Co wrapper robi sam

- Brief podaje przez **stdin** (długi brief w cudzysłowach argumentu się
  rozjeżdża), używa `-s workspace-write --skip-git-repo-check`, dokleja
  `--output-last-message`, a stdout/stderr zapisuje do logu (konsola wg `-Console`).
- `workerSessionId` wyciąga z bannera `session id:` na stderr (Codex nie zapisuje
  znacznika zakończenia rollout, więc rekord stanu wrappera jest jedynym
  sygnałem, że przebieg się skończył).
- **Kodowanie stdin:** UTF-8 bez BOM, ustawiane wyłącznie w gałęzi z
  `RedirectStandardInput = $true` (.NET rzuca `StandardInputEncoding is only
  supported when standard input is redirected`, gdy ustawić je bezwarunkowo — tak
  padał Muse, który brief czyta z `--prompt-file`, bez stdin). Wcześniej stdin
  dziedziczył kodowanie konsoli (Windows-1250 w tle) i Codex odpowiadał `Failed to
  read prompt from stdin: input is not valid UTF-8`. Działa w pierwszym planie i w
  tle.
- **`SSL_CERT_FILE` i `NODE_EXTRA_CA_CERTS`** wskazują na nieistniejący
  `C:\Users\<uzytkownik>\certs\win-ca-bundle.pem`, co wywala Codexowi transport MCP.
  Wrapper czyści te dwie zmienne tylko dla procesu potomnego (nigdy globalnie w
  sesji), gdy wskazują na nieistniejący plik; ręczne wywołanie CLI musi to zrobić
  samodzielnie.
- **Effort w `-Passthru`:** nie nadpisuj effortu przez
  `-Passthru '-c','model_reasoning_effort=…'`. Ostatni `-c` wygrywa po stronie CLI,
  więc to działa, ale rekord stanu zapisywałby wartość z `-Effort` zamiast
  efektywnej. Od 2026-09-16 wrapper wykrywa takie nadpisanie, ostrzega i zapisuje
  effort efektywny; właściwa droga to `-Effort`.
- Dodatkowe flagi CLI przechodzą przez `-Passthru`.

## `-CodexSandbox danger-full-access` (od 2026-10-20, tylko `-Mode exec -Access write`)

Domyślnie `workspace-write`. 2026-10-20 (PBI #2774, brief dokumentacji) piaskownica
odmówiła Codexowi zapisu dwóch plików w `Dokumentacja\Zebrani` (`Failed to write
file` / „Access is denied”) dwa razy z rzędu, choć ACL i atrybuty były identyczne
jak plików zapisanych w tym samym przebiegu; przyczyna piaskownicy niepotwierdzona.
Przy takiej powtarzalnej odmowie na dokumentacji ponów brief z
`-CodexSandbox danger-full-access` (pełny zapis na dysku — tylko dla briefów samej
dokumentacji, z zakresem plików w briefie), zanim przekwalifikujesz linię. Nie
dotyczy kodu FE/BE, `-Access read` ani `-Mode review` (zawsze `read-only`, blokada
obejścia bez zmian). Wynik próby zapisz w pamięci `workerzy-indeks`.

## Modele i effort

**Obsługiwane modele (capability, nie trasa; stan 2026-11-25, Astra 6.3 od 2026-12-19):**

- `gpt-6.2-sol` (od 2026-11-25; sondy przez wrapper `low` w `exec` i `-Mode review`:
  exit 0, `model: gpt-6.2-sol` w logu) — kandydat per brief; nigdy recenzji własnej
  rodziny; bramkę końcową feature'a wysokiej stawki robi `gpt-6.2-sol` `max`
  (reguła 6 globalnego `CLAUDE.md`).
- `gpt-6-luna` — kandydat per brief; nigdy recenzji własnej rodziny.
- `gpt-6-astra`, `gpt-6.2-astra` — dostępne, ale nie są bramką (`max` wyczerpuje
  okno 5 h Plusa jednym przebiegiem).
- `gpt-6.3-astra` — od 2026-12-19 w katalogu klienta 0.172.0 i **domyślny model
  samego klienta**: Codex uruchomiony ręcznie w apce albo VS Code bez wyboru
  modelu bierze Astrę; wrapper ustawia `gpt-6.2-sol`. W routingu tylko `high` w
  próbie A6 (reguła 14).
- `gpt-6.1-sol`, `gpt-6.1-terra` — nadal na koncie, ale poza routingiem od
  2026-11-25 (Terra wraca do oceny dopiero z nowym modelem linii).
- `gpt-6-sol` i linia GPT-5.6 (`gpt-5.6-luna` / `-terra` / `-sol`) — dostępne na
  koncie.
- Wybór Sol/Luna per brief wg reguł routingu — nie ma stałych przydziałów
  (Sol = ciężkie, Luna = lekkie); role research/recenzja/przelew i lekkie/ciężkie
  briefy wybiera per brief architekt.

**Skala effortu zależy od modelu** (tablica we wrapperze, z
`supported_reasoning_levels` klienta):

| Modele | Effort |
|---|---|
| `gpt-6.3-astra`, `gpt-6.2-sol`, `gpt-6.2-astra`, `gpt-6.1-sol`, `gpt-6.1-terra`, `gpt-6-sol`, `gpt-6-astra`, `gpt-5.6-sol`, `gpt-5.6-terra` | `low\|medium\|high\|xhigh\|max\|ultra` |
| `gpt-6-luna`, `gpt-5.6-luna` | `low\|medium\|high\|xhigh\|max` (bez `ultra`) |

`minimal` nie ma żaden model. API odrzuca effort spoza listy dopiero **po** starcie
(HTTP 400 „Unsupported value…”, rekord `failed`), a CLI nie waliduje lokalnie.
**Wrapper sprawdza parę model/effort przed startem** i przerywa z listą
dozwolonych wartości — identycznie w `-Mode exec` i `-Mode review`, na effortcie
efektywnym (po nadpisaniu z `-Passthru`). Model spoza tablicy przechodzi z
ostrzeżeniem (tablica łapie literówkę w effortcie, nie blokuje nowych modeli) —
przy zmianie linii modeli uzupełnij ją. Wrapper trzyma się listy API (`ultra` na
Lunie 5.6 CLI przyjmował, ale lista API go nie wymienia). Effort jest
**stosowany**, nie tylko przyjmowany.

**Wersja klienta.** GPT-6 wymaga Codex CLI ≥ 0.155: na starszym kliencie API
odrzuca model komunikatem „The 'gpt-6-luna' model is not supported when using
Codex with a ChatGPT account” (CLI ostrzega wcześniej „Model metadata for
`gpt-6-luna` not found”) — komunikat myli, przyczyną jest wersja klienta, nie
abonament. Obecny stan: CLI **0.172.0** (npm); `gpt-6.2-sol` jest w katalogu tego
klienta (0.159.2 go nie widział, `app-server` `model/list`); flagi wrappera
(`exec -s -C -m -c --skip-git-repo-check`, `review --uncommitted/--base/--commit`)
bez zmian, sondy `gpt-6.2-sol` `low` w `exec` (18 s) i `-Mode review` (22 s):
exit 0. Aktualizacja: `npm install -g @openai/codex@latest` — **nigdy w trakcie
cudzego przebiegu**: Windows nie podmieni działającego `codex.exe`; najpierw
`Get-Process codex` i rekordy `running` w `worker-status` (jednorazowe sprawdzenie
przed aktualizacją, nie odpytywanie przebiegu).

**`~/.codex/models_cache.json` nie jest źródłem prawdy o dostępnych modelach.**
Nadpisuje go każdy startujący klient (apka, rozszerzenie VS Code, npm-owe CLI, w
różnych wersjach), a serwer filtruje listę po wersji klienta. Dostępność modelu
sprawdza próba przez wrapper, nie odczyt pliku.

## `-Mode review` — też przez wrapper

`codex exec review` (przegląd kodu repozytorium przed pushem) idzie przez ten sam
wrapper, parametrem `-Mode review`. Gołe `codex exec review` nie zostawia rekordu
stanu, więc panel nie widzi przeglądu, a ten potrafi iść kilkanaście minut.

```powershell
& "$env:USERPROFILE\.claude\bin\worker-run.ps1" `
  -Engine codex -Mode review `
  -Repo D:\projects\MyApp `
  -Model gpt-6.2-sol -Effort high
```

- `-BriefFile` jest w tym trybie **opcjonalny**. Jeśli podany, jego treść trafia do
  `codex exec review` jako niestandardowe instrukcje przeglądu — przez stdin, jak w
  `exec`.
- **Bez `-BriefFile` wrapper dokleja `--uncommitted`.** `codex exec review` nie ma
  domyślnego zakresu: bez `--uncommitted` / `--base` / `--commit` albo instrukcji
  przeglądu CLI przerywa błędem `Specify --uncommitted, --base, --commit, or
  provide custom review instructions`. Inny zakres (`--base main`, `--commit
  <sha>`) podajesz przez `-Passthru` — wrapper wtedy nie dokleja `--uncommitted`.
- `engine` w rekordzie zostaje `"codex"`; że to przegląd, widać w `title`
  (domyślnie „Przeglad kodu (codex review)”, gdy nie podano `-Title`).
- `review` nie ma własnego `-C`/`--cd` ani `-s`/`--sandbox` — wrapper podaje
  `-C <repo>` **i `-s read-only`** przed nazwą podkomendy `review` (oba należą do
  parsera `exec`; sprawdzone `codex exec -s read-only -C . review --help`). Bez
  `-s` obowiązywało globalne `sandbox_mode = "danger-full-access"` z
  `~/.codex/config.toml`, więc „przegląd niczego nie zapisuje” było obietnicą
  modelu, nie piaskownicy.
- Dostępny wyłącznie dla `-Engine codex`.

## `AGENTS.md` i log

- **Rozmiar `AGENTS.md`:** Codex domyślnie czyta tylko pierwsze 32 KiB pliku reguł
  (`project_doc_max_bytes = 32768` w binarce 0.156.1) — po cichu.
  `~/.codex/config.toml` ma na najwyższym poziomie (przed pierwszą sekcją `[...]`)
  `project_doc_max_bytes = 65536` (sprawdzone 2026-09-28: sonda zacytowała ostatnie
  zdanie `ZebraniFE/AGENTS.md` z offsetu ~63,5 kB). Wiążący jest limit Muse
  (64 000 B, bramka CI ZebraniFE). Codex czyta `AGENTS.md`; `.claude/CLAUDE.md`
  jest wyłącznie dla Claude Code. W briefie dla Codexa wklejaj sekcje `AGENTS.md`
  dotyczące zadania.
- **Log wrappera nie zachowuje kolejności linii** — asynchroniczne handlery
  stdout/stderr potrafią wstawić końcowy raport workera między punkty listy, a
  nagłówek modelu przed baner CLI. Wynik jest kompletny; przy triażu recenzji
  składaj go po sensie, nie po pozycji w pliku.

## Jak zużyć darmowy reset (za zgodą właściciela)

Rezerwa bramki (reguła 7 globalnego `CLAUDE.md`; sprawdzone 2026-11-16). Zużywasz
go wyłącznie za zgodą właściciela.

1. `codex app-server` po stdio (JSON-RPC, linia na wiadomość): `initialize` →
   `initialized` → `account/rateLimitResetCredit/consume` z parametrami
   `{"idempotencyKey": "<stały UUID>"}`.
2. Ten sam klucz przy ponowieniu daje `alreadyRedeemed`, a nie drugi reset — klucz
   wygeneruj raz i zapisz przed wywołaniem.
3. Odpowiedź niesie `outcome`: `reset` / `nothingToReset` / `noCredit`. Reset zeruje
   tydzień i okno 5 h od razu.
4. Wzorzec skryptu: funkcja `read_codex()` w `~/.claude/bin/limity-pul.py` (ten sam
   protokół: `initialize` → `initialized` → odczyt limitów).

**Jak poznać, że Codex wpadł w limit.** W rollout
`~/.codex/sessions/RRRR/MM/DD/*<workerSessionId>*.jsonl` szukaj
`task_complete.error.codex_error_info = usage_limit_exceeded`. Log wrappera tego nie
pokazuje (exit 1 bez komunikatu).
