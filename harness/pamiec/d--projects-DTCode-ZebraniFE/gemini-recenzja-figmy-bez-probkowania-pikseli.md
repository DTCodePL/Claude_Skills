---
name: gemini-recenzja-figmy-bez-probkowania-pikseli
description: Recenzja makiet Figmy przez Gemini Neon — brief musi zakazać analizy pikseli zrzutów; inaczej krąży bez raportu
metadata:
  type: feedback
---

Recenzja Figmy przez Gemini 4 Neon `high` (konto A, 21.12.2026, PBI #3891) bez zakazu analizy pikseli zrobiła 187 kroków próbkowania kolorów ze zrzutów i nie oddała raportu. Drugi przebieg z jawnym zakazem („oceniaj zrzut wzrokowo, kolory i kontrast czytaj z właściwości węzła i zmiennych przez get_metadata / get_design_context, nie licz pikseli”) skończył w 24 min z trafnym P0.

**Why:** Neon traktuje kontrast jako zadanie pomiarowe i pisze skrypty na PNG zamiast czytać `fills` i zmienne.

**How to apply:** każdy brief recenzji Figmy dla Gemini (i innych linii bez Figmy w kontekście) zawiera zakaz analizy pikseli, listę węzłów do sprawdzenia i ścieżkę zapisu zrzutów. Pokrewne: [[gemini-recenzent-zmysla-testy-i-linie]], [[figma-description-tylko-na-komponentach]].
