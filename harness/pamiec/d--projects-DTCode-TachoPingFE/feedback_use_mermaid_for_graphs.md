---
name: feedback-use-mermaid-for-graphs
description: "User wants diagrams/graphs in plans and docs written in Mermaid, not ASCII art"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7616459a-db63-48a2-91bb-f010b80f32aa
---

W planach i dokumentach wszystkie grafy/diagramy rysuj w **Mermaid** (bloki ` ```mermaid `), nigdy ASCII-art.

**Why:** User wprost poprosił („Do grafów używaj mermeid"); Mermaid renderuje się czytelnie w podglądzie planu/markdown, ASCII nie.
**How to apply:** Flowcharty przepływu, hierarchie (Epic→Feature→PBI), sekwencje, ERD → ` ```mermaid flowchart/sequenceDiagram/erDiagram `. Dotyczy plików planów (po polsku, [[feedback_plan_language]]) i opisów.
