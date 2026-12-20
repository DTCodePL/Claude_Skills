# Krok 5 — Podgląd jako plik JSON i BRAMA potwierdzenia

Zanim cokolwiek polecisz do QA Sphere:

1. Zapisz **wszystkie payloady** do pliku `qasphere-payloads-<PROJECT>-<slug-feature>.json` w **katalogu roboczym zestawu** `D:\projects\DTCode\_robocze\<numer>-qas\` (nie w repo ani w scratchpadzie sesji):
   ```json
   {
     "project": "ZEB",
     "transport": "mcp",
     "richTextFormat": "markdown",
     "folderPath": ["Zebrani.pl", "Klienci właściciela", "Lista i filtry (PBI 1574)"],
     "folderId": null,
     "customFieldsUsed": ["automation"],
     "coverage": { "covered": ["happy path", "walidacja", "..."], "skipped": ["wydajność — brak paginacji w widoku"] },
     "testCases": [ { "...": "pełny argument create_test_case bez projectCode i folderId" } ]
   }
   ```
   `folderId` uzupełnia dopiero Krok 6 po `upsert_folders`.
   - **Kilka folderów** w jednym zestawie: zamiast `folderPath`/`folderId`/`folderComment` pole
     `"folders": [{ "key": "lista", "path": ["Zebrani.pl", "…"], "comment": "…", "folderId": null }]`, a każdy
     przypadek niesie `"folderKey": "lista"`. Dokładnie jeden z tych wariantów na plik.
   - Każdy przypadek dostaje krótki, unikalny **`key`** (np. `A1`, `B4`) — po nim `qas.py` wznawia, filtruje
     (`--only`) i raportuje. `seq` i `id` dopisuje wysyłka.
   - **Poprawki istniejących przypadków** w tym samym pliku:
     `"updates": [{ "seq": 1051, "reason": "…", "args": { <argumenty update_test_case bez projectCode i tcaseOrLegacyId> } }]`
     — reguły pełnej podmiany z Kroku 6.4 obowiązują w `args`.
   - **Przegląd istniejących (Krok 2b)** w tym samym pliku:
     `"review": [{ "seq": 1051, "verdict": "keep|update|retire", "reason": "…" }]` — po jednym wpisie na każdy przypadek
     z `existing[]`; `update` ma swój wpis w `updates[]`, `retire` — w
     `"retire": [{ "seq": 1052, "title": "…", "reason": "…", "replacedBy": ["A3", "1060"] }]` (`done` dopisuje
     `qas.py retire`). `qas.py lint --context` pilnuje, żeby każdy przypadek z zakresu miał werdykt, a werdykty
     zgadzały się z `updates[]` i `retire[]`. Gdy zestaw nie ma nowych przypadków (`testCases` puste), folder jest
     zbędny.
2. Pokaż userowi: **ścieżkę pliku**, **projekt docelowy**, **ścieżkę folderu** i **tabelę** (nr, tytuł, priorytet, tagi) oraz liczbę i listę kategorii pokrycia objętych / świadomie pominiętych — a z przeglądu: ile przypadków zostaje, ile idzie do aktualizacji i **listę „Do usunięcia — [Removed]” z powodami** (wszystko daje `qas.py table`).
3. Zapytaj o akceptację/poprawki. Poprawki nanoś **w pliku**. Twórz, aktualizuj i oznaczaj `[Removed]` **dopiero po „ok"** — akceptacja obejmuje każdy wpis `retire` z osobna.

> Plik oddziela **generowanie** (praca tekstowa — Kroki 2–4c wykonuje worker, z tym skillem jako specyfikacją
> i `context.json` z `qas.py context`) od **wysyłki** (Krok 6 — skrypt `qas.py` w Claude Code, MCP albo `curl`
> w claude.ai). Kto co robi: plik `reference/podzial-pracy.md`.
