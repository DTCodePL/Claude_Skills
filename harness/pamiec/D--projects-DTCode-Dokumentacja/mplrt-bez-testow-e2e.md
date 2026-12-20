---
name: mplrt-bez-testow-e2e
description: "MPLRT nie ma testów E2E — taski „E2e tests” się nie tworzy, a otwarte zamyka jako Rejected"
metadata:
  node_type: memory
  type: project
  originSessionId: 5ae683bf-8f49-423f-8a0b-480b8fbc862c
  modified: 2026-12-16T13:32:27.991Z
---

W MPLRT nie robimy testów E2E (Damian, 16.12.2026). Tego dnia zamknąłem jako Rejected wszystkie 58 otwartych tasków „E2e tests” (z notatką w historii).

**Why:** decyzja właściciela; taski E2e zostawały w To Do u Piotra pod zamkniętymi PBI i zaśmiecały backlog.

**How to apply:** przy nowym PBI w MPLRT nie zakładaj taska „E2e tests” (skill `azure-devops-mplrt` od wersji 1.2 tworzy 5 tasków bez E2e, commit Claude_Skills `130e928`); przy domknięciu PBI nie licz E2e do Definition of Done. Testy manualne (QA Sphere) i jednostkowe zostają. Zob. [[ado-opisy-tylko-pbi]].
