---
name: feedback_concurrent_sessions_shared_worktree
description: Równoległe sesje Claude w tym samym drzewie roboczym git kasują sobie niezacommitowane zmiany
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 74171373-8fd4-46f9-8575-a9770d669674
---

Użytkownik czasem uruchamia **kilka sesji Claude równolegle w tym samym repo / drzewie roboczym** (np. przy PBI #1201 druga sesja pracowała na `feat/contact-page` / #1209 w tym samym `TachoPingFE`).

**Objaw:** druga sesja przełącza HEAD wspólnego drzewa (checkout / autostash / branch switch) i **kasuje moje niezacommitowane zmiany w working tree** — bez śladu w `git reflog` (bo `git restore`/`stash`/autostash nie ruszają HEAD). Zdarzyło się to dwukrotnie w jednym zadaniu. Dodatkowo współdzielona przeglądarka Playwright bywa zajęta ("Browser is already in use").

**Why:** jedno drzewo robocze nie utrzyma dwóch gałęzi naraz — wygrywa ta sesja, która przełączyła się jako ostatnia.

**How to apply:**
- Commituj **wcześnie i wąsko** (`git commit -- <moje pliki>`, patrz [[feedback_partial_commit_pathspec]]) — commit na własnej gałęzi jest odporny na przełączanie working tree przez drugą sesję.
- Nie ruszaj plików drugiej sesji (jej niezacommitowane zmiany + stash zostaw).
- Weryfikację na poziomie kodu rób przez `git show <branch>:<plik>` (niezależne od working tree), a nie przez czytanie plików / dev server (drzewo może być na innej gałęzi).
- Rekomenduj użytkownikowi osobne `git worktree` dla równoległych sesji.
- Push działa na poziomie refów — bezpieczny bez ruszania cudzego drzewa.
