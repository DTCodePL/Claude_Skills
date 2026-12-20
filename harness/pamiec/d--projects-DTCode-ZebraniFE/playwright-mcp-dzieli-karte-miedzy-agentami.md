---
name: playwright-mcp-dzieli-karte-miedzy-agentami
description: "Subagenci Claude'a w jednej sesji dzielą JEDEN serwer Playwright MCP i kartę — równoległe briefy z przeglądarką kolidują; testerzy tylko Vitest/xunit, pomiary przez browser-check albo Spark pwcli"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 2ce2d431-cf36-4a5f-8977-ddd299b23db9
  modified: 2026-12-12T23:30:00.000Z
---

Playwright MCP to jeden serwer na proces Claude Code. `--isolated` rozdziela tylko procesy (Claude / Codex / Gemini), nie subagentów jednej sesji. Aktywna karta jest stanem globalnym.
- 2026-09-18 (PBI #1546/#1547): dwaj wykonawcy na portach 4300 i 4310 — karta „wskakiwała” na cudzy port; zrzut bez sprawdzenia adresu byłby fałszywym dowodem.
- 2026-12-12 (paczka bugów #3462): cztery briefy `tester` z pomiarami w przeglądarce puszczone naraz skończyły się bez ani jednego pomiaru — agenci klikali w cudze karty, logowali się w nich i zaznaczali cudze pola.

**Why:** AGENTS.md › „Browser checks” rozstrzyga to wprost: „Claude subagents take no screenshots”. Scenariusz `browser-check` uruchamia architekt (każde uruchomienie to osobna przeglądarka), a worker przeglądarkowy to Muse z `pwcli`, każdy z własną sesją `-s=<nazwa>`. Złamałem tę regułę, dając testerom pomiary wizualne.

**How to apply:**
- Brief `tester` ogranicza się do Vitest i xunit. Błąd czysto wizualny opisuje jako listę asercji (selektor, właściwość, oczekiwana wartość), bez przeglądarki.
- Pomiary BEFORE/AFTER: architekt przez `browser-check` (`matrix` z asercjami) albo Spark `high` z `pwcli` (`-MuseHost wsl -Access write`, osobny pusty katalog `-Repo` i osobna sesja na workera). Kilku workerów Spark naraz działa.
- Jeśli wyjątkowo subagent musi użyć Playwright MCP: tylko jeden naraz, przed każdym zrzutem `location.href`, port w raporcie.

Pokrewne: [[playwright-cli-pomiar]], [[zebrani-konta-demo-w-skryptach-seed]], [[rownolegle-sesje-w-jednym-repozytorium]], [[workerzy-indeks]]
