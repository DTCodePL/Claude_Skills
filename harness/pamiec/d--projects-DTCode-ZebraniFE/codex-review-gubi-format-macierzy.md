---
name: codex-review-gubi-format-macierzy
description: "`-Mode review` Codexa oddaje tylko swój schemat (findings / overall_correctness) — macierz 4c, audyt SCSS i sekcja „What do you consider wrong” z briefu przepadają"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 607dbce4-70fc-424d-8b96-b08d570d25f9
  modified: 2026-11-04T11:28:52.364Z
---

Codex uruchomiony przez wrapper z `-Mode review` (`codex exec review` z własnymi instrukcjami) kończy przebieg zawsze w formacie wbudowanym. Na konsolę trafia zdanie podsumowania (i ewentualnie „Full review comments” z `[P0–P3] tytuł — plik:linia`). Wynik strukturalny jest tylko w rolloucie sesji: `~/.codex/sessions/RRRR/MM/DD/rollout-*-<workerSessionId>.jsonl`, zdarzenie `ExitedReviewMode` → `review_output` {findings, overall_correctness, overall_confidence_score}. Każdy inny format zamówiony w briefie przepada.
- PBI #1806 (2026-10-23, przegląd 4c): znaleziska przyszły jako komentarze P2, a macierzy z liczbami `zgodne` na sekcję nie było.
- PBI #2892 (2026-11-04, recenzja + audyt SCSS w jednym briefie): `findings: []` i jedno zdanie. Audytu „zastąpić / wydzielić / zostawić” oraz sekcji „What do you consider wrong” nie było, więc audyt trzeba było zlecić ponownie (Spark `max`, `-Access read`).

**Why:** skill wymaga macierzy i raportu audytu per plik właśnie po to, żeby dowodziły pokrycia. Tryb review tego nie oddaje, a dopytanie zużywa najmniejszą pulę (Plus).

**How to apply:** Na `-Mode review` zlecaj wyłącznie recenzję znalezisk (także bramki końcowe — ich format to właśnie znaleziska). Audytu SCSS, przeglądu 4c ani niczego z własnym formatem wyniku nie dokładaj do tego samego przebiegu. Zleć je osobno linii, która oddaje treść modelu bez przeformatowania (Spark/Gemini `-Access read`), albo sprawdź w skillu `external-workers`, czy `-Mode exec` ma wariant tylko do odczytu. Gdy review zwraca samo zdanie, wynik i pewność odczytasz z rolloutu. Powiązane: [[codex-exec-review-uncommitted-bez-promptu]].
