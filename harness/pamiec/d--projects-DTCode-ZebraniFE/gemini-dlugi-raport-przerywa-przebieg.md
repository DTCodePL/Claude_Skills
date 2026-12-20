---
name: gemini-dlugi-raport-przerywa-przebieg
description: "Gemini (agy) z długim raportem końcowym przekracza limit wyjścia — wrapper oznacza przebieg `failed` (exit 3), choć plik wyniku jest zapisany"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 607dbce4-70fc-424d-8b96-b08d570d25f9
  modified: 2026-10-23T01:35:41.383Z
---

Przebieg Gemini `gemini-3.8-flash-high` z briefem korekty QA Sphere (PBI #1806, K1, 2026-10-23, 1915 s) zakończył się w wrapperze stanem `failed`, exit 3, z błędem „Your previous response was cut off because it exceeded the output token limit”. Raport końcowy (tabela znalezisk i źródeł) przekroczył limit wyjścia. **Plik wyniku był jednak zapisany w całości** i przeszedł `lint` 0/0.

**Why:** brief żądał tabeli „znalezisko → zmiana” plus źródeł każdej nazwy, przy ~20 znaleziskach. Wyjście tury wyniosło ~196 tys. tokenów, z czego ~116 tys. to myślenie.

**How to apply:**
- W briefie Gemini z dużym zakresem ogranicz raport wprost: „najwyżej 40 linii”. W K2 to wystarczyło: `SUCCESS`, 852 s.
- Przy `failed` z tym komunikatem nie powtarzaj briefu w ciemno. Najpierw sprawdź artefakt: datę i rozmiar pliku, `lint` i porównanie kluczy z kopią sprzed przebiegu.

Powiązane: [[gemini-recenzent-zmysla-testy-i-linie]].
