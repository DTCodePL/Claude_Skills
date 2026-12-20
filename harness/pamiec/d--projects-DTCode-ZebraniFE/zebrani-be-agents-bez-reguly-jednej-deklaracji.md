---
name: zebrani-be-agents-bez-reguly-jednej-deklaracji
description: "ZebraniBE AGENTS.md NIE ma reguły „jedna deklaracja na plik” (to reguła FE) — nie wpisuj jej do briefów BE jako cytatu z AGENTS.md"
metadata:
  type: feedback
---

`ZebraniBE\AGENTS.md` nie zawiera reguły „jedna deklaracja na plik” — to reguła FE (`ZebraniFE\.claude\CLAUDE.md` › FE · TypeScript). Repo BE ma nawet testy `partial` (`SeatIncreaseReconciliationCycleTests.*.cs`). Briefy BE PBI #2705 (BT-1, BT-2, recenzje) przypisywały ją `AGENTS.md` — zgłosili to niezależnie tester, tester-haiku i Spark (2026-10-12).

**Why:** przypisanie reguły złemu plikowi to błędna przesłanka briefu; workerzy tracą na niej uwagę i zgłaszają ją w każdej sekcji „co błędne”.

**How to apply:** w briefie BE cytuj tylko to, co jest w `ZebraniBE\AGENTS.md` (jawne typy / zakaz `var`, `async`/`await`, CQRS, SQL w `.sql`); jedna klasa na plik w BE to konwencja repo, nie reguła z AGENTS.md — jeśli jej chcesz, pisz „konwencja repo”.
