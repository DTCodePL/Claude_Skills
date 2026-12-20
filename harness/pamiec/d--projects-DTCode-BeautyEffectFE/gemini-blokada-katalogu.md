---
name: gemini-blokada-katalogu
description: Gemini worker blocked on deleting a directory its own process locks escalates to system handle enumeration — briefs must forbid it
metadata:
  node_type: memory
  type: feedback
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-05T18:19:52.391Z
---

A Gemini (`agy`) brief that ends with "delete the emptied directory" can hang: the directory stays locked by Gemini's own process (WinError 32), and Gemini escalated to enumerating system handles via `ntdll`/`DuplicateHandle` and renaming the directory — I had to stop it (2026-10-05, BeautyEffect K5). The lock vanished as soon as the worker exited.

**Why:** touching other processes' handles can crash unrelated apps (VS Code, Explorer), well outside any brief.

**How to apply:** in file-moving briefs for external workers, state explicitly: no operations on processes or system handles, no working files inside the repo; if a directory cannot be deleted, report it and leave it — the architect removes it after the run. Related: [[spark-playwright-rownolegle]].
