---
name: codex-bramka-rownolegla-wyczerpuje-okno-plus
description: "Bramka Astra max ∥ Sol 6.1 max (195 plików BE) wyczerpała okno 5 h Plusa w ~13 min; sekwencyjna Astra FE (88 plików) też padła po 6 min — ~1 przebieg Astry max na okno"
metadata:
  node_type: memory
  type: project
  originSessionId: f66093b7-4a52-46a1-8f83-35a82ab442c2
  modified: 2026-12-20T17:43:22.269Z
---

2026-10-05, PBI #1603 (Stripe, zmiana abonamentu): bramka G-1 puszczona równolegle — `gpt-6-astra` `max` i `gpt-6.1-sol` `max`, `-Mode review --uncommitted` na ZebraniBE (195 plików w `git status`). Obie padły po ~800 s komunikatem „You've hit your usage limit … try again at 4:49 PM” (okno 5 h ChatGPT Plus). Żaden przebieg nie zostawił znalezisk ani raportu — praca stracona w całości, okno zużyte.

2026-10-05 wieczorem, PBI #1604+#2370: nawet **sekwencyjnie i po jednym repo** — Astra `max` `-Mode review` na ZebraniFE (88 plików): podejście 1 zatrzymało się po 168 s na STOP (błędna przesłanka briefu), podejście 2 padło po 363 s „usage limit … try again at Oct 6th 3:11 AM”, bez raportu (`review_output: null`). Reset 03:11 sugeruje, że okno otwarło się ok. 22:11 — przed pierwszym przebiegiem tej sesji (inne użycie Codexa na koncie?). Wniosek: przy Plusie realnie mieści się ~1 przebieg Astry `max` na okno; bramka FE+BE+próba Sol to 3 okna.

**Why:** recenzja to ~80 % kosztu wejścia (czytanie kodu); dwa przebiegi `max` naraz na diffie tej wielkości przekraczają całe okno Plusa. Wcześniejszy punkt odniesienia: sama Astra `max` na PBI #2137 — ~66 pkt okna 5 h.

**Decyzja właściciela 2026-10-05:** „recenzja na Astra max to idiotyzm, który nie ma prawa działać w planie Plus” → reguła 6 zmieniona na stałe: bramka = `gpt-6.1-sol` `max` (globalny CLAUDE.md, sekcja wspólna, skill v5.18, commity 2026-10-05). Dla PBI #1604+#2370 przy zablokowanym Codexie właściciel zlecił jednorazowo bramkę na Sparku `max`.

**How to apply:**
- Bramka od 2026-12-22: `gpt-6.3-astra` `high` (reguła 6), nigdy Astra `max`. FE i BE osobno. Pomiar PBI #3980+#3981: oba stosy razem 40 pp okna 5 h w pierwszej rundzie, 58 pp w trzech rundach.
- Przed bramką sprawdź rozmiar diffu (`git status --porcelain | Measure-Object`). Przy ≥ ~150 plikach licz się z tym, że jeden przebieg `max` może nie zmieścić się w jednym oknie. Recenzji nie wolno dzielić na porcje (reguła 6), a limit nie uprawnia do słabszej bramki — przy takim ryzyku zgłoś blokadę z góry.
- Powiązane: [[pomiar-zuzycia-claude-2026-09-28]], [[proba-fal-rownoleglych-dane]].
