---
name: straznik-kontekstu-subagentow
description: "Hook PostToolUse kontekst-hook.mjs pilnuje kontekstu subagentów Claude'a (300 tys. miękko, 450 tys. twardo) i każe oddać raport przekazania; kontynuacja świeżym agentem"
metadata:
  node_type: memory
  type: project
  originSessionId: ee750e37-4084-4057-a297-d24389394902
  modified: 2026-10-12T11:55:53.681Z
---

Od 2026-09-28 `~/.claude/bin/kontekst-hook.mjs` (PostToolUse, matcher `*`) mierzy kontekst
każdego subagenta po każdym wywołaniu narzędzia: ostatnie `usage` (input + cache_read +
cache_creation) z `<projekt>/<session_id>/subagents/agent-<agent_id>.jsonl`. Przy 300 tys.
(raz) — dokończ, jeśli zostało ~20 wywołań, inaczej domknij jednostkę pracy i oddaj
`## PRZEKAZANIE`; przy 450 tys. (co +50 tys.) — nie zaczynaj nowej jednostki. Nikogo nie
przerywa. Dziennik `~/.claude/limity/kontekst.jsonl`, stan per agent `limity/kontekst/<id>.json`,
progi testowe przez `limity/kontekst-progi.json` (usuń po teście!).

Fakty zmierzone sondą: hook wywołany z subagenta dostaje `agent_id` i `agent_type`, a
`transcript_path` wskazuje transkrypt **sesji głównej**, nie subagenta. `additionalContext`
z PostToolUse dociera do subagenta (zwiadowca zacytował go dosłownie).

Progi zależą od okna modelu (model z `message.model` w transkrypcie): min(300k, 60 % okna) /
min(450k, 80 % okna) — Haiku 4.5 (200k) 120/160k, Sonnet/Opus (1M) 300/450k.

Workerzy zewnętrzni są poza hookiem i go nie potrzebują (pomiar 09-14…28,
`~/.claude/bin/kontekst-workerow.py`): Spark med 100k, p90 182k, >300k 1/186 (ma własne
`--context-compaction-soft/hard-threshold <FRAC>` i `-strategy`); Gemini med 144k, p90 244k, 1/72;
Codex `model_context_window` = 258 400 dla GPT-6 i 5.6, kompaktuje sam (maks. 238k).
Długi kontekst to problem subagentów Claude'a (702–956k), nie workerów.

**Why:** użytkownik chciał „restartu” przebiegów 700–956 tys., ale „bez utraty jakości albo
złoty środek”. Domyślna kompakcja subagenta przychodzi dopiero przy ~956 tys. i jest stratnym
streszczeniem; `autoCompactWindow` niepotwierdzone (sesja skompaktowała się przy 577 tys.).

**How to apply:** raport przekazania waliduję (diff zrobionego), kontynuację zlecam świeżemu
agentowi tej samej linii: brief + przekazanie (decyzje i pułapki dosłownie) + „nie powtarzaj
zrobionego”. Oceniam rundy korekty briefów z kontynuacją wobec bez niej — gorzej = podnieść
progi. **Przerwanego agenta (wyjście procesu Claude Code) też nie wznawiaj przez
`SendMessage`** (2026-10-12, B2 PBI #2705): wznowiony `wykonawca-opus` miał już ~300 tys.,
strażnik zadziałał po kilku wywołaniach i oddał przekazanie bez żadnej zmiany w plikach —
pełny koszt startu za zero pracy. Wyjątek: agent mógł zostawić plik w połowie (np. mutację
z kontroli mutacyjnej) — wtedy najpierw sprawdź stan sam albo wznow tylko z poleceniem
sprawdzenia i raportu, nie dokończenia. Reguła 15 w globalnym CLAUDE.md; powiązane [[pomiar-zuzycia-claude-2026-09-28]],
[[limity-claude-hook-automatyczny]], [[proba-fal-rownoleglych-dane]].
