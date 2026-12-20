---
name: playwright-tylko-reczne-odtworzenie-bez-e2e
description: "TWARDE — Playwright tylko do „ręcznego” odtworzenia (worker z MCP, browser-check); żadnych testów E2E pisanych w kodzie repo produktu"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 6a495ec9-9727-4fe8-955d-6b193ffdb3a3
  modified: 2026-10-04T13:18:57.201Z
---

Damian 2026-10-04: „Testy PW żeby ‚manualnie’ odtworzyć są ok, nie chcę pisać testów w kodzie itd. E2E”. Playwright służy wyłącznie do odtworzenia i weryfikacji w przeglądarce: worker z Playwright MCP albo scenariusz `browser-check` (plik sesji). Testów E2E w kodzie repo produktu (spec Playwright, katalog e2e) nie piszemy — E2E prowadzi kto inny.

**Why:** podział pracy w zespole; testy E2E mają innego właściciela.

**How to apply:** czerwony test Buga to spec Vitest albo test xunit. Błąd widoczny tylko w przeglądarce dowodzi się wyjątkiem przeglądarkowym ze skilla `implement-ado-feature-zebrani` v5.17, w jednym z dwóch wariantów:
- błąd interaktywny: scenariusz `browser-check` z BEFORE wyłącznie `FAIL`/`MAX_STEPS` i AFTER `PASS` z `passedWithoutActions:false`, na niezmienionym scenariuszu (SHA-256);
- błąd czysto wizualny: worker MCP wykonuje tylko dowód BEFORE i AFTER z procedury `faza-3-etap.md` (wcześniej kroki 3 i 6 wycofanego `fix-devops-bug-zebrani`; `browser_evaluate` styl wobec tokenu, zrzuty 2×2), bez `lint:fix`, `format`, commitu i deployu.

W obu wariantach dowód i łatka wychodzą z różnych rąk; autor łatki nie wykonuje AFTER. Brief, plan ani recenzja nie proponują testu E2E w repo. Pokrewne: [[browser-check-narzedzie]].
