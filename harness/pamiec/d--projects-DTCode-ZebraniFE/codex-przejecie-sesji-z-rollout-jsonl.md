---
name: codex-przejecie-sesji-z-rollout-jsonl
description: "Jak przejąć pracę po wyczerpanej sesji Codex desktop — gdzie leżą rollouty, jak wyłuskać rozmowę i ostatnie wywołania narzędzi, gdzie jest workspace"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 00cbe936-b7eb-4178-9015-f89fc7b4792a
  modified: 2026-09-18T11:01:22.145Z
---

Codex desktop trzyma sesje w `~/.codex/sessions/YYYY/MM/DD/rollout-<ts>-<id>.jsonl`;
indeks nazw wątków w `~/.codex/session_index.jsonl` (`thread_name` → `id`). Główna
sesja ma `session_id == id`; subagenty mają `parent_thread_id`. Workspace sesji
desktopowej to `C:\Users\Damian\Documents\Codex\<data>\<slug-pierwszej-wiadomości>\`.

**Why:** 2026-09-18 użytkownik wyczerpał limit Codexa w środku wdrożenia
(„Zaprojektuj skilla do transkrypcji”) i chciał kontynuacji w Claude. Raport
z ostatniej wiadomości asystenta („kopiuję na Mikrusa”) NIE mówił, co się
faktycznie wykonało — dopiero `function_call`/`exec` z końcówki JSONL pokazały,
że kontener zbudował się i wystartował, a weryfikacja `/health` nie doszła do skutku.

**How to apply:** parsuj JSONL Pythonem (`type: response_item`, `payload.type:
message|function_call|function_call_output`), wypisz do pliku UTF-8 (stdout
pod Git Bash jest cp1250 → `PYTHONIOENCODING=utf-8`, ścieżki windowsowe, nie
`/c/...` — zob. [[python-pod-git-bash-nie-widzi-tmp]]). Treść `spawn_agent`/
`send_message` jest zaszyfrowana (`gAAAA…`) — briefów do subagentów nie odzyskasz,
czytaj raporty ze `list_agents`. Potem sprawdź stan świata (serwer, git), nie
wierz ostatniemu zdaniu asystenta.
