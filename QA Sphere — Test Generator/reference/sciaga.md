# Szybka ściąga — intencja → narzędzie

| Intencja                             | MCP `qasphere` (domyślnie)                                                                     | REST (zapasowo)                                              |
| ------------------------------------ | ---------------------------------------------------------------------------------------------- | ------------------------------------------------------------ |
| Lista / jeden projekt                | `list_projects` · `get_project(projectCode)`                                                   | `GET /project`                                               |
| Custom fieldy projektu               | `list_custom_fields(projectCode)`                                                              | `GET /project/{P}/custom-field`                              |
| Lista folderów                       | `list_folders(projectCode, limit: 100, offset, sortField, sortOrder)` — paginuj do `total`     | `GET /project/{P}/tcase/folders?limit=200`                   |
| Utwórz/uzupełnij foldery (ID liścia) | `upsert_folders(projectCode, folders: [{path: [ROOT, …], comment?}])` → `ids[][last]`          | `POST /project/{P}/tcase/folder/bulk`                        |
| Utwórz test case                     | `create_test_case(projectCode, folderId, type, title, priority, precondition, steps, tags, requirements?, links?, customFields?)` → `{id, seq}` | `POST /project/{P}/tcase`                                    |
| Duplikaty / co już jest              | `list_test_cases(projectCode, search?, folders?, tags?, include?: ["path","steps",…], limit ≤ 100)` · `count_test_cases(…)` | `GET /project/{P}/tcase?search=…`                            |
| Odczyt jednego                       | `get_test_case(projectCode, tcase: "<seq>", richTextFormat?: "html")`                          | `GET /project/{P}/tcase/{seq}`                               |
| Napraw pomyłkę                       | `update_test_case(projectCode, tcaseOrLegacyId: "<seq>", …)` — pełna podmiana list; kroki z odczytu bez `id`/`type`/`version`/`isLatest` | `PATCH /project/{P}/tcase/{seq}` (bez `type`)                |
| Wgraj plik (załącznik)               | **brak** — bajty tylko przez REST; przez MCP idzie sama referencja w `steps[].data[].file` (4d) | `POST /file` (multipart, pole `file`) · `POST /file/batch`   |
| Usuń test case / folder              | **brak** — napraw przez `update_test_case`                                                     | **brak** (`DELETE` → 404)                                    |
| Przenieś test case do innego folderu | **brak** — `update_test_case` nie ma `folderId`; wycofanie: `qas.py retire` (tag i prefiks `[Removed]`), usunięcie tylko w UI | **brak** — `PATCH` z `folderId` zwraca 200 i pole ignoruje (zmierzone 2026-10-13) |

Treść przez MCP w Markdown (recepta w 4c), przez REST w HTML. `priority`: `high|medium|low`. `type` tylko przy tworzeniu: `standalone`.

**Czego w MCP nie ma, choć jest w publicznym API.** 27 narzędzi serwera to **podzbiór** API, nie jego całość (ustalone 2026-09-22 z drzewa poleceń `qas-cli`). Poza MCP zostają: **upload plików** (`POST /file`), `audit-logs`, tworzenie projektu, test plany, klonowanie runu, log runu, edycja statusów i lista użytkowników. Potrzebujesz którejś z tych rzeczy → REST albo CLI, nie szukaj narzędzia MCP, którego nie ma.

**Dokumentacja QA Sphere czyta się jako Markdown** — do adresu strony docs dopisz `.md` (np. `https://qasphere.com/docs/api/upload_file.md`, `…/docs/cli/agent-skill.md`) i dostajesz czysty tekst zamiast HTML-a Next.js. Przy `>= 400` wróć do zwykłego adresu.
