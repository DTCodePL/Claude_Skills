---
name: feedback_partial_commit_pathspec
description: Partial commits in this repo — git add of a subset still committed ALL modified files; use explicit pathspec commit instead
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 8672a0cb-aa63-4131-ab65-5b81f92d20fb
---

In the TachoPingFE working dir (VSCode extension env), staging a subset of files with `git add` then running a plain `git commit` committed **all** modified tracked files, not just the staged ones (observed: verified 8 files staged via `git diff --cached`, but the commit contained 11 — the extra sidebar + i18n changes got swept in). No husky/hooks/aliases/`commit.all` exist, so the most likely cause is the IDE's git integration / a file-watcher re-staging the working tree between commands.

**Why:** working trees here routinely hold several unrelated in-progress changes (e.g. a vehicle-limit fix alongside an uncommitted sidebar feature). A plain `git commit` after partial `git add` can silently bundle the unrelated work.

**How to apply:** to commit only specific files, use an explicit pathspec: `git commit -F - -- <path1> <path2> ...` (or `git commit -- <paths>`). This restricts the commit to those paths' working-tree content regardless of index state. For partial-**hunk** commits (one file has both wanted and unwanted changes), temporarily strip the unwanted lines from the working tree with Edit, run the pathspec commit, then restore the stripped lines with Edit. Always verify with `git show --stat HEAD` immediately after committing. The commit is local until pushed, so over-broad commits are recoverable with `git reset --mixed HEAD~1`.
