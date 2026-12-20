---
name: dokumentacja-agents-md-w-podkatalogu-zebrani
description: "Reguły repo dokumentacji (AGENTS.md, INSTRUKCJA-DLA-AI.md) leżą w Dokumentacja\\Zebrani\\, nie w korzeniu Dokumentacja\\ — briefy dokumentacji wskazywały zły plik"
metadata:
  node_type: memory
  type: reference
  originSessionId: 68b3d674-aa36-4c4b-af35-9f1bfa3e1de6
  modified: 2026-10-22T23:41:29.425Z
---

Pliki reguł repozytorium dokumentacji produktu to `D:\projects\DTCode\Dokumentacja\Zebrani\AGENTS.md` i `D:\projects\DTCode\Dokumentacja\Zebrani\INSTRUKCJA-DLA-AI.md`. W korzeniu `D:\projects\DTCode\Dokumentacja\` żadnego z nich nie ma, mimo że to korzeń gita, a `-Repo` wrappera wskazuje właśnie ten katalog.

**Why:** briefy dokumentacji dwa razy kazały czytać nieistniejące pliki w korzeniu. Workerzy sami je odnaleźli i zgłosili błędną przesłankę: PBI #2210 (4c, 2026-10-21) i PBI #1605 (DOC-1, 2026-10-21). Słabszy worker mógłby pracować bez reguł.

**Gdzie leżą paragrafy.** `AGENTS.md` ma tylko 11 linii i odsyła dalej. Numerowane paragrafy, na które powołuje się skill (§8 statusy, §10 procedura modyfikowania wymagania, §14 zakazy, w tym kopia zamiast źródła prawdy), są w `INSTRUKCJA-DLA-AI.md`, nie w `AGENTS.md`. Na tym Sol zatrzymał przegląd 4c PBI #1806 (2026-10-23, STOP po 38 s).

**How to apply:**
- W każdym briefie dokumentacji (rewizje, 4c, recenzja) podawaj ścieżki z `\Zebrani\`.
- Paragrafy cytuj z `INSTRUKCJA-DLA-AI.md`.
- Pozostaw `-Repo D:\projects\DTCode\Dokumentacja` (tam jest `.git`) albo `...\Dokumentacja\Zebrani`, gdy ma się wczytać `AGENTS.md`.

Powiązane: [[dokumentacja-zrodlem-prawdy-nigdy-pomijana]].
