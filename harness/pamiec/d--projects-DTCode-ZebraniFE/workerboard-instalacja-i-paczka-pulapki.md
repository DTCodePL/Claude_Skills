---
name: workerboard-instalacja-i-paczka-pulapki
description: "WorkerBoard (publiczna wtyczka): install.ps1 bez -SkipDeploy nadpisuje spersonalizowany skill i wrapper w ~/.claude; .vscodeignore nie wyklucza katalogów kropkowych — prywatny plik trafił do .vsix"
metadata:
  node_type: memory
  type: feedback
  originSessionId: f5a4ad11-8739-4369-8fdb-9e0bc621745b
  modified: 2026-09-23T13:39:04.372Z
---

Repo `D:\projects\DTCode\WorkerBoard` to **publiczna** wtyczka VS Code (panel
Worker Board). Dwie pułapki zmierzone 2026-09-23 przy wydaniu 0.9.0 (Gemini):

- **`install.ps1` kopiuje `deploy/claude/{bin/worker-run.ps1,skills/external-workers/SKILL.md}`
  do `~/.claude` z nadpisaniem** (kopia zapasowa `.backup-*`). Kopia skilla
  w repo jest ogólna, a ta w `~/.claude` — spersonalizowana (routing, reguła 13,
  ścieżki DTCode). Na tej maszynie instaluj panel **wyłącznie
  `pwsh -File install.ps1 -SkipDeploy`** (flaga od 0.9.0). Wrapper w `deploy/`
  trzymaj bajt w bajt z `~/.claude/bin/worker-run.ps1` (nie ma w nim danych
  osobowych — sprawdzone grepem).
- **`.vscodeignore` nie wyklucza katalogów kropkowych**: tymczasowy
  `.spark-ref/external-workers.live.md` (prywatny skill podany Sparkowi jako
  referencja) wszedł do `worker-board-0.9.0.vsix`. Wyłapane listą plików paczki
  przed instalacją; katalog usunięty, paczka przebudowana (16 plików, zero
  prywatnych).

**Why:** jedno i drugie wyciekłoby po cichu — instalator nie pyta, a `vsce
package` pakuje wszystko, czego ignore nie wyklucza.

**How to apply:** materiały referencyjne dla workera kładź poza publicznym repo
albo usuwaj je przed `npm run package`; przed instalacją i publikacją wypisz
zawartość `.vsix` (to zwykły ZIP) i sprawdź, czy nie ma w niej plików spoza
listy. Powiązane: [[spark-nie-zapisze-poza-workspace]],
[[antigravity-agy-pulapki-trybu-bez-interfejsu]].
