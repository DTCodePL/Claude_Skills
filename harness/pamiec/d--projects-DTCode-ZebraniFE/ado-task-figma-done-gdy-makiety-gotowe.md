---
name: ado-task-figma-done-gdy-makiety-gotowe
description: "Przy domykaniu PBI w ADO task „Figma” ustawiaj na Done razem z taskami FE/BE/DB, gdy makiety już istnieją — otwarte zostają tylko Manual tests i E2e tests"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f0e47b4c-5c1f-4c5b-9b00-b6a56b66ad2d
  modified: 2026-09-15T19:36:03.309Z
---

Skill `implement-ado-feature-zebrani` (Faza 6) każe zostawiać taski Figma / Manual tests / E2e tests
otwarte. Właściciel skorygował to 2026-09-15 przy PBI #2114: **task „Figma” ma być `Done`**, jeśli
makiety zostały już zbudowane (zwykle są gotowe przed implementacją i wpisane w opis taska).

**Why:** task Figma opisuje pracę projektową, która jest skończona, zanim ruszy kod; „do przeglądu
testera” z jego opisu nie czyni go zadaniem testowym — test manualny ma własny task.

**How to apply:** w batchu zamykającym PBI ustaw `Done` na FE/BE/DB **i Figma — ale dopiero po
sprawdzeniu w pliku Figma** (`get_metadata`/`get_screenshot` na node-id z opisu taska), że każda
obiecana kompozycja istnieje; opis taska ani link w PBI nie są dowodem. Brakuje czegoś → task zostaje
otwarty z komentarzem, czego nie ma. Otwarte zostawiaj wyłącznie „Manual tests” i „E2e tests”. PBI bez
UI → Figma `Rejected` z komentarzem. Zapisane w skillu `implement-ado-feature-zebrani`, Faza 6 pkt 2
(edycja 2026-09-15).
