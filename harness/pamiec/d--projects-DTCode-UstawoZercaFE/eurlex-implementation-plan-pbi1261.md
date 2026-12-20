---
name: eurlex-implementation-plan-pbi1261
description: 3-plikowy plan implementacji integracji EUR-Lex (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: 2ac469c2-61a7-489d-9b11-67f2253e8888
---

Szczegółowy plan wdrożenia EUR-Lex jako 2. źródła aktów (obok DU) powstał 2026-07-11, oparty na [[eurlex-integration-analysis-pbi1261]]. Trzy pliki w `UstawoZercaBE/docs/superpowers/plans/`:
- `2026-07-11-integracja-eurlex-MASTER.md` — strategia, inwarianty DU, orkiestracja, decyzje D-1…D-15, mapa faz.
- `...-backend.md` — Fazy A–E, G (migracje 00037–00039+90006, cheap-first, bramka dojrzałości, router).
- `...-frontend.md` — Faza F (klon eu-acts) + Faza H (Figma, ostatnia).

**Model wykonania (życzenie użytkownika):** sesja koordynująca na **Fable** (rozdziela+recenzuje, `subagent-driven-development`), **Opus** implementuje złożone (migracje/silnik/router), **Sonnet** proste (klony FE, i18n, wiring). Uruchamiane „na noc", bez nadzoru → implementer nie zadaje pytań (decyzje pre-zablokowane).

**Kluczowe decyzje niewynikające z kodu:**
- **Cheap-first (§16) świadomie W ZAKRESIE także dla DU** — użytkownik jawnie autoryzował „pierw Sonnet, potem opcjonalnie eskalacja do Opusa". To zmienia produkcyjną ścieżkę batch → walidacja golden A/B PRZED uznaniem Fazy B za done.
- **„Nie wolno popsuć DU"** = paramount. Retrofit `AND Source=0` we WSZYSTKich zapytaniach DU-facing; poller świadomie źródło-ślepy; ingestion DU nietknięty (brak wymuszonego `IActRouter`).
- **FE:** osobne widoki `eu-acts` (klon wizualny DU, inne źródło), ale po oznaczeniu obiecujący/odrzucony reużywamy `ideas`/`rejected-ideas` + badge źródła (`ActSource`). Odczyty per źródło, zapisy współdzielone po `legalActId`.
- **Figma OSTATNIA** (Faza H) — user nie kontroluje w nocy. Mocki wrzucamy do DWÓCH pustych stron `471-570` i `471-569` (NIE do layoutu); layout `56-189` = baza (instancjonowany); do layoutu dodać nowy wariant `Page=Akty UE` (jak wariant „Odrzucone", [[figma-rejected-ideas-page]]).
- **Import historyczny UE od 2026-06-01** (wyrównany do DU `SejmApi.HistoryStartDate`), starsze ignorujemy, potem przyrostowo — NIE „zero backfillu" z analizy §2.3; jednorazowy bounded backfill łagodzony routerem+parkingiem+cheap-first (D-16).
- **Ta sama nazwa brancha `feature/1261-integracja-eurlex` na OBU repo** (FE+BE osobno).
- Kolejność: BE A→E → E6(API /eu-acts, odblokowuje FE) → G(golden) → FE F → Figma H.

Korekty §15/§16 analizy wiążą ponad §1–14 (K1 nullable Position/Year, K3 dwuetapowa bramka, W1 pola aktowe do SummarySchema nie pola_oceny, W8 CAS na statusach).

**STATUS 2026-07-12: CAŁA IMPLEMENTACJA GOTOWA** na branchu `feature/1261-integracja-eurlex` (oba repo), wykonana przez SDD (fable koordynator, opus/sonnet implementerzy, adwersaryjny review + fix per task — złapał realne bugi: A3 binding, B4 resume, C2 injection/SSRF, C3 obserwowalność, E2 cała atrybucja kosztu UE + N5-UE w batchu, E6 FK delete + stats, F6 date-only Z, F8→E6.1 nullable SourceActPosition/Year). Backend: Fazy A–E + G (migracje Script00037–00039 + Script90006). Frontend: F1–F12 (podstrona eu-acts klon, reuse widoków z badge źródła, dashboard koszt DU/UE). Figma: 10 ekranów §10.5 + wariant layoutu (Layout/Logged Page=Akty UE desktop 482:2/mobile 483:3314; ekrany na stronach 471:569/471:570; dashboard 244:181 zaktualizowany addytywnie).
**NIEZACOMMITOWANE NA MAIN** — wszystko na feature branchu, NIE deployowane.
**DEFERRED do przed-deployu (wymagają runtime LLM/billing):** B6 (walidacja golden A/B cheap-first — czy jakość nie spadła) + G2 (kalibracja progów dojrzałości/eskalacji UE na golden secie). Bez nich cheap-first jest zbudowany+zbudowany+zrecenzowany ale nie zwalidowany empirycznie. Ledger SDD: BE `.superpowers/sdd/progress.md`, FE tak samo.
