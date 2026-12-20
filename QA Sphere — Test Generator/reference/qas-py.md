# Krok 6 — Utwórz test casy w QA Sphere (MCP)

> **W Claude Code cały ten krok robi `qas.py`** (`folders` → `push` → `update` → `retire`, potem jedno pełne
> `verify`; pośrednio tylko `verify --only`) —
> reguły niżej są zaszyte w skrypcie. `verify` pomija kolejność `requirements` i `links` oraz różnicę `\_`/`_`
> (artefakty odczytu, zmierzone 2026-12-01, MPL). Ręcznie, narzędziami MCP, wyłącznie w claude.ai albo gdy skryptu nie da się
> uruchomić — i wtedy po wysyłce porównaj **całą** treść z plikiem, nie tylko tytuły.

**`qas.py push` po exit 2** znaczy „przypadek mógł powstać”: uruchom `push` ponownie (uzgodni stan z serwerem i nie zdubluje przypadku). Nigdy nie ponawiaj tworzenia ręcznie narzędziem MCP — QA Sphere nie ma delete.

1. `upsert_folders` wg 4b → wpisz `folderId` do pliku.
2. Dla każdego elementu `testCases` po kolei: `create_test_case(projectCode, folderId, ...payload)` → odpowiedź `{ id, seq }`. Zapisuj `seq` i `id` przy elemencie w pliku (wznowienie po przerwie zaczyna od pierwszego bez `seq`).
3. Błędy przychodzą jako `isError` z JSON-em `{ httpStatus, message }`:
   - `400` → popraw payload (tytuł > 511, brak `folderId`, wartość custom fielda spoza `options[].value`) i ponów **ten** element; nie usuwaj `customFields` na ślepo — sprawdź wartość w `list_custom_fields`;
   - `429` → odczekaj 1 s, ponów;
   - `5xx` → ponów raz, potem zatrzymaj się i zgłoś, ile utworzono.
4. **Nie ma narzędzia delete.** Pomyłkę naprawia `update_test_case(projectCode, tcaseOrLegacyId: "<seq>", ...)`:
   - `steps`, `tags`, `requirements`, `links` to **pełna podmiana** — wysyłaj kompletne listy (kroki razem z `data`, inaczej dane przepadną);
   - **kroki i precondition wzięte z odczytu przytnij do pól wejściowych.** `get_test_case` i `list_test_cases` zwracają w krokach pola tylko do odczytu (`id`, `type`, `version`, `isLatest`), a `update_test_case` odrzuca całe wywołanie: `validating /properties/steps/items: unexpected additional properties ["type" "version" "id" "isLatest"]` (zmierzone 2026-09-23). Krok = `description`, `expected`, `data` (albo samo `sharedStepId`); pozycja `data` = `type`, `text`, `label`, `format`, `url`, `file`; precondition = `{text}` albo `{sharedPreconditionId}`. Walidacja pada **przed** zapisem — nic nie zmienia się częściowo, wystarczy poprawić argumenty i ponowić;
   - `customFields` to merge po kluczach; `title`, `priority`, `precondition` zmieniają się pojedynczo;
   - **nigdy nie wysyłaj `parameterValues`** (dotyczy szablonów; pusta tablica kasuje wygenerowane przypadki) ani `type`;
   - każdy update podbija `version` i nadaje krokom **nowe `id`** — nie opieraj logiki na `id` kroków.
   Zamiast prosić o ręczne sprzątanie w UI, **przerób błędny wpis na pierwszy prawdziwy test case** z zestawu.
5. **`[Removed]`** (wpisy `retire`, po akceptacji z Kroku 5): `qas.py retire` jako ostatni zapis, po nim jedno pełne
   `qas.py verify` całego pliku. Skrypt przed zapisem wymaga pełnego odczytu (tytuł i lista tagów); każdemu
   przypadkowi dodaje tag `[Removed]` i prefiks tytułu `[Removed] ` jednym `update_test_case` z samym `title`
   i pełną listą `tags` — treści nie zmienia i folderu nie rusza, więc oznaczenie da się cofnąć tym samym
   narzędziem. Usunięcie z rejestru zostaje człowiekowi w UI — API tego nie umie (Krok 2b); listę adresów
   z wyniku `retire` przekaż użytkownikowi.
