---
name: opus-wykonawca-wysokiej-stawki
description: "Pliki niezmiennika funkcji wysokiej stawki pisze subagent wykonawca-opus (decyzja 2026-09-25, zawężona 2026-09-28); resztę plastra osobny brief — reguły w globalnym CLAUDE.md"
metadata:
  node_type: memory
  type: project
  originSessionId: a382c3e4-362e-4d28-b63c-fda616a890c6
  modified: 2026-12-20T17:45:38.302Z
---

Pliki niezmiennika pisze `wykonawca-opus` (`opus` · `xhigh`), resztę plastra osobny brief — reguły: bramka high-stakes i „Plaster wysokiej stawki dzielisz" w globalnym `CLAUDE.md`. Orientacyjne wyliczenie z 2026-09-28: BE — handlery, walidatory, zapytania, migracje; FE — guardy, interceptory, store sesji, logika przepływu.

**Why:** Damian zdecydował 2026-09-25, że Opus implementuje briefy wysokiej stawki (nigdy sesja architekta), a 2026-09-28 zawęził to po pomiarze [[pomiar-zuzycia-claude-2026-09-28]]: ekrany, szablony, style i i18n funkcji wysokiej stawki były 44 % kosztu Opusa, więc idą do `wykonawca` (Sonnet). Hook limitów blokuje `wykonawca-opus` dopiero na CZERWONYM, a `[konieczny: powód]` przepuszcza go i wtedy ([[limity-claude-hook-automatyczny]], [[nie-blokuj-mocnego-wykonawcy-na-zapas]]).

**How to apply:** przy planowaniu etapu pliki z niezmiennikiem → `wykonawca-opus` z pełnym briefem, ekrany tej samej funkcji → osobny brief dla `wykonawca` (w fali: tylko sprawdzenia własnych plików).
