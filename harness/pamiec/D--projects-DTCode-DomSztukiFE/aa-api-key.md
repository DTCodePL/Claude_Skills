---
name: aa-api-key
description: "Klucz i endpoint API Artificial Analysis (dane do routingu silników — CI, II, Terminal-Bench, ceny); zapisany na wyraźną prośbę Damiana"
metadata:
  node_type: memory
  type: reference
  originSessionId: 07aa8298-f399-440c-9ea4-4fa6c30c80de
  modified: 2026-09-24T19:20:14.731Z
---

Artificial Analysis API: `GET https://artificialanalysis.ai/api/v2/language/models/free?page=N`,
nagłówek `x-api-key: aa_VWEcKsAOWeGWbMYJxAsFOCejTJrAFvro` (nowy klucz od 2026-11-24,
darmowy — endpoint Pro `/api/v2/language/models` daje 403; stary
`/api/v2/data/llms/models` daje 410 od 2026-11-05).

Klucz zapisany 2026-09-24 **na wyraźną prośbę Damiana** („weź go zapisz
w pamięci”) — wcześniej reguła brzmiała „klucz podaje w rozmowie, nie zapisuję”.
Nie wklejam go do repozytoriów, briefów workerów ani artefaktów.

Pola odpowiedzi, opóźnienie Coding Indexu nowych modeli i to, że koszt zadania
jest tylko na stronie modelu (nie w API) — pamięć ZebraniFE
[[aa-api-coding-index-nowych-modeli-opoznia-sie]].
