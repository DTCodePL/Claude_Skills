---
name: claude-sygnal-konca-subagenta-async
description: tool_result subagenta asynchronicznego wraca natychmiast i NIE oznacza ukończenia; prawdziwy sygnał to linia queue-operation z blokiem task-notification
metadata: 
  node_type: memory
  type: reference
  originSessionId: 2fb2ff73-bf25-498a-a5bc-545833343464
  modified: 2026-12-20T17:43:19.187Z
---

Obserwując subagentów Claude Code z zewnątrz (z plików w `~/.claude/projects`),
**`tool_result` nie jest sygnałem ukończenia**. Dla agenta uruchomionego
asynchronicznie — a to jest tryb domyślny (2026-09-06) — wraca on natychmiast po starcie
z treścią `Async agent launched successfully`. Heurystyka „skończony, gdy
`tool_use_id` jest w pliku rodzica" oznacza więc **każdego** agenta w tle jako
ukończonego sekundę po starcie.

Prawdziwe ukończenie trafia do transkryptu rodzica jako linia typu
`queue-operation`, której `content` niesie blok `<task-notification>`:

```
{"type":"queue-operation","operation":"enqueue","content":"<task-notification>\n<task-id>ad1539e4a69fceedb</task-id>\n...<status>completed</status>..."}
```

- `<task-id>` to **agentId** (z nazwy `agent-<X>.meta.json`), nie `toolUseId`.
- Linie są dwie na agenta (`enqueue` i `remove`) — wystarczy którakolwiek.
- W `<status>` występują realnie `completed` i `failed`.

Układ na dysku: `~/.claude/projects/<slug>/<sessionUuid>.jsonl` to transkrypt
sesji, a `<slug>/<sessionUuid>/subagents/agent-<id>.{jsonl,meta.json}` to
subagenci. `meta.json` ma `agentType`, `description`, `toolUseId`,
`parentAgentId`, `spawnDepth` — **i żadnego statusu ani znacznika czasu**.
Rodzic dla `spawnDepth 1` to główny transkrypt, dla głębszych
`subagents/agent-<parentAgentId>.jsonl`. Sesje synchroniczne (dane historyczne)
nadal domykają się prawdziwym `tool_result` albo plikiem
`<sessionUuid>/tool-results/<toolUseId>.txt`, więc reguła musi być alternatywą,
a warunek na `tool_result` musi jawnie odrzucać marker dispatchu.

Nazwy katalogów to slugi (`d--projects-DTCode-ZebraniFE`) i **nie dekoduj ich** —
myślniki w prawdziwych nazwach folderów są nieodróżnialne od separatorów.
Prawdziwą ścieżkę bierz z pola `cwd`, które niosą linie transkryptu.

Ustalone 2026-09-06 przy budowie panelu Worker Board. Subagent zgłosił tę wadę
mojej specyfikacji sam, zamiast ją obejść — klauzula „jeśli premisa jest błędna,
ZATRZYMAJ SIĘ" zadziałała. Por. [[wykonawca-moze-zlecic-zadanie-dalej]].

**Definicje agentów ładują się przy starcie sesji.** Świeżo utworzony plik
w `~/.claude/agents/` **nie jest widoczny w bieżącej sesji** — wywołanie kończy
się `Agent type '<nazwa>' not found`, mimo że plik istnieje i jest poprawny
(zmierzone 2026-09-16 na agencie `mechanik`; ten sam agent zadziałał od razu
w nowym procesie `claude -p --agent mechanik`). Nowego agenta testuj w nowej
sesji, nie w tej, w której go napisałeś.
