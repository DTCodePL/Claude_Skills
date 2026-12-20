---
name: opus-wykonawca-wysokiej-stawki
description: "Decyzja 2026-09-25: briefy wysokiej stawki i za trudne dla Sonneta implementuje subagent wykonawca-opus (opus · xhigh); Gemini zostaje wykonawcą, ale nigdy na wysokiej stawce"
metadata:
  node_type: memory
  type: project
  originSessionId: a382c3e4-362e-4d28-b63c-fda616a890c6
  modified: 2026-09-28T11:55:16.817Z
---

2026-09-25 Damian zdecydował: **Opus implementuje** briefy wysokiej stawki
(lista z bramki Astry: sesja, Stripe, PIN, migracje, naliczanie pieczątek
i nagród, kody jednorazowe, limity prób — także ich ekrany) oraz briefy za
trudne dla Sonneta — jako nazwany subagent `wykonawca-opus`
(`~/.claude/agents/wykonawca-opus.md`, `opus` · `xhigh`), nigdy sesja
architekta. **Gemini zostaje wykonawcą w fali, bez wysokiej stawki**. Diff
Opusa recenzuje Spark. Reguły 1–4, 13 i 14 globalnego `CLAUDE.md` oraz lista
ról w czterech plikach Zebrani.

Stan w chwili decyzji (worker-status + meta subagentów od 24.09): Gemini 35
przebiegów, z czego 1 prawdziwy brief implementacyjny (reszta recenzje
i sondy); Sonnet `wykonawca` 26; Spark 58 z zapisem. Obawa „Gemini robi za
dużo" nie miała pokrycia w danych — Damian ocenia Sonneta/Opusa jako lepszych
wykonawców z doświadczenia, mimo że AA daje Gemini wyższy TB (88 vs 81).

**Why:** effort `xhigh` — kolano krzywej AA: SciCode high→xhigh +4,6 pkt,
xhigh→max +1,9; koszt zadania 1,82 → 3,46 → 5,98 $. TB Opusa 5.5 jeszcze
niepoliczony — wybór do sprawdzenia, gdy AA go poda.

**Zawężone 2026-09-28** (decyzja Damiana po pomiarze
[[pomiar-zuzycia-claude-2026-09-28]]): Opus pisze **tylko pliki niosące
niezmiennik** (BE: handlery, walidatory, zapytania, migracje; FE: guardy,
interceptory, store sesji, logika przepływu). **Ekrany, szablony, style
i i18n funkcji wysokiej stawki → `wykonawca` (Sonnet)** — były 44 % kosztu
Opusa. Hook limitów blokuje `wykonawca-opus` dopiero na CZERWONYM, a znacznik
`[konieczny: powód]` przepuszcza go i wtedy ([[limity-claude-hook-automatyczny]],
[[nie-blokuj-mocnego-wykonawcy-na-zapas]]).

**How to apply:** przy planowaniu etapu pliki z niezmiennikiem wysokiej
stawki → `wykonawca-opus` z pełnym briefem, ekrany tej samej funkcji →
osobny brief dla `wykonawca` (w fali: tylko sprawdzenia własnych plików).
Ocena Gemini po 3 etapach porównuje poprawki na brief ze Sparkiem **i**
Sonnetem; gorszy wynik przedstawiam Damianowi, nie zdejmuję linii sam.
Zob. [[recenzje-sol-astra-spark-dane-i-proba]], [[recenzje-krzyzowe-bez-limitu-na-etap]].
