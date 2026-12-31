---
name: qasphere-indeks
description: "QA Sphere (projekt ZEB) — foldery i zestawy testów, serwer MCP, pliki, brak DELETE, diakrytyki"
metadata:
  node_type: memory
  type: reference
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-11-03T22:19:57.496Z
---

**Tylko na wyraźne polecenie właściciela** — QA Sphere jest poza domyślnym przebiegiem od 2026-12-22 ([[qas-poza-workflow-piotr-mapa-pokrycia]]).

Podindeks MEMORY.md — jedna linia na wpis; pliki leżą w tym samym katalogu.

- [API QA Sphere niszczy diakrytyki — OBALONE 2026-09-22](qasphere-api-niszczy-diakrytyki.md) — REST i MCP trzymają UTF-8; mojibake był w kliencie; body z pliku, nie literał
- [API QA Sphere nie ma DELETE ani przeniesienia](qasphere-api-bez-delete.md) — PATCH ignoruje folderId (2026-10-13); wycofanie = tag i prefiks [Removed], usuwanie tylko w UI; filled tylko priority
- [Testy manualne w QA Sphere](qasphere-testy-zebrani.md) — projekt ZEB: foldery, zakresy seq, konta demo i pominięcia; Ustawienia 105 › 106–110, 114, 115 (PBI 1756–1762); przypadki opisują zachowanie poprawne, Bugi jako nieudane; folder 190 (seq 1853–1888) czeka na #2800, wstrzymanie/zakończenie programu tylko SQL
- [QA Sphere ma serwer MCP od Osnovy](qasphere-mcp-server.md) — `qasphere` w zakresie user; Markdown: `\n`=akapit, pusta linia tylko po liście; REST nie konwertuje MD; list_folders max 100; bez delete; skill v1.4 (blok kodu pod listą, kroki z odczytu przycięte); 2026-09-27: model przepisujący treść robi literówki → skrypt JSON-RPC z pliku; inline code traci spacje brzegowe; od 2026-09-29 trwały `scripts/qas.py` w Claude_Skills (skill v1.5: Spark pisze, sesja tylko brama i skrypt)
- [Pliki w QA Sphere i skill vendora do CLI](qasphere-pliki-i-cli.md) — SQL dla testera: upload REST `POST /file` + referencja w `steps[].data[].file`; MCP to podzbiór API; docs z `.md`
- [qas.py context bez treści przypadków](qas-context-bez-tresci-przypadkow.md) — przed v1.7 tylko tytuły; od v1.7 (13.10) `--review-folder` daje pełną treść w `existing`
- [Faktury w QA: odbierana skrzynka, nie example.test](qas-faktury-wymagaja-odbieranej-skrzynki.md) — 1633 × 1645 sprzeczne; data sprzedaży = czas zegara; dwie korekty; NIP z 1646
- [Zgoda na [Removed] ≠ nakaz retire](qas-zgoda-na-removed-to-nie-nakaz-retire.md) — ten sam cel testu → `update` (Krok 2b); brief nie narzuca werdyktu (Bug #2827, 35/153)
- [Skrypty SQL w QAS nie ruszają seedów](qas-skrypty-sql-nie-ruszaja-seedow.md) — stan „zakończony” = własny syntetyczny program; Stara Piekarnia celowo CLOSED; czytaj każdy UPDATE/DELETE przed recenzją
- [Skrypt cytatów: fałszywe „0 niedopasowanych”](qas-skrypt-cytatow-falszywe-zero.md) — `„”` jako `„`/`”` w pliku .py; wzorzec `{{name}}`→`.+?` pasuje do wszystkiego; sprawdź, że nazwa programu NIE pasuje
- [fetch z konsoli wymaga Authorization](qas-fetch-z-konsoli-wymaga-authorization.md) — token tylko w pamięci → goły fetch = 401; kopiuj nagłówek z Network; grep `fetch(` przy odbiorze (PBI #1633)
- [Offline w QA: najpierw otwórz widok online](qas-offline-wymaga-zaladowanego-widoku.md) — brak preloadingu; Offline przed 1. wejściem = błąd chunka, nie stan błędu listy (Bug #2550)
- [qas.py verify: fałszywe różnice](qas-verify-falszywe-roznice-po-bloku-kodu.md) — akapit po ```, autolink, `\_`, „01.”, kolejność requirements; przepis verify_norm2.py (0/64, Bug #2840) i lepszy verify_html.py (HTML, ciąg znaków, 9/9, Bug #2849); `~`→`\~` (Bug #2827)
- [Backtick w kodzie wierszowym rozbija Markdown](qas-backtick-w-kodzie-wierszowym.md) — PowerShell `n tylko w blokach ```; push --limit 1 → verify --only; limity minutowe wysyłką równoległą (Bug #2951)
- [Stan cyklu w tle: osiągalny mechanizm](qas-stan-cyklu-w-tle-osiagalny-mechanizm.md) — pusta kolejka = udany przebieg; zmienna PRE dopiero po ponownym wdrożeniu (PBI #3599)
- [Aktualizacja przypadku: od oryginału](qas-aktualizacja-od-oryginalu.md) — zmieniasz tylko wskazane zdania; difflib z context.json przed recenzją (Bug #3612: 7× P1 z przepisanych kroków)
- [Brief QAS: requirements zawsze](qas-brief-requirements-zawsze-z-work-itemem.md) — wpis Bug/PBI w każdym przypadku zestawu + hasło w warunku
