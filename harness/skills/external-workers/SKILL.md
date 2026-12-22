---
name: external-workers
description: "Mechanika wywołania już wybranego workera Muse (Wonder, Spark), Codex (Sol, Luna, Astra, Terra) albo Gemini (Antigravity, agy) przez obowiązkowy worker-run.ps1: polecenia, flagi, uprawnienia, szablony briefów i odbiór wyniku. Nie wybiera silnika — routing jest w globalnym CLAUDE.md."
---

# Workerzy zewnętrzni — Muse, Codex i Gemini

Trzy silniki poza Claude'em, wywoływane jako procesy przez `Bash`/`PowerShell`.
**To nie są subagenci** — nie pojawią się w `/agents`, nie widać ich postępu na
żywo, startują bez kontekstu rozmowy.

**Granica skilla.** Silnik, model, effort i recenzenta wybiera per brief
architekt według reguł routingu z globalnego `CLAUDE.md`. Ten skill opisuje
wyłącznie **jak** wywołać już wybrany silnik (składnia, transport, flagi,
uprawnienia, odbiór), nie **kiedy ani komu**. Routowany brief zawsze niesie jawną
parę model/effort. Wartości domyślne wrappera (tabela niżej) są techniczne i nie
mają znaczenia routingowego.

## Zawsze przez `worker-run.ps1`

Silniki wywołuję wyłącznie przez wrapper `C:\Users\<uzytkownik>\.claude\bin\worker-run.ps1`
(źródło: `D:\projects\DTCode\Claude_Skills\harness\bin\worker-run.ps1`), nigdy
surowym `wsl.exe` / `muse` / `codex.cmd` / `agy` bezpośrednio.

Powód: wrapper pisze i domyka rekord stanu `%USERPROFILE%\.claude\worker-status\<id>.json`
(z `workerSessionId`, po którym `token-report.py` przypisuje zużycie do
przebiegu) oraz pełny log `worker-status\logs\<id>.log`. Gołe CLI się odpali
i zrobi robotę, ale przebieg jest niewidoczny dla panelu VS Code „Worker Board”
i dla raportu tokenów — to jedyny powód zakazu, więc obowiązuje zawsze, także
przy szybkim, jednorazowym sprawdzeniu. Wrapper dodatkowo sam załatwia
rzeczy, których pominięcie psuje przebieg po cichu (flagi zaufania i zgód,
ścieżki WSL, UTF-8 na stdin, czyszczenie zmiennych certyfikatów) — szczegóły
per silnik w plikach niżej.

```powershell
& "$env:USERPROFILE\.claude\bin\worker-run.ps1" `
  -Engine <spark|codex|gemini> `
  -Title "Krotki opis widoczny na karcie w panelu" `
  -BriefFile C:\...\brief.md `
  -Repo D:\projects\MyApp `
  -Model <model> -Effort <effort>
```

`-Engine spark` to silnik **Muse** (nazwa silnika we wrapperze, panelu i
raporcie tokenów).

## Parametry wrappera

| Parametr | Znaczenie |
|---|---|
| `-Engine` | `spark` (Muse), `codex` albo `gemini` (agy) — wymagany. |
| `-Mode` | `exec` (domyślny) albo `review` (`codex exec review`, wyłącznie `-Engine codex`; dla innych silników wrapper przerywa przed startem). |
| `-Model` | Model silnika; model Muse podaje się tylko tu (limit Wondera liczy `-Model`, więc `--model`/`-m` w `-Passthru` wrapper odrzuca). Domyślnie technicznie: `muse-spark-1.3-contributor`, `gpt-6.2-sol`, `gemini-helium-low`. |
| `-Effort` | Effort; domyślnie technicznie `max` (Muse) i `medium` (Codex); u Gemini jest w sufiksie modelu (`-low`…`-xhigh`), sprzeczny `-Effort` wrapper odrzuca przed startem. Para model/effort jest walidowana przed startem. |
| `-Access` | `read` albo `write`. Domyślnie: Gemini `read`, Muse `write`, Codex `write` (`-Mode review` zawsze `read`). `-Passthru` nie może po cichu podnieść `read` do zapisu (`--dangerously-skip-permissions`, `--yolo`, `--disable-sandbox`, `danger-full-access` → odmowa przed startem). |
| `-Title` | Tytuł karty w panelu; wymagany w `exec`, w `review` domyślnie „Przeglad kodu (codex review)”. |
| `-BriefFile` | Plik z briefem; wymagany w `exec`, opcjonalny w `-Mode review` (wtedy to niestandardowe instrukcje przeglądu). |
| `-Repo` | Repozytorium robocze (workspace silnika); wymagany. |
| `-Console` | `summary` (domyślnie) albo `full` — co trafia na konsolę (sekcja niżej); pełny strumień zawsze idzie do logu. |
| `-TimeoutMinutes` | Tylko Gemini, domyślnie 30: `agy --print-timeout <N>m` (bez tego zawieszony agent potrafi krążyć ponad 10 min). |
| `-MuseHost` | Tylko Muse: `wsl` albo `windows`. **Domyślnie `wsl`** (`param` wrappera: `[string]$MuseHost = 'wsl'`); natywny host Windows podajesz jawnie `-MuseHost windows`. |
| `-GeminiHost` | Tylko Gemini: `windows` (konto A) albo `wsl` (konto B, tylko odczyt). Bez parametru: `wsl` dla `-Access read`, `windows` dla `write` i dla modeli tylko-A. |
| `-GeminiPowod` | Tylko Gemini, odczyt na koncie A modelem, który ma też B: uzasadnienie ≥ 10 znaków (pole rekordu `geminiPowod`). |
| `-WonderPowod` | Tylko Muse z modelem Wonder: uzasadnienie ≥ 10 znaków, obchodzi limit przebiegów Wondera (pole `wonderPowod`). |
| `-CodexSandbox` | Tylko Codex, `-Mode exec -Access write`: `workspace-write` (domyślnie) albo `danger-full-access`. Przy `read` i `review` ignorowany. |
| `-Passthru` | Dodatkowe flagi CLI silnika (tablica) doklejane do wywołania; wrapper blokuje te, które omijają `-Access` albo `-Model` (patrz wyżej). |
| `-DryRun` | Walidacje i kontrola limitu Wondera, złożenie polecenia, wypisanie pliku wykonywalnego, argumentów i nazw zmiennych środowiska (bez wartości), exit 0 — bez procesu, rekordu, logu i `muse usage`. Sprawdza wywołanie po zmianie wrappera. Kontrola blokady 429 Gemini też działa. |

## Konsola, czekanie i odczyt wyniku

**`-Console summary`** (domyślnie, od 2026-11-05) pokazuje na konsoli: linię
startu `worker-run: start id=… log=…`, raport końcowy, listę plików zmienionych w
repo w trakcie przebiegu (`nowy`, `zmieniony`, `usuniety`, `wrocil do HEAD`;
przy `-Access read` każda zmiana dostaje ostrzeżenie, bo może to być praca innego
procesu) i linię końcową. Pełny strumień idzie zawsze do `worker-status\logs\<id>.log`,
a lista zmian na jego koniec. `-Console full` strumieniuje wszystko jak przed 2026-11-05.

| Silnik | Źródło raportu końcowego |
|---|---|
| Codex | ostatnia wiadomość z `--output-last-message` (wrapper dokleja flagę w `exec` i `exec review`) |
| Gemini | pole `response` zdarzenia `result` |
| Muse | strumień — na Windows to sama wiadomość końcowa |

Długi raport ma pierwsze 160 linii, znacznik pominięcia i ostatnie 40.
Przebieg nieudany (`failed`, `killed`) z raportem Codexa albo Gemini dostaje pod
raportem ostatnie 20 niepustych linii strumienia (także `[stderr]`). Wyjątek w
samym podsumowaniu to jedna linia `worker-run: (blad podsumowania konsoli: …)`;
status, rekord i kod wyjścia zostają bez zmian.

**Bez odpytywania.**
- Architekt uruchamia wrapper w tle (`run_in_background`) i czeka na powiadomienie.
- W trakcie przebiegu nie czyta logu, rekordu `worker-status` ani pliku wyjścia
  zadania. Odpytywanie zjadało 8 % kosztu sesji architekta (pomiar 25.10–4.11).
- Po zakończeniu czyta plik wyjścia, a log tylko przy błędzie albo raporcie
  niejasnym lub uciętym (znacznik pominięcia) i tylko potrzebny fragment.

**Odczyt elementów ADO:** `python ~/.claude/bin/ado-wi.py <id…> [--dzieci] [--pola P1,P2] [--komentarze N] [--limit-znakow N]`
daje zwięzły tekst (pola, opis i kryteria jako tekst, rodzic, dzieci,
komentarze); token nigdy nie trafia do wyjścia ani na przekierowanie 3xx. Kody
wyjścia: `0` ok, `1` błąd ADO albo brak elementu, `2` konfiguracja albo błędne
wywołanie. Zapis idzie dalej przez MCP. Worker Muse na Windows (`-MuseHost windows -Access write`)
czyta ADO przez `ado-wi.py` (Muse nie ma MCP; na hoście `wsl` skrypt z `~/.claude` jest niedostępny).

## Gdzie kłaść pliki dla workera

Brief czyta wrapper, więc `-BriefFile` może leżeć w scratchpadzie sesji. Pliki,
które worker ma otworzyć **sam** (diff do recenzji, `context.json`, plik podglądu
QA Sphere, scenariusz, dane wejściowe, pobrane strony), i pliki, które muszą
przeżyć sesję, idą do `D:\projects\DTCode\_robocze\<numer>-<rodzaj>\`
(np. `2715-recenzja`): `agy` ma uprawnienie odczytu tylko do `D:\projects\DTCode`,
a scratchpad na C: jest dla niego niewidoczny.

- **Nigdy nowy folder w korzeniu `D:\projects\DTCode`** — takie foldery nie miały
  kroku sprzątania i zostawały na zawsze (32 usunięte 2026-10-19).
- Sprząta architekt przy domknięciu zadania; workerzy nie mogą (hook `dtcode-guard`
  blokuje rekursywne usuwanie).
- Zadania przerwane usuwa hook sesji `~/.claude/bin/sprzatanie-robocze.mjs` po
  14 dniach bez zmian, chyba że w korzeniu folderu leży plik `.zachowaj`.

## Minimalny szablon briefu

Worker nie widzi rozmowy ani ustaleń. Brief zawiera **wszystko**:

```markdown
## Kontekst
<repo, ścieżki bezwzględne, stan wyjściowy — konkretnie, bez odsyłania do rozmowy>

## Specyfikacja
<DECYZJE, nie cele: nazwy plików, klas, tokenów, sygnatury, przypadki brzegowe>

## Obowiązujące reguły projektu
<wklejone sekcje AGENTS.md dotyczące zadania — dla Codexa zawsze; dla Muse
wystarczą nazwy sekcji (--trust-workspace ładuje plik sam); Gemini: patrz gemini.md>

## Definicja ukończenia
<co ma powstać i jak to zweryfikuję>

Jeśli błędne założenie, sprzeczność albo luka zmienia wynik (zachowanie, dane,
bezpieczeństwo, kontrakt, tekst dla użytkownika albo listę plików), ZATRZYMAJ SIĘ
i zgłoś to. Drobną nieścisłość, dla której repozytorium pokazuje jedną poprawną
wartość (numer linii, literówka, przeniesiony plik), popraw, pracuj dalej i opisz
w raporcie.

## Wymagana sekcja raportu
Co uważasz za błędne w tej specyfikacji?
```

Dwa ostatnie punkty nie są ozdobnikiem — wykonawcy wielokrotnie obalali przesłanki
briefu i **za każdym razem mieli rację**. Wersje rozszerzone: `szablony\`.

Klauzula wyżej jest dla wykonawcy. Recenzja, audyt i research mają własną wersję
(`szablony\recenzja-muse.md`), a brief piszący pliki niezmiennika — wersję bez progu.
Wszystkie trzy: globalny `CLAUDE.md`, „Kontrakt briefu”.

## Odbiór wyniku

Raport workera **nie jest dowodem**. Zanim uznam zadanie za zrobione:

1. czytam `git diff` — czy zmienił to, co miał, i tylko to;
2. sprawdzenia bez zapisu: w Zebrani `fala-odbior.py` (skill kanoniczny, Faza 2),
   gdzie indziej `npx --no-install eslint <pliki>` i
   `npx --no-install prettier --check <pliki>` (FE) albo `dotnet build` (BE);
   automatyczną naprawę (`eslint --fix`, `prettier --write`) uruchamiam tylko na
   plikach zadania, bo w drzewie bywa cudza praca;
3. `npm test`, jeśli dotknął czegokolwiek objętego testami;
4. sprawdzam konwencje, których obcy model najczęściej nie zna: brak `ngClass` i
   `::ng-deep`, tokeny zamiast wartości kolorów, klucze i18n w **obu** plikach
   locale, brak `@deprecated`;
5. po odbiorze całego zadania usuwam jego katalogi
   `D:\projects\DTCode\_robocze\<numer>-*`.

Jeśli wynik odbiega od briefu — odsyłam z korektą, nie łatam sam.

## Rekord stanu i panel

Rekord `worker-status\<id>.json` (`schemaVersion`, `id`, `engine`, `model`,
`effort`, `title`, `repo`, `briefPath`, `pid`, `startedAt`/`finishedAt` ISO 8601
UTC, `exitCode`, `status` `running|done|failed|killed`, `logPath`) jest zapisywany
atomowo (`.tmp` + `Move-Item`) i zamykany w `finally`. Kod wrappera jest jedynym
źródłem prawdy o kształcie pliku — nie duplikuję go tu.

- Gwałtowne zabicie samego wrappera z zewnątrz (`Stop-Process -Force` na `pwsh.exe`,
  nie Ctrl+C w jego konsoli) nie domyka rekordu — zostaje `running` na stałe;
  panel ma osobne wykrywanie martwego PID-u.
- Panel „Worker Board” instaluj wyłącznie `install.ps1 -SkipDeploy`: bez tej flagi
  instalator nadpisuje `~/.claude` wersją ogólną skilla z repo (kopia zapasowa
  zostaje).
- Raport zużycia: `token-report.py` (szczegóły w `koszt.md`).

## Odsyłacze — kiedy otworzyć

| Plik | Otwórz, gdy |
|---|---|
| `muse.md` | wywołujesz Muse (Wonder, Spark): hosty `windows`/`wsl`, limity Wondera, 429, `-Access`, skille, recenzja przez Muse, narzędzia webowe |
| `codex.md` | wywołujesz Codexa: modele i skala effortu, `-Mode review`, `-CodexSandbox`, stdin, `AGENTS.md` ≥ 32 KiB, darmowy reset limitu |
| `gemini.md` | wywołujesz Gemini (`agy`): konto A i B, uprawnienia, strażnik `dtcode-guard`, 503, blokady 429, wykonawca `-Access write`, research na B |
| `mcp.md` | brief potrzebuje MCP (ADO, Playwright, Angular, QA Sphere, Mikrus, Figma) albo przeglądarki; sprawdzasz, która linia co widzi |
| `koszt.md` | porównujesz koszt i effort między silnikami, liczysz zużycie przebiegu, raport tokenów |
| `szablony\brief-ogolny.md` | pełny ogólny brief wykonawcy (FE/BE) |
| `szablony\wykonawca-gemini.md` | brief dla Gemini z `-Access write` |
| `szablony\recenzja-muse.md` | recenzja diffu przez Muse z `-Access read` |
| `szablony\recenzja-research-gemini-a.md` | recenzja albo research przez Gemini na koncie A (WWW) |
| `szablony\research-gemini-b.md` | research przez Gemini na koncie B (bez WWW, strony wcześniej pobrane przez Claude'a) |

Szczegóły historyczne (dawne odczyty, sondy, wersje CLI) są w
`D:\projects\DTCode\Claude_Skills\docs\routing-historia.md`, sekcja
„external-workers — historia przeniesiona 2026-12-20”.
