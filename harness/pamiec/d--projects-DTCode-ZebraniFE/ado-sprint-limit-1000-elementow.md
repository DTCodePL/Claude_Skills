---
name: ado-sprint-limit-1000-elementow
description: "ADO Zebrani — Sprint 1 przekroczył ~1000 elementów i przestał się otwierać; iteracje bez dat (stan 2026-11-02), propozycja podziału na 2-tyg. sprinty"
metadata:
  node_type: memory
  type: project
  originSessionId: ce003fc2-8f9d-4b10-8370-6f97ec8066b5
  modified: 2026-11-02T11:19:49.822Z
---

2026-11-02: w `Zebrani.pl\Sprint 1` było 1174 elementów (PBI/Bug + taski FE/BE/DB/Figma/Manual/E2e, do tego 20 Feature i 6 Epic) i widok sprintu w ADO przestał się otwierać. Sprint 1–6 i `E2e Sprint` nie mają dat, więc `@CurrentIteration` nie działa (domyślną iteracją zespołu wychodził `E2e Sprint`). Skille ADO (Zebrani, a także UstawoŻerca i TachoPing) wpisują na sztywno `Sprint 1`.

Propozycja dla Damiana (czeka na decyzję): sprinty 2-tygodniowe od pon. 24.08 (Sprint 6 = 02–13.11), jednostka PBI/Bug przenoszona razem z taskami do sprintu, w którym skończył się jej dev; dev w toku → bieżący sprint, nierozpoczęte oraz Epic/Feature → korzeń `Zebrani.pl`; QA działa na tablicy PBI, nie per sprint.

**Why:** każdy PBI to ~7 elementów, więc stały sprint zapełnia się w ~3 miesiące.
**How to apply:** zanim utworzysz element w ADO, sprawdź, czy konwencja sprintów już się zmieniła (teamsettings/iterations?$timeframe=current), zamiast wpisywać `Sprint 1` z pamięci. Powiązane: [[ado-mcp-niedostepny-w-claude-code]].
