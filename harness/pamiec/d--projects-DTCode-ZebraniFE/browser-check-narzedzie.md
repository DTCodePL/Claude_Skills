---
name: browser-check-narzedzie
description: "browser-check w Claude_Skills — deterministyczne zrzuty 2×2 (matrix) i przejścia z Jev (flows) zamiast workera z Playwright MCP; stan, wynik PoC i warunki integracji ze skillem"
metadata:
  node_type: memory
  type: project
  originSessionId: 6a495ec9-9727-4fe8-955d-6b193ffdb3a3
  modified: 2026-12-20T17:43:08.417Z
---

`D:\projects\DTCode\Claude_Skills\browser-check\` (Node 26, ESM, Playwright 1.63 na kanale `chrome`, `@typesafe-ai/sdk`) powstał 2026-10-04 na prośbę użytkownika: końcowe sprawdzenie w przeglądarce w `/implement-ado-feature-zebrani` ma być szybsze i tańsze. **Użytkownik nie chce testów E2E w repo produktu** (zajmuje się nimi ktoś inny), więc narzędzie leży poza repo aplikacji i scenariusze JSON są artefaktem sesji, nie testami projektu.

- `matrix`: logowanie formularzem, zrzuty trasa × viewport × motyw bez modelu, motyw kliknięciem + reload, `report.json`. Exit 0/1/2.
- `flows`: kod wylicza elementy strony, Jev wybiera akcję z listy, wynik rozstrzygają deterministyczne asercje. NEED_FALLBACK przy niskiej pewności → worker z Playwright MCP.
- PoC 2026-10-04, te same 5 przejść właściciela: Jev 5/5 PASS w 17,9 s z logowaniem, ~17,7k tokenów Jev (≈0,0007 $); Spark `xhigh` przez Playwright MCP 5/5 PASS w 149 s, 37 tur, 1,88 mln tokenów wejścia. Czyli ~8× szybciej, ~100× mniej tokenów i poza abonamentami. Słabość: cel musi nazywać drogę słowami interfejsu.
- Analiza innych miejsc na Jev w skillu (J1–J6): poza `flows` zysk mały. J1 (eskalacja high-stakes) ewentualnie dopiero po deterministycznej liście ścieżek z niezmiennikami.

**Stan (2026-10-04):** odebrany po 3 rundach recenzji (Spark → Codex Sol `high` ×2 → Spark), niescommitowany (`?? browser-check/`). Przejście bliskie progu pewności 0,75 bywa niestabilne (0,73–0,79 na tym samym stanie) — NEED_FALLBACK to oczekiwana droga do workera z MCP, nie błąd. Recenzent Codex znalazł w trybie flows fałszywe PASS (origin, koniunkcja asercji) i wycieki PII do Jev, których Spark w fali 1 nie szukał — przy kodzie maskującym/rozstrzygającym wynik recenzja musi wprost wymieniać te klasy.

**Why:** do 2026-10-04 zrzuty 2×2 robił po każdej fali worker zewnętrzny przez Playwright MCP — drogo w kontekście (reguła 15) i wolno.

**How to apply:** od 2026-10-04 wdrożone za zgodą użytkownika — skill v5.16 (Faza 1: scenariusz jako specyfikacja odbioru, `testData` syntetyczne, bez akcji z zapisem z listy high-stakes; Faza 3: architekt stawia FE/BE, uruchamia narzędzie, czyta PNG i błędy konsoli/sieci, triażuje wynik; worker MCP przy `NEED_FALLBACK`/`LOOP`/niewyjaśnionym FAIL), reguła 15 globalnego CLAUDE.md i sekcja wspólna („Browser checks — `browser-check` first”). Pokrewne: [[jev-typesafe-sdk-fakty]], [[zebrani-refresh-token-jednorazowy-rotowany]], [[zebrani-przelacznik-motywu-na-mobile-w-menu]], [[playwright-mcp-dzieli-karte-miedzy-agentami]].
