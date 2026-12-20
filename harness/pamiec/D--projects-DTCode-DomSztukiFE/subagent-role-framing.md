---
name: subagent-role-framing
description: "Agent `wykonawca` wczytuje globalną tabelę ról i potrafi sam delegować — dispatch musi zaczynać się od „JESTEŚ WYKONAWCĄ, NIE ARCHITEKTEM … nie deleguj”"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 19a766ad-5ab4-46d2-8646-b758f8bfde76
  modified: 2026-09-24T17:33:15.365Z
---

Subagenci Claude'a (`wykonawca`, `tester`, `mechanik`) wczytują globalny `~/.claude/CLAUDE.md` z tabelą ról i zasadą „architekt nie pisze kodu”. 2026-09-24 (etap 1 przebudowy DomSztuki) `wykonawca` uznał się za architekta i sam uruchomił zagnieżdżonego `wykonawcę` z nieznanym promptem — ~80 k tokenów straty, zagnieżdżony zatrzymany. Zakaz delegowania na końcu promptu nie wystarczył.

**Why:** globalne reguły routingu przejmują rolę subagenta, jeśli prompt nie ustali jej na samym początku.

**How to apply:** każdy dispatch do tych agentów zaczyna się od akapitu: „JESTEŚ WYKONAWCĄ, NIE ARCHITEKTEM. Ty sam piszesz kod… Tabela ról z globalnego CLAUDE.md dotyczy sesji głównej, nie Ciebie. NIE wywołuj Agent/Task, workerów zewnętrznych, nie deleguj.” Przy pracy równoległej dodatkowo: formatowanie/lint/testy tylko na własnych plikach, bez `git stash`. Powiązane: [[domsztuki-redesign-2026-09]].
