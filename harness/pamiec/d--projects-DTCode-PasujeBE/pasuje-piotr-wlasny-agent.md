---
name: pasuje-piotr-wlasny-agent
description: Piotr (właściciel sklepu pasu.je) pracuje na repo PasujeFE/BE własnym agentem AI — reguły (zwłaszcza styli) muszą być jawnie w AGENTS.md i .claude/CLAUDE.md
metadata:
  node_type: memory
  type: project
  originSessionId: 29f0ceaa-9e5e-42a6-8f5a-f25b8604b227
  modified: 2026-11-22T19:39:47.015Z
---

Piotrek (PTQuality Piotr Tuński, właściciel pasu.je) prowadzi na repozytoriach PasujeFE/PasujeBE własnego agenta AI, bez naszego zestawu agentów (tryb „Working Alone”). Damian 2026-11-22: „do agents i claude md dopisać jak ma agent pracować ze stylami, żeby nie robił syfu na innym agencie Piotrek”.

**Why:** cudzy agent zna tylko to, co jest w plikach reguł repo; bez jawnych zasad miesza style sklepu i CRM, dodaje globalne reguły, własne kontrolki i animacje.

**How to apply:** każdą decyzję o wyglądzie i sposobie pracy ze stylami (sklep vs AmmoBox vs CRM, zasięg globalnych arkuszy, PrimeNG tylko przez preset, bez własnych animacji w CRM, kontrola 1920/1366/390) zapisuj w `PasujeFE/AGENTS.md` (sekcje FE · Styling & Colors, FE · CRM UI) i krótko w `PasujeFE/.claude/CLAUDE.md` (+ wskazówka w `PasujeBE/.claude/CLAUDE.md`). Pilnuj limitu 64 000 B `AGENTS.md` (Spark obcina). Powiązane: [[pasuje-uklad-jak-tachoping]], [[pasuje-prosty-projekt]].
