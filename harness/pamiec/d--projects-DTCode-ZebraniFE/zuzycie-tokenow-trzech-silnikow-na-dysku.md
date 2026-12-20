---
name: zuzycie-tokenow-trzech-silnikow-na-dysku
description: Gdzie leży dokładne zużycie tokenów Claude Code / Codex / Spark(muse) i jakie pułapki ma liczenie; raport token-report.py w skillu implement-ado-feature-zebrani v5.1
metadata: 
  node_type: memory
  type: reference
  originSessionId: 1c0977d9-1b48-4559-9d38-82f68bda4675
  modified: 2026-12-20T17:44:34.660Z
---

Od 2026-09-21 skill `implement-ado-feature-zebrani` (v5.1) kończy zadanie
tabelą zużycia per silnik → model → sumy: `token-report.py start --task <PBI>`
w Fazie 1b (marker `~/.claude/worker-status/tasks/<PBI>.json`), `report` w Fazie 6.
Skrypt: `~/.claude/bin/token-report.py`. Tylko zadania rozpoczęte markerem —
bez trybu historycznego (decyzja użytkownika).

Źródła (zweryfikowane 2026-09-21):
- **Claude**: `~/.claude/projects/*/<sid>.jsonl` + `<sid>/subagents/agent-*.jsonl`
  (+ `.meta.json` z `agentType`). Rekord `assistant` → `message.model`, `effort`,
  `message.usage`. **Jedna odpowiedź = kilka linii** (per blok, `apiBlockIndex`)
  — deduplikuj po `requestId`, inaczej ~1,9× za dużo. Id sesji: `CLAUDE_CODE_SESSION_ID`.
- **Codex**: `~/.codex/sessions/RRRR/MM/DD/rollout-*-<threadId>.jsonl`;
  `turn_context.model/effort`, `token_usage_record` per odpowiedź, `rate_limits`
  w `token_count`. **`input_tokens` zawiera `cached_input_tokens`.** `codex exec
  review` liczy w wątku-dziecku (`parent_thread_id`). Id wątku jest w banerze
  stderr `session id:` — wrapper zapisuje je jako `workerSessionId`.
- **Spark**: skill `external-workers` twierdził „bez śladu” — nieprawda od muse
  1.3: `\\wsl.localhost\Ubuntu\home\damian\.local\share\muse\sessions\RRRR\MM\DD\<id>\session.jsonl`
  (host `wsl`; host `windows` od 2026-11-01 — natywnie `%USERPROFILE%\.local\share\muse\sessions\RRRR\MM\DD\<id>\session.jsonl`, oba katalogi czyta `token-report.py`)
  (+ `subagent/*/session.jsonl`), zdarzenie `payload.event.kind == "model_completed"`
  z `model` i `usage` (`cached_tokens` zawarte w `input_tokens`). `muse exec
  --session-id <GUID v4>` działa — wrapper nadaje własny id.

**Why:** liczby są dokładne, ale rzędy wielkości zaskakują: surowa suma to w 95–99 %
odczyt cache'u (1573: Claude 630 M, z czego 625 M cache read). Bez podziału na
kolumny suma nic nie mówi o koszcie.

Smoke test 2026-09-21 (sesja bfe6e131) przeszedł end-to-end: Spark, Codex
i subagent Haiku policzone po `workerSessionId`, zero ostrzeżeń. Przy okazji:
`-Effort minimal` na `gpt-5.6-luna` = HTTP 400 (wrapper od tego dnia blokuje);
sesja główna raportuje effort `xhigh`, nie `max` z CLAUDE.md — to konfiguracja
sesji, nie błąd raportu.

**Katalog dnia jest LOKALNY (poprawione 2026-09-23).** Rekord stanu niesie UTC,
a Codex i muse zakładają `RRRR/MM/DD` wg zegara lokalnego — przebieg ruszający
między północą lokalną a północą UTC (00:00–02:00 w Polsce latem) leżał pod
„następnym" dniem i raport pokazywał go jako ⚠ z zerowym zużyciem (recenzja
Sola PBI #2137 FE: 5,4 M tokenów zgubione). `_dates_to_check` sprawdza od
tego dnia datę UTC i lokalną. Tego samego dnia błędnie ogłosiłem, że raport
gubi recenzje w wątkach-dzieciach — ta notatka już wtedy mówiła, że je liczy;
najpierw uruchom raport, potem orzekaj.

**Stan pul bez zużycia (2026-09-30):** Codex — ostatnie `rate_limits` z
`primary` ≠ null w rolloutach (`primary` = okno 5 h, `secondary` = tydzień,
`used_percent` = zużyto, `resets_at` epoch); rollouty apki i przebiegi
przerwane limitem mają `primary: null`, szukaj wstecz. Po wyczerpaniu log
wrappera ma „You've hit your usage limit… try again at <data>”. Spark —
od muse 1.4.14 zapas daje `muse usage --json` (wtedy, 2026-09-30, muse nie miał polecenia stanu puli; `session.jsonl` nie niesie limitów, a sygnałem był błąd limitu w logu wrappera). Gemini — `agy -p="/quota"`
w headless nie działa (sprawdzone 2026-11-01); sygnał dają komunikaty wrappera i `~/.claude/limity/gemini-konta.json`.
Claude — `~/.claude/limity/stan.json`. Zapas Codexa i Muse pokazuje też linia `[pule]` hooka.

**How to apply:** sumując rollouty Codexa po oknie czasu nie łącz globów dnia startu
i dnia końca bez deduplikacji — ten sam dzień policzy każdy plik 2× (mój błąd
w rzucie próbnym, wykryty przez wykonawcę). Równoległe starty Sparka (5 s
odstępu) uniemożliwiają atrybucję po oknie — tylko `workerSessionId`. Zob.
[[wykonawca-moze-zlecic-zadanie-dalej]], [[spark-nie-zapisze-poza-workspace]].
