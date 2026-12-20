---
name: limity-claude-hook-automatyczny
description: "Od 2026-09-28 procent okna 5 h i tygodnia Claude'a czyta i egzekwuje hook — skąd bierze dane, gdzie progi, co nie działa w VS Code"
metadata:
  node_type: memory
  type: reference
  originSessionId: ee750e37-4084-4057-a297-d24389394902
  modified: 2026-12-20T17:43:45.487Z
---

Reguła 2 globalnego `CLAUDE.md` jest automatyczna: użytkownik nie chce niczego podawać ani pilnować (2026-09-28).

- `~/.claude/bin/limity-hook.mjs` — hook `UserPromptSubmit` (linia `[limity Claude]` w kontekście) i `PreToolUse` na `Agent|Task|Workflow`: ŻÓŁTY tylko ostrzega, CZERWONY (okno 5 h ≥ 95 % od 2026-11-04 — wcześniej 85 %, właściciel: „blokowanie na 85 % jest kretyńskie, to jeszcze dużo miejsca na pracę” / tydzień ≥ 95 %) blokuje, znacznik `[konieczny: powód]` w prompcie przepuszcza (poza tygodniem ≥ 98 %). **Progi tylko tam** — kopie w repo odsyłają do reguły 2 bez liczb. Wersja pierwsza (blokada Opusa od 50 % / tempa tygodnia) cofnięta tego samego dnia: [[nie-blokuj-mocnego-wykonawcy-na-zapas]].
- **Sesja architekta pracuje dalej do 99 % okna 5 h** (właściciel 2026-11-04: „dopiero przy 99 % wstrzymaj się, żeby działał poprawnie monitor, kiedy wznowić pracę po nowym limicie”). Przy ≥ 99 % w linii `[limity Claude]` nie zaczynasz nowej pracy i kończysz turę zwięzłym stanem; zewnętrzni workerzy (Muse/Codex/Gemini) mogą biec dalej w tle. Próg blokady subagentów w hooku zostaje 95 % — to dwie różne rzeczy.
- `~/.claude/bin/limity-stan.mjs` — stan: plik `~/.claude/limity/stan.json` (≤ 90 s) → inaczej `GET https://api.anthropic.com/api/oauth/usage` z tokenem z `~/.claude/.credentials.json` (`claudeAiOauth.accessToken`, nagłówek `anthropic-beta: oauth-2025-04-20`) — ten sam endpoint co `/usage`. Historia zmian: `~/.claude/limity/historia.jsonl`.
- **Statusline nie uruchamia się w rozszerzeniu VS Code** (sprawdzone 2026-09-28: plik diagnostyczny nie powstał, a hook z tej samej zmiany ustawień odpalił). `limity-statusline.mjs` zasila stan tylko w sesjach terminalowych.
- Endpoint zwraca `five_hour`/`seven_day` z `utilization` i `resets_at` (ISO); w pierwszym odczycie tydzień 48 % po 19 % upływu — tydzień bywa ciaśniejszy niż okno 5 h, stąd progi tempa tygodnia.
- Hooki z `~/.claude/settings.json` przeładowują się w trakcie sesji (sprawdzone wartownikiem na `Bash`).
- Rozstrzygnięte (reguła 15 globalnego `CLAUDE.md`, od 2026-12-02): sesja główna `autoCompactWindow` 300 tys., subagenci 400 tys. we frontmatterze. Historia pytania (czy `autoCompactWindow: 400000` działa w subagentach — sprawdzić w transkryptach `agent-*.jsonl`, maks. kontekst < ~400 tys.):
  Stan 2026-09-28: klucz istnieje w schemacie ustawień (100 000–1 000 000). Sesja ee750e37, w której go dopisano (13:12), skompaktowała się dopiero przy **577 tys.** (`compact_boundary.preTokens`), a subagenci z tego dnia — bez kompakcji do 610–753 tys., jeden przy 956 tys. (domyślny próg 1M). Wszystkie te procesy wystartowały przed zmianą, więc dowód da dopiero nowa sesja: `compact_boundary` w głównym `.jsonl` i w `subagents/agent-*.jsonl`. Skrypt kontrolny: max kontekst per przebieg = input + cache_read + cache_creation z ostatniego `usage`.

Analiza okien: `python ~/.claude/bin/claude-okna-5h.py <dni>` (koszt w cenach API per okno i linia). Wyniki pomiaru: [[pomiar-zuzycia-claude-2026-09-28]].
