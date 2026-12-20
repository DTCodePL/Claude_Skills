---
name: powershell-start-job-ginie-z-sesja-narzedzia
description: "Start-Job w narzędziu PowerShell Claude Code umiera po zakończeniu wywołania — dwa workery (Spark + Codex) padły ze statusem `killed` w tej samej sekundzie (2026-09-16)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: c5cd11da-5de7-4d2d-92ba-fc86073bc9d6
  modified: 2026-09-16T16:52:33.756Z
---

`Start-Job` odpalony w narzędziu PowerShell **nie przeżywa końca wywołania** — sesja
powłoki jest jednorazowa (stan nie persystuje), więc joby giną razem z nią. Objaw:
`Get-Job` w kolejnym wywołaniu nic nie pokazuje, a rekordy wrappera
`worker-status\*.json` mają `status: killed` z tym samym `startedAt` co start.

**Why:** chciałem uruchomić dwa workery (`worker-run.ps1` Spark + Codex) równolegle
jednym wywołaniem; oba padły bez wykonania czegokolwiek, a bez zajrzenia do rekordów
stanu wyglądałoby to na „pracują w tle”.

**How to apply:** zob. globalny `CLAUDE.md`, reguła 14 (każdy wrapper osobnym wywołaniem w tle, bez `Start-Job`); po starcie sprawdź rekord w `%USERPROFILE%\.claude\worker-status\` — `running` z żywym PID.
Pokrewne: [[powershell-start-process-argumentlist-nie-cytuje]], [[claude-sygnal-konca-subagenta-async]].
