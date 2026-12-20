---
name: qas-zgoda-na-removed-to-nie-nakaz-retire
description: "Zgoda właściciela na [Removed] nie rozstrzyga update vs retire — przy tym samym celu testu Krok 2b każe update; nie narzucaj retire w briefie autora"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 7c3adc3f-d75e-46e0-985a-992148ee2e2c
  modified: 2026-11-02T01:25:31.880Z
---

Bug #2827 (2026-11-02): brief autora QA Sphere (Spark) narzucił `retire` dla ZEB/35 i ZEB/153 „z góry”, bo właściciel zgodził się na `[Removed]` dla przypadków opisujących unieważnienie kodu przy powrocie. Recenzent innej rodziny (Gemini) słusznie wskazał Krok 2b skilla: ten sam cel testu (powrót do edycji numeru), zmieniona tylko asercja → `update`. Korekta przeniosła treść nowych B/C do `updates[]` dla 35/153 i zostawiła `retire` tylko dla 1432 (test usuniętego handlera — zachowania nie ma).

**Why:** `retire` + nowy przypadek tworzy bliźniaka w tym samym folderze, rozbija historię wykonań i zostawia rekord do ręcznego kasowania w UI; skill pomocniczy jest twardą bramką, zgoda właściciela tylko dopuszcza `[Removed]`, nie nakazuje go.

**How to apply:** w briefie autora QA Sphere podawaj zmianę zachowania i listę kandydatów, a werdykt `update`/`retire` zostaw Krokowi 2b; „zgoda z góry” na `[Removed]` zapisuj jako „dopuszczalne, jeśli Krok 2b da `retire`”. Powiązane: [[qasphere-api-bez-delete]], [[qas-verify-falszywe-roznice-po-bloku-kodu]].
