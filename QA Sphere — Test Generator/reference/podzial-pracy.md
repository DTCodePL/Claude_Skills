# Podział pracy — Claude Code z workerami

Skill ładuje zwykle **sesja architekta** (Opus). Sesja **nie wykonuje Kroków 2–4**: nie pisze, nie poprawia i nie
przepisuje treści przypadków i nie woła `create_test_case` / `update_test_case`. To praca tekstowa, którą niosą
workery na osobnych abonamentach; wysyłka to praca dla skryptu, nie dla modelu.

| Krok                                                                   | Kto                                                                                                       | Jak                                                                                                                                                                                                                                 |
| ---------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 0–1, 4a, 2b — transport, projekt, custom fieldy, foldery, duplikaty, zakres przeglądu | architekt                                                                                  | `qas.py context --project <P> --search "<fraza>" [--folder-id <N>] --review-folder <N>… --out <katalog>\context.json` — jedno polecenie zamiast serii odczytów MCP; `--review-folder` (całe poddrzewo) daje `existing[]` z pełną treścią przypadków do przeglądu |
| 2–4c + plik podglądu (5.1): werdykty przeglądu (`review`), poprawki (`updates`), `[Removed]` (`retire`), nowe (`testCases`) | **Muse Spark 1.3 `max`**, także w funkcji high-stakes (`-Access write`; para wg reguły 8 globalnego routingu, od 2026-10-25); Gemini 4 Neon `-Access write`, gdy Muse w tej fali zajęty albo zgłosił limit | brief z szablonu `reference/szablon-briefu-generatora.md`; worker czyta ten skill jako specyfikację                                                                                                                                                                     |
| kontrola kształtu                                                      | architekt                                                                                                 | `qas.py lint <plik> --context <context.json>` — błędy wracają briefem korekty do tej samej linii                                                                                                                                    |
| recenzja treści                                                        | inna rodzina niż autor: plik Muse → Gemini 4 Neon `-Access read` (plik podglądu musi leżeć w `D:\projects\DTCode`, np. `_robocze`), a przy blokadzie Gemini Sol `high` (`-Engine codex -Access read`); plik Gemini → Muse `-Access read` | fakty (komunikaty dosłownie z `pl.json`/`en.json`, trasy, konta i dane z seedów), pokrycie kategorii Kroku 2, przypadki „obchodzące” znany defekt, werdykty przeglądu (2b); każde P0/P1 architekt obala jednym poleceniem, zanim zleci korektę              |
| poprawki po recenzji i po bramie                                       | linia autora — brief korekty                                                                               | architekt nie edytuje pliku; wyjątek: pojedyncza fraza wskazana przez użytkownika na bramie                                                                                                                                         |
| brama (5.2–5.3)                                                        | architekt                                                                                                 | `qas.py table <plik>` → tabela dla użytkownika (z przeglądem i listą „Do usunięcia — [Removed]”); całego pliku architekt nie czyta — wyrywkowo przypadki `high`, te, których dotyczyła recenzja, i każdy `retire`                                                                                      |
| wysyłka i kontrola (6)                                                 | architekt, skryptem                                                                                       | `qas.py folders` → `qas.py push --limit 1` → `qas.py verify --only <klucz>` → `qas.py push` (te cztery pomijasz przy pustym `testCases`) → `qas.py update` → `qas.py retire` → **jedno pełne `qas.py verify` na końcu** (pośrednio tylko `verify --only`, bo pełne liczy niewykonane jeszcze wpisy jako różnice); adresy z wyniku `retire` idą do użytkownika |

Twarde:

- **Wysyłki nie robi żaden model.** Nie sesja; nie `wykonawca` (Sonnet przy przepisywaniu 45 przypadków do wywołań
  narzędzi wprowadził 7 literówek, 2026-09-27); nie `mechanik` (Haiku utworzył 20 poprawnych i 15 zmyślonych
  przypadków); nie Muse (nie ma żadnego MCP — właściciel, 2026-11-26). `qas.py` wysyła treść bajt w bajt
  z pliku, zapisuje `seq` po każdym przypadku
  i wznawia się po przerwie.
- **`push` nie tworzy duplikatów.** Przed każdym `create_test_case` uzgadnia stan z serwerem: przypadek o tym samym
  tytule w docelowym folderze z identyczną treścią przejmuje (`seq` z serwera), z inną treścią albo w dwóch
  egzemplarzach — zatrzymuje się. `create` po niepewnym wyniku (timeout, 5xx, odpowiedź bez `seq`) **nigdy nie jest
  ponawiany automatycznie** — exit 2 znaczy „przypadek mógł powstać: uruchom `push` ponownie”, a nie „ponów ręcznie
  narzędziem MCP”.
- **Korzeń projektu** (`ROOT` z Kroku 4b) `qas.py` ustala po tytule projektu z `get_project` — inne foldery najwyższego
  poziomu (w ZEB: „Programy klienta”) korzeniem nie są i ścieżka od nich jest odrzucana w `lint --context`
  i w `folders`. Brak korzenia → `folders` przerywa, chyba że podasz `--create-root`.
- Worker generujący **nie woła narzędzi zapisu** QA Sphere; kontekst bierze z `context.json` (Gemini wolno go
  uzupełniać odczytami MCP ze skalarnymi parametrami — `list_test_cases(search)`, `get_test_case`; Muse nie ma
  MCP, więc dane z QA Sphere — foldery, istniejące przypadki — których nie ma w `context.json`, dostarcza mu
  w briefie architekt).
- **Katalog roboczy zestawu**: `D:\projects\DTCode\_robocze\<numer>-qas\` — poza repo i poza
  scratchpadem sesji (scratchpad na C: jest niewidoczny dla workerów Gemini, a `agy` czyta tylko `D:\projects\DTCode`):
  brief, `context.json`, plik payloadów, raporty. Nigdy osobny folder w korzeniu `D:\projects\DTCode` — wspólny katalog
  `_robocze` sprząta architekt przy domknięciu (Krok 7), a zadania przerwane przed nim hook sesji
  (`~/.claude/bin/sprzatanie-robocze.mjs`: usuwa folder, w którym nic się nie zmieniło od 14 dni, chyba że w jego
  korzeniu leży plik `.zachowaj`).
- `qas.py` leży w katalogu skilla, obok `SKILL.md`: `scripts/qas.py` (lokalnie
  `D:\projects\DTCode\Claude_Skills\QA Sphere — Test Generator\scripts\qas.py`, w WSL `/mnt/d/…`). Klucz: zmienna
  `QASPHERE_API_KEY` albo wpis `qasphere` w `~/.claude.json`. Opis podkomend: `python qas.py --help`.
- **claude.ai** (bez workerów i bez skryptu): dotychczasowy przebieg Kroków 0–7 w jednym agencie, transport wg Kroku 0.
- Gdy skill czyta **worker jako specyfikację**: ta sekcja dotyczy go tylko zakazem zapisu — wykonuje Kroki 2–4c
  i zapisuje plik podglądu we wskazanej ścieżce, z `context.json` zamiast Kroków 1 i 4a. **Muse Spark (bez MCP)**
  przygotowuje wyłącznie plik podglądu JSON z `context.json` i danych, które architekt dał w briefie (foldery,
  istniejące przypadki); w pliku ustawia `transport: "mcp"` i treść w Markdown, bo publikuje architekt przez
  `qas.py`; docelową ścieżkę folderu zapisuje w pliku (Krok 5), a folder tworzy architekt skryptem po akceptacji
  podglądu. **Gemini A (ma MCP)** — bez zmian: wolno mu uzupełniać kontekst odczytami MCP z Kroku 4a.
