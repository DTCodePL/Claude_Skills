---
name: eurlex-integration-analysis-pbi1261
description: "EUR-Lex/CELLAR second-source integration analysis for PBI #1261 — where the doc lives + load-bearing verified facts"
metadata: 
  node_type: memory
  type: project
  originSessionId: 71e0e1e7-7f68-46fb-b097-577e3f5fccb5
---

Architektura wpięcia dziennika UE (EUR-Lex/CELLAR/ELI) jako 2. źródła aktów obok DU. Deliverable: **`d:\projects\DTCode\UstawoZercaBE\docs\analiza-integracja-eurlex.md`** (14 sekcji, PL, napisany 2026-07-10/11, tylko analiza — zero zmian w kodzie). PBI #1261 = dziennik UE; **PBI #1262 = dzienniki resortowe (Monitor Polski)** — tanie po #1261, bo abstrakcja `Source`/`IActRouter` będzie gotowa (ELI Sejmu ma `Publisher="MP"`).

**Werdykt:** GO fazowo, współdzielone `LegalActs`/`ActScans`/`ActScanHits` + dyskryminator `Source` (0=DU,1=EurLex), nie osobne encje. Silnik jest źródło-agnostyczny; różnica tylko na krawędziach: ingestion + router.

**Fakty zweryfikowane w tej sesji (kosztowały research, nie zgadywać ponownie):**
- **Prompt caching I Anthropic Message Batches JUŻ DZIAŁAJĄ na prod** — `AiPipeline:Batch:Enabled=true`, `AiUsageLog.CachedInputTokens` niezerowe (Opus 353k, Sonnet 223k w oknie 6 dni). Tech-dług „Batch API" realnie = tylko **Gemini** (streszczenie, najtańszy krok → domknięcie daje grosze). Netto oszczędności po stronie DU ≈ $0.
- **Baseline kosztu DU (prod AiUsageLog, 114 skanów, lipiec 2026):** eskalacja do Opusa = **93,6% kosztu** ($4,43/$4,73), wskaźnik eskalacji 58,8% (67/114). Steady-state ~$4–5/mies, budżet $20. Główny lewar kosztu = próg eskalacji `MinEscalationSeverity=2` + parking.
- **API Sejmu (ELI) ma pole `directives[]`** (address/title/date) + `references` + `keywords` → korelacja tor B (dyrektywa UE ↔ polska transpozycja) automatyzowalna OD STRONY DU. Endpoint DU: `GET api.sejm.gov.pl/eli/acts/DU/{rok}` (już używany przez `SejmApiClient`).
- **CDM (CELLAR) NIE ma własności „date of application"** — tylko `cdm:resource_legal_date_entry-into-force`, `cdm:work_date_document`. Bramka dojrzałości musi być LLM-wspomagana (data stosowania z Gemini/streszczenia, nie z metadanych).
- **CELLAR SPARQL:** `https://publications.europa.eu/webapi/rdf/sparql`; treść PL przez REST `publications.europa.eu/resource/cellar/{id}` + `Accept-Language: pol`. OJ od 1.10.2023 publikowany per-akt (`OJ L, 2023/NNNN`). Wolumen 2024: 2 589 aktów (132 rozp., 51 dyrektyw, 489 decyzji Rady, 1 050 wykonawczych=drobnica).
- Następna migracja: `Script00037` (DDL), `Script90006` (seed). `AiUsageLog` NIE ma kolumny źródła — trzeba dodać `Source`.

**Runda 2 (empiryczna + adwersaryjna, sekcja 15 dokumentu) — korekty load-bearing:**
- **Pass-through routera ≈ 85%, NIE ~15%** (zmierzone na 61 realnych aktach OJ L; pierwotnie pomylony wskaźnik dropu z pass-through). → realny koszt UE **~$10–13/mies**, nie $3–5; podnieść `MonthlyBudgetUsd` 20→35–40.
- **4 dziury krytyczne (zweryfikowane w kodzie):** K1 = NIE reużywać Position/Year na CELEX (kolizja ze źródło-ślepym UX_LegalActs_Position_Year + GetExistingPositionsAsync → cicha utrata aktów DU; użyć nullable/Source w kluczu). K2 = osierocona nowelizacja (stop-the-clock aktu sprzed daty granicznej → no-op + N6 chowa zmianę). K3 = bramka dojrzałości NIE działa przed Gemini (data stosowania tylko ze streszczenia; entry-into-force za wczesny → mega-akty nieparkowane) → musi być DWUETAPOWA. K4 = false-negatives blocklisty niewykrywalne (raport widzi tylko survivorów) → ALL-match + canary.
- **Realne własności CDM (live SPARQL):** `cdm:work_date_document`, `cdm:resource_legal_id_celex`, `cdm:work_has_resource-type`(REG/REG_DEL/REG_IMPL/DEC), `cdm:resource_legal_id_sector`, `rdf:type cdm:official-journal-act`. `cdm:resource_legal_published_in_official-journal` NIE istnieje.
- **Sejm `directives[].address` = CELEX** (potwierdzone live: DU/2024/928 → 32019L1937); pole zawiera też rozporządzenia (GDPR) — czytać literę typu.
- **Rozmiary aktów:** 8k–190k tok (rozrzut 23×, MiCA największy 190k), żaden >300k cap; „3–5× DU" błędne. Strip recitali: marker `PRZYJMUJE NINIEJSZE ROZPORZĄDZENIE:` przed Art.1 (HTML); surowy Formex wymaga nagłówka `Accept: …mtype=fmx4`.
- **N5 web_search = $10/1k wyszukiwań, dziś nielogowane** (AiUsage bez pola, idzie pod Step=Judge) → niewidoczne w /ai-usage/summary; ~$16/rok.
- Reguła: sekcja 15 wiąże tam, gdzie sprzeczna z sek. 1–14.

Kontekst pipeline w [[ustawozerca-ai-pipeline-progress]]. Prod DB read-only w [[mikrus-prod-db-access]].
