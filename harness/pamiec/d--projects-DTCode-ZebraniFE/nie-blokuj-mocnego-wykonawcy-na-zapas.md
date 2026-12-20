---
name: nie-blokuj-mocnego-wykonawcy-na-zapas
description: "Oszczędzanie puli nie może twardo odcinać Opusa jako wykonawcy — ostrzeżenie tak, blokada tylko tuż przed limitem i zawsze z furtką"
metadata:
  node_type: memory
  type: feedback
  originSessionId: ee750e37-4084-4057-a297-d24389394902
  modified: 2026-09-28T11:55:23.170Z
---

Nie blokuj mocnego modelu (`wykonawca-opus`) prewencyjnie, żeby oszczędzać limit. Ostrzeżenie — tak; twarda blokada tylko tuż przed wyczerpaniem puli i zawsze z furtką na brief, który naprawdę go wymaga (`[konieczny: powód]`).

**Why:** 2026-09-28 pierwsza wersja hooka limitów zamknęła `wykonawca-opus` przy 20 % okna 5 h wyłącznie za tempo tygodnia (50 % przy 20 % upływu). Damian: „na siłę blokujemy mocny model jako wykonawcę, a czasem to może być potrzebne". Limit i tak tylko wstrzymuje sesję do resetu (`autoContinueAtUsageLimit`), a brief wysokiej stawki zepchnięty na słabszy model to cichy błąd tam, gdzie kosztuje najwięcej. Główną oszczędność na Opusie daje zakres (ekrany → Sonnet), nie blokada.

**How to apply:** projektując automatyczne ograniczenia (hooki, progi, reguły routingu) — kryteria miękkie (tempo, połowa okna) tylko informują; blokują wyłącznie twarde fakty bliskie limitu; każda blokada mówi, jak ją świadomie obejść. Zob. [[limity-claude-hook-automatyczny]].
