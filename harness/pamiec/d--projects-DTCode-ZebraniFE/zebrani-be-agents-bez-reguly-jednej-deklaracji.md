---
name: zebrani-be-agents-bez-reguly-jednej-deklaracji
description: "ZebraniBE AGENTS.md ma tylko „jedna klasa, enum, interfejs lub obiekt na plik” (od 2026-11-20), nie ostrą regułę FE „jedna deklaracja na plik” — nie przypisuj BE reguły FE"
metadata:
  type: feedback
---

Ostra reguła „jedna deklaracja na plik” (wszystkie typy i funkcje, także nieeksportowane helpery) jest regułą **FE** — `ZebraniFE\AGENTS.md` › FE · TypeScript Best Practices. `ZebraniBE\AGENTS.md` nie miał 2026-10-12 żadnej reguły o plikach: briefy BE PBI #2705 (BT-1, BT-2, recenzje) przypisywały mu regułę FE, co zgłosili niezależnie tester, tester-haiku i Spark. Od 2026-11-20 `ZebraniBE\AGENTS.md` (Working Mode) mówi: „one class, enum, interface or object per file — never several classes in one file”. To słabsza reguła niż FE (nie obejmuje helperów i małych typów). Repo BE ma też testy `partial` (`SeatIncreaseReconciliationCycleTests.*.cs`) — jedna klasa rozbita na kilka plików, nie kilka klas w jednym.

**Why:** przypisanie reguły złemu plikowi to błędna przesłanka briefu; workerzy tracą na niej uwagę i zgłaszają ją w każdej sekcji „co błędne”.

**How to apply:** w briefie BE cytuj tylko to, co jest w `ZebraniBE\AGENTS.md` (jawne typy / zakaz `var`, `async`/`await`, CQRS, SQL w `.sql` oraz od 2026-11-20 „one class, enum, interface or object per file” z Working Mode); ostrej reguły FE „jedna deklaracja na plik” (obejmuje też nieeksportowane funkcje pomocnicze i typy) nie przypisuj BE.
