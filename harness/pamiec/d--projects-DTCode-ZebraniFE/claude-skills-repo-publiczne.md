---
name: claude-skills-repo-publiczne
description: Repo DTCodePL/Claude_Skills jest PUBLICZNE — przed pushem grep sekretów; klucz AA już tam leży w skillu kanonicznym (SKILL.md ~l.570)
metadata:
  node_type: memory
  type: reference
  originSessionId: ebb20338-b74f-4115-8eb6-1b5809f368e2
  modified: 2026-12-20T12:28:54.628Z
---

`gh repo view DTCodePL/Claude_Skills` → `visibility: PUBLIC` (sprawdzone 2026-11-01). Skill kanoniczny Zebrani i rejestr routingu są więc widoczne dla każdego.

**Why:** 2026-11-01 archiwum `docs/routing-historia.md` (dosłowna kopia starego globalnego `CLAUDE.md`) niosło klucz API Artificial Analysis. Przed pushem został zastąpiony odnośnikiem. Ten sam klucz od dawna jest już zacommitowany w `Implement ADO Feature – Zebrani/SKILL.md` (~l. 570, nagłówek `x-api-key`). Zgłoszone właścicielowi: rotacja klucza i decyzja, czy usunąć go ze skilla.

**How to apply:** przed każdym commitem w Claude_Skills grepuj wzorce sekretów (`aa_…`, `sk-…`, `pk_…`, tokeny, hasła) w dodawanych plikach. Kopie plików z `~/.claude` (reguły, konfiguracje MCP) nigdy nie idą tam bez redakcji. Zob. [[dokumentacja-zrodlem-prawdy-nigdy-pomijana]].

**Wyjątek: hasła kont demo PRE (właściciel, 2026-12-20).** Hasła kont `*.demo@zebrani.pl` (np. w `QA Sphere — Test Generator/SKILL.md` i w przypadkach QA Sphere) nie są sekretem: „to tylko środowisko demo, stawiamy UX ponad bezpieczeństwo”. Nie zgłaszaj ich jako wycieku i nie redaguj. Klucze API, tokeny i hasła środowisk innych niż demo nadal grepujesz. Zob. [[zebrani-konta-demo-w-skryptach-seed]].
