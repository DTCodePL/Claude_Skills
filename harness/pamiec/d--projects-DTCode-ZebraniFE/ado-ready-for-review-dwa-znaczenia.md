---
name: ado-ready-for-review-dwa-znaczenia
description: "Stan Buga „Ready for Review” w ADO Zebrani ma dwa znaczenia — rozróżniaj po stanie taska Fix, zanim uznasz Buga za naprawionego"
metadata:
  node_type: memory
  type: reference
  originSessionId: f7a449ec-5795-4edc-b072-e76f58091bd5
  modified: 2026-11-03T22:21:51.180Z
---

W ADO Zebrani.pl stan Buga `Ready for Review` oznacza dwie różne rzeczy:

- **Bug zgłoszony przez QA (Piotr), czeka na dev** — task `Fix` w `To Do`, Bug bez przypisania. Przykład: #2633 („Bug RFR bez assignee, Fix2634/Retest2635 To Do”).
- **Bug po udanym reteście, czeka na ręczne Done Piotra** — `Fix` i `Retest` w `Done`. Przykład: #2498 („Retest2500 → Done; Bug2498 → Ready for Review/Piotr”).

Stan 2026-10-25: ~33 Bugi `Ready for Review` miały `Fix` w `To Do`, a ~60 PBI stało w `QA Blocked`, bo czekało na te poprawki („Wznowienie po manualnym Done Piotra wszystkich Related Bugów”).

**Bug w `QA Blocked` z `Fix` w `Done` to stan zaległy, nie docelowy:** 2026-11-03 właściciel kazał przestawić takie Bugi na `Ready for tests` (15 sztuk, przypisanie do Piotra bez zmian, Retest zostaje `To Do`). PBI w `QA Blocked` nie ruszałem — wracają po ręcznym Done Piotra na ich Bugach.

**How to apply:** przy przeglądzie backlogu nie filtruj `Ready for Review` jako „zrobione”. Szukaj otwartych tasków `Fix` (WIQL: Task, tytuł zawiera `Fix`, stan ≠ Done) i grupuj ich Bugi po rodzicu, czyli PBI w `QA Blocked`. Inne stany Buga: `QA Blocked` (poprawka zrobiona, retest zablokowany), `Conflict` (rozbieżność do decyzji).
