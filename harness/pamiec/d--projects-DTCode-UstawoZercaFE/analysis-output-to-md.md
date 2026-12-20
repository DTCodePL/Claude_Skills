---
name: analysis-output-to-md
description: Business/feasibility analyses of ideas from regulations must always be delivered as an .md file
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 4671eb0d-73ec-4d9c-9d70-d1ede551bf46
---

Gdy robię dogłębną analizę wykonalności/opłacalności pomysłu (te generowane z aktów prawnych DU/UE w UstawoŻerca — pełny werdykt ROBIĆ/NIE ROBIĆ + 11 sekcji + załącznik z poprawkami reguł), wynik ZAWSZE musi trafić do pliku `.md` (np. w scratchpadzie), a nie tylko do czatu — i wysłać go userowi przez SendUserFile.

**Why:** user nie ma jak skopiować długiej odpowiedzi z terminala/czatu; potrzebuje gotowego pliku do wklejenia z powrotem do narzędzia i do archiwum.

**How to apply:** po skończeniu analizy Write całość do `analiza-<slug>.md` w scratchpadzie i od razu SendUserFile (display: attach). Rób to domyślnie, bez pytania. Format zgodny z promptem zadania (tytuł `#`, werdykt pogrubiony na górze, sekcje `##`).
