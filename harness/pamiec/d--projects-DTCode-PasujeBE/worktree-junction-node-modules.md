---
name: worktree-junction-node-modules
description: git worktree remove na Windows przechodzi przez junction node_modules i kasuje zawartość celu — najpierw zdejmij junction
metadata:
  node_type: memory
  type: feedback
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-19T07:59:04.225Z
---

Worktree FE z `node_modules` jako junction do `PasujeFE\node_modules`: `git worktree remove` (bez `--force`) uznał drzewo za czyste (pliki ignorowane się nie liczą), usunął katalog i przy okazji wyczyścił zawartość celu junction — `PasujeFE\node_modules` został pusty (2026-11-19 ok. 04:51, sprzątanie ~21 worktree FE; odtworzone `npm ci`).

**Why:** usuwanie rekursywne podążyło za junction; skutek niewidoczny do następnego użycia narzędzi FE.

**How to apply:** przed `git worktree remove` każdego worktree z dowiązaniem (`node_modules` itp.) usuń samo dowiązanie (`cmd /c rmdir <wt>\node_modules` albo `(Get-Item <ścieżka>).Delete()`), sprawdź, że cel jest nienaruszony, dopiero wtedy remove. Przy masowym sprzątaniu najpierw wyszukaj junctiony (`Get-ChildItem -Attributes ReparsePoint`). Powiązane: [[pasuje-ci-lokalny-runner]].
