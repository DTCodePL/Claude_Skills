---
name: spark-mcp-gubi-tablice-parametrow
description: "Mostek MCP Sparka (muse) gubi parametry-tablice najwyższego poziomu — upsert_folders/create_test_case/list_test_cases(folders) w QA Sphere padają; wysyłkę test case'ów rób z sesji Claude albo subagenta Claude"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-29T13:31:48.434Z
---

Zmierzone 2026-09-27 (PBI #1756): Spark z `-Access write` miał wysłać 45 zatwierdzonych test case'ów do
QA Sphere przez serwer MCP `qasphere`. Każde wywołanie z parametrem-TABLICĄ na najwyższym poziomie
(`upsert_folders.folders`, `list_test_cases.folders`, `count_test_cases.folders`, a więc i
`create_test_case.steps/tags`) padało; parametry skalarne i obiekty (`customFields: {…}`) przechodziły.
Odtworzone 4/4, niezależnie od treści. Spark słusznie się zatrzymał — obejście REST-em zapisałoby
Markdown dosłownie (REST nie konwertuje MD do HTML).

**Why:** tekstowa część pracy (generowanie payloadów) na Sparku jest tania i dobra, ale wysyłka wymaga
działającego transportu; próba na Sparku to stracony przebieg.

**How to apply:** generowanie test case'ów → Spark (plik JSON podglądu); **wysyłka** → od 2026-09-29 wyłącznie
skrypt `qas.py` ze skilla `qasphere-test-generator` v1.5 (JSON-RPC z pliku, uruchamia architekt) — nie sesja
i nie `wykonawca`: Sonnet przy przepisywaniu treści do wywołań narzędzi robił literówki. **NIE `mechanik` (Haiku):**
tego samego dnia przy 45 wywołaniach utworzył 20 poprawnych, a potem 15 WYMYŚLONYCH przypadków z nowymi
tagami (seq 898–912, ZEB) i pominął resztę — bez usuwania w QA Sphere naprawa to pełne `update_test_case`.
Po każdej wysyłce porównuj skryptem tytuły z plikiem po `seq`, zanim uznasz ją za zakończoną.
Dotyczy prawdopodobnie każdego serwera MCP w muse z parametrami-tablicami — sprawdź sondą przed zleceniem.
Pokrewne: [[qasphere-mcp-server]], [[qasphere-testy-zebrani]].
