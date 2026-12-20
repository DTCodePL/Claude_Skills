---
name: brief-figma-rozpoznanie-zjada-kontekst
description: Brief ekranu dla Sonneta z „zinwentaryzuj ramki przez get_metadata” spalił 305 tys. kontekstu bez jednej linii kodu — w briefie podaj node id i każ brać zrzuty węzłów top-level
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-28T18:24:10.761Z
---

2026-09-28, etap 7 (PBI #1762), FE-E1: brief kazał Sonnetowi „zinwentaryzować (`get_metadata`) wszystkie ramki zakładki Program i wszystkie ramki z `Zasady`/`Prog`/…” na stronie `Logged/Settings` (`836:1979`). Wykonawca dobił do strażnika kontekstu (305 tys., 92 wywołania, ~327 tys. tokenów) **w fazie rozpoznania — zero plików**. Zrzuty `get_metadata` dużych węzłów i puste odpowiedzi `get_design_context` (trzeba schodzić w głąb) zjadają kontekst szybciej niż cokolwiek innego w przebiegu.

**Why:** reguła 15 — koszt rośnie z kwadratem długości przebiegu; rozpoznanie makiet przed pierwszą edycją to najgorsze miejsce na spalenie okna, bo kod powstaje dopiero w świeżym agencie.

**How to apply:**
- W briefie ekranu podawaj **node id ramek** (desktop/mobile × Light/Dark, dialog, arkusz, stany) — inwentaryzację robi architekt jednym `get_metadata` węzła sekcji albo bierze ją z raportu Figmy; nigdy „zinwentaryzuj całą stronę”.
- Każ czytać treść przez `get_screenshot` węzła **top-level** (złożone ID instancji `I…;…` są odrzucane), `get_design_context` tylko na małych węzłach.
- Duży ekran dziel: jeden brief = sekcja + jej dialogi; wpięcie w stronę, komunikaty i i18n wspólne — osobny brief (tekstowy → Spark).
- Raport przekazania z rozpoznania (treść napisów znak w znak + node id) jest pełnowartościowy — kontynuacja idzie bez Figmy.

Powiązane: [[figma-indeks]], [[workerzy-indeks]], [[straznik-kontekstu-subagentow]].
