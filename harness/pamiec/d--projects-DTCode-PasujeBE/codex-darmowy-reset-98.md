---
name: codex-darmowy-reset-98
description: Codex — darmowych resetów brak (od 19.11); pula tygodnia odnowiona 25.11, zapas czytaj z [pule]
metadata:
  node_type: memory
  type: feedback
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-26T01:10:19.560Z
---

2026-11-19 ~21:05 właściciel: „codex nie ma juz limitow, reset dopiero za 5 dni, nie mamy darmowych resetow juz musisz ogarnac alternatywy”.

**Why:** pula Codexa (Plus) wyczerpana 19.11 ~21:00 na bramce G-BE-E6; `[pule]` pokazywał `resetCredits.available: 0`. Od 25.11 14:10 tydzień jest odnowiony (26.11 ~01:00: 12 % tygodnia, 16 % okna 5 h), więc bramka Sol `max` znów jest dostępna.

**How to apply:** nie proponuj darmowego resetu Codexa — nie istnieje (`resetCredits.available: 0`). Zapas sprawdzaj w `~/.claude/limity/pule.json` / `[pule]`; przy wyczerpaniu kwalifikuj ponownie (reguła 2). Wyjątek D-172 („Gemini albo Claude” dla bramek pasu.je) dotyczył tylko okresu blokady 19–25.11. Powiązane: [[claude-budzet-darmowy-reset]], [[pasuje-nocna-autonomia]].
