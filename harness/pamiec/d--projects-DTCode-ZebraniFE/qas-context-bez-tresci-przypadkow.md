---
name: qas-context-bez-tresci-przypadkow
description: "qas.py context zapisuje istniejące przypadki bez treści (tylko seq/tytuł/folder/priorytet/tagi) — sprawdzenie updates[] wymaga get_test_case"
metadata:
  type: reference
---

`qas.py context --project ZEB --search … --out context.json` zapisuje istniejące przypadki
**tylko jako `seq`/`title`/`folderId`/`priority`/`tags`** — bez warunków wstępnych, kroków
i oczekiwanych wyników (zmierzone 2026-10-12, zestaw #2372, folder Ustawienia 105).

Skutek: brief „sprawdź w `context.json`, czy treść przypadku X stała się nieprawdziwa”
jest niewykonalny z samego pliku. Gemini-autor sam dociągnął treść przez MCP
`get_test_case` i miał rację, ale Spark-recenzent (`-Access read`) zgłosił to jako P1
„puste `updates[]` bez dowodu” — obalone dopiero odczytem architekta.

**How to apply:** w briefie autora i recenzenta zestawu, który może dotykać istniejących
przypadków, wypisz ich `seq` i każ pobrać treść `get_test_case` (autor ma MCP przy
`-Access write`); recenzentowi bez MCP dołącz treść tych przypadków do briefu albo do
osobnego pliku w katalogu zestawu. Drugi błąd briefu z tej samej sesji: „konta i hasła
wyłącznie z seedów” — `klient.demo` / `Zebrani-Klient1!` nie jest w seedzie (patrz
[[zebrani-konta-demo-w-skryptach-seed]]), więc podaj źródło hasła wprost.
