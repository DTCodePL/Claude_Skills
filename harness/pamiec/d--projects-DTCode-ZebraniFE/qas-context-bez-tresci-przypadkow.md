---
name: qas-context-bez-tresci-przypadkow
description: "qas.py context przed v1.7 zapisywał istniejące przypadki bez treści; od qasphere-test-generator v1.7 (2026-10-13) --review-folder zapisuje pełną treść w existing"
metadata:
  type: reference
---

Przed `qasphere-test-generator` v1.7 `qas.py context --project ZEB --search … --out context.json` zapisywał istniejące przypadki
**tylko jako `seq`/`title`/`folderId`/`priority`/`tags`** — bez warunków wstępnych, kroków
i oczekiwanych wyników (zmierzone 2026-10-12, zestaw #2372, folder Ustawienia 105).

**Od v1.7 (2026-10-13)** polecenie `qas.py context --review-folder` zapisuje w `existing` **pełną treść** przypadków, więc
różnicę `updates[]` wobec oryginałów da się policzyć z samego pliku (patrz [[qas-aktualizacja-od-oryginalu]]).
Zachowanie `context` bez `--review-folder` po v1.7 nie zostało tu sprawdzone — nie zakładaj w nim treści.

Skutek wersji sprzed v1.7: brief „sprawdź w `context.json`, czy treść przypadku X stała się nieprawdziwa”
był niewykonalny z samego pliku. Gemini-autor sam dociągnął treść przez MCP
`get_test_case` i miał rację, ale Spark-recenzent (`-Access read`) zgłosił to jako P1
„puste `updates[]` bez dowodu” — obalone dopiero odczytem architekta.

**How to apply:** kontekst dla zestawu, który może dotykać istniejących przypadków, generuj z `--review-folder`
i wskaż w briefie, że treść oryginałów jest w `existing`. Gdy kontekst powstał bez tej flagi (albo wersja `qas.py` jest starsza niż v1.7),
wypisz w briefie `seq` istniejących przypadków i każ pobrać treść `get_test_case` (autor ma MCP przy
`-Access write`); recenzentowi bez MCP dołącz treść tych przypadków do briefu albo do
osobnego pliku w katalogu zestawu. Drugi błąd briefu z tej samej sesji: „konta i hasła
wyłącznie z seedów” — `klient.demo` / `Zebrani-Klient1!` nie jest w seedzie (patrz
[[zebrani-konta-demo-w-skryptach-seed]]), więc podaj źródło hasła wprost.
