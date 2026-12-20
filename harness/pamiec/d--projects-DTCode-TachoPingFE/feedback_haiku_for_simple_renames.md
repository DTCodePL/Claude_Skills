---
name: feedback_haiku_for_simple_renames
description: "Mechaniczne rename'y / masowe aktualizacje using deleguj do agentów na modelu Haiku"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: e499504a-2860-4156-b4ef-8030a34ac284
---

Do prostych, mechanicznych zadań (rename typów/namespace'ów, masowa aktualizacja `using` w dziesiątkach
plików, find-replace) **deleguj do agentów na modelu `haiku`** (Agent tool, `model: "haiku"`) — tańsze i szybsze
niż robienie tego głównym modelem.

**Why:** takie zmiany są schematyczne i nie wymagają rozumowania; główny (drogi) model marnuje się na nie.

**How to apply:** ja (główny model) podejmuję decyzje projektowe (docelowe namespace'y, plan przeniesień) i robię
weryfikację (build/testy/format); Haiku wykonuje seryjne edycje wg precyzyjnej listy plików. Powiązane:
[[feedback_subagent_cost_discipline]], [[project_pbi1064_be_architecture_execution]] (Faza E re-namespace).
