---
name: pasuje-uklad-jak-tachoping
description: "Kod czytelny dla człowieka, nie dla agentów AI (globalnie i D-181); pliki GRUPUJEMY w foldery jak w TachoPing, NIE scalamy wielu klas w plik — ale złoty środek: spójna klasa z powiązanymi metodami zamiast ultramałych klas/plików"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-20T00:37:49.285Z
---

Właściciel (2026-11-20):
- **Czytelność (globalny CLAUDE.md + D-181 pasu.je):** kod tworzony i przepisywany MUSI być łatwo czytelny dla ludzkiego programisty, nie dla agentów AI — „nawet kosztem jakości/wydajności w granicach rozsądku” (nigdy kosztem poprawności, bezpieczeństwa, prywatności, niezmienników ani wymaganego zachowania). Komentarze: krótkie „dlaczego”, bez kodów briefów/decyzji/etapów i numerów linii starego systemu.
- **Układ (D-180):** reguła „one declaration per file” jest DOBRA i zostaje — „tylko trzeba racjonalnie układać te pliki i grupować”. Problemem były dziesiątki plików luzem w jednym folderze, foldery na każdy serwis i głębokie warstwy BE. Rozwiązanie: foldery według roli/tematu jak w TachoPing (`components/`, `services/` płasko, `helpers/`, `models/`, `enums/`, `DTO/`; BE `Controllers/ Commands/<Op>/ Queries/<Op>/ Dto/ Sql/`).
- **Złoty środek granularności (drugie doprecyzowanie):** jedna klasa/enum/interfejs/obiekt na plik, w FE i BE — nigdy kilka klas w pliku. Ale klasa może mieć wiele powiązanych metod i pól; nie rozbijamy spójnej odpowiedzialności na „dwie ultra mikro klasy i pliki”. „Czasami większa klasa jest sensowniejsza.” Dzieli się przy drugiej odpowiedzialności, nie dla liczby linii.

**Why:** pierwszy pilotaż scalił wiele deklaracji w moduły — odrzucone; ale rząd plików po 5 linii z jedną funkcją też jest nieczytelny.

**How to apply:** nie scalaj wielu klas/funkcji top-level w jeden plik; zamiast tego powiązane mikrofunkcje/mikroklasy jednej odpowiedzialności zbieraj w jedną klasę (serwis, mapper, normalizer) albo obiekt. Nazwy plików i klas bez zmian przy samym przenoszeniu. Każdy brief piszący kod cytuje zasadę, recenzja ją sprawdza. Zob. [[pasuje-prosty-projekt]].
