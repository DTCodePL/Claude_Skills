---
name: subagent-commituje-cudze-zmiany-z-drzewa
description: Subagent (haiku) wciągnął do commita niezacommitowany fragment innej sesji z tego samego drzewa — brief musi kazać dodawać pliki jawnie i sprawdzać git status przed startem
metadata:
  type: feedback
---

2026-09-15, Bug #2040 (FE): haiku miał usunąć stronę `/design/api`. W drzewie `ZebraniFE`
pracowała równolegle inna sesja (PBI #2033, ~40 zmodyfikowanych plików bez commita).
Haiku zrobił `git add` na `app.routes.ts` w całości i **wciągnął do naszego commita cudzy
hunk** (provider importujący plik, który był jeszcze `??` untracked). Commit sam w sobie
nie zbudowałby się na `main`; raport agenta tego nie widział („brak znaczących błędów").

**Why:** `git add <plik>` dodaje cały plik, nie „moje linie". Subagent nie odróżnia
cudzych zmian od stanu wyjściowego — dla niego drzewo robocze to prawda.

**How to apply:**
1. Brief dla subagenta w repo z cudzym WIP: „przed startem `git status --short`; pliki
   już zmodyfikowane traktuj jako cudze — jeśli musisz edytować taki plik, zgłoś to
   w raporcie; commituj wyłącznie `git add -- <lista ścieżek>`; nigdy `-A`/`-a`".
2. Po raporcie ZAWSZE: `git diff main..branch --stat` i porównanie z zakresem briefu;
   każdy hunk spoza zakresu = kontaminacja.
3. Naprawa bez ruszania cudzego drzewa: `git show main:<plik>` → nanieś tylko własną
   zmianę → `git hash-object -w` → `git update-index --cacheinfo 100644,<blob>,<plik>`
   → `git commit --amend --no-edit`. Drzewo robocze zostaje z cudzym hunkiem.
4. Merge do `main`, gdy `checkout main` odrzuca lokalne zmiany: `git commit-tree
   <tree> -p main -p branch` + `git update-ref refs/heads/main` + `git checkout main`
   (drzewa identyczne → checkout przechodzi mimo modyfikacji).
5. Walidacja commita w izolacji: `git worktree add --detach D:\wt\<x>` (krótka ścieżka —
   scratchpad daje „Filename too long”) + junction `node_modules` + skopiowany
   `primeui-license.generated.ts`.

Pokrewne: [[rownolegle-sesje-w-jednym-repozytorium]], [[wykonawca-moze-zlecic-zadanie-dalej]]
