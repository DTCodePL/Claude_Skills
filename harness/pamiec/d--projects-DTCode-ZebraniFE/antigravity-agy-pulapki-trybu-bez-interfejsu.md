---
name: antigravity-agy-pulapki-trybu-bez-interfejsu
description: "Gemini przez Antigravity CLI (agy) w trybie -p: ścieżki tylko bezwzględne, AGENTS.md nie ładuje się sam, odrzucone narzędzie = pusta odpowiedź przy exit 0, 503, schemat stdin stream-json"
metadata:
  node_type: memory
  type: reference
  originSessionId: f5a4ad11-8739-4369-8fdb-9e0bc621745b
  modified: 2026-09-30T07:09:26.422Z
---

Antigravity CLI `agy` 1.2.9 (`%LOCALAPPDATA%\agy\bin\agy.exe`, konto Google AI
Pro) — zmierzone 2026-09-23 przy wpinaniu Gemini jako czwartego silnika:

- **Wejście przez stdin**: `-p= --input-format stream-json --output-format
  stream-json`, jedna linia `{"event":"user","message":{"role":"user","content":[{"type":"text","text":"…"}]}}`.
  `-p` bez wartości zjada następną flagę jako prompt. Schematu nie ma
  w dokumentacji — odczytany z komunikatów błędów binarki.
- **Ścieżki bezwzględne**: `view_file` z `src/…` → „must be an absolute path";
  agent potem krążył >10 min (zabity). W briefie każda ścieżka pełna.
- **`AGENTS.md` nie ładuje się sam** w `-p`, także w `trustedWorkspaces`
  (pytanie o prefiks `zeb` → „NIE ZNAM ZASAD"). Brief każe go przeczytać.
- **Odrzucone narzędzie** (spoza `permissions.allow`) → tura kończy się
  `"response":""` + `denied_actions`, exit 0. Research z wolnym `npm view` tak
  padł; z zakazem poleceń w prompcie przeszedł (0.156.1 i 15–150, ze źródłami,
  cennik czytany w wersji `.md`).
- **503 „Eligibility check failed"** (3 z ~20 przebiegów): przed turą CLI
  woła `loadCodeAssist` na `daily-cloudcode-pa.googleapis.com`; brak werdyktu
  przez 60 s → ponowne wywołanie → 503 → prompt nie idzie, zero tokenów.
  Przejściowa awaria usługi kont Google (research Sola ze źródłami, ten sam
  komunikat u innych tego dnia na StatusGator), nie limit (to 429) i nie
  współbieżność. Brak ustawienia do zmiany; `CLOUD_CODE_URL` i klucz API
  odrzucone. Wrapper ponawia (20/40 s + 0–9 s) — prawdziwe 503 odratowane.
- **Pula**: `agy -p="/quota" --output-format json` odczytuje stan bez
  zużycia (grupy Gemini oraz Claude+GPT, okno 5 h + tydzień). Wartość to
  **pozostało**, nie zużyto; przy wyczerpanym tygodniu okno 5 h pokazuje
  `disabled`. **Strona „Limity wykorzystania" w aplikacji Gemini
  (gemini.google.com) to inna pula** — 2026-09-30 pokazywała 0 % zużycia
  i reset tygodnia 04.10, gdy `agy` miał 0 % pozostałego tygodnia z resetem
  tego dnia o 14:12. Stan Antigravity tylko z `/quota`.
- `settings.json` normalizuje sam `agy` (przestawia klucze, usuwa puste listy).
- Zużycie tylko w zdarzeniu `result`; transkrypty w `brain/<id>` go nie mają.

**Why:** każda z tych pułapek dała pustą albo zawieszoną turę bez błędu —
bez tej wiedzy Gemini wygląda na „nie działa".

**How to apply:** Gemini wołaj wyłącznie przez `worker-run.ps1 -Engine gemini`
(skill `external-workers`, szablon briefu), poleceń nie dopuszczaj
w `permissions.allow`. Powiązane: [[recenzje-sol-astra-spark-dane-i-proba]],
[[spark-nie-zapisze-poza-workspace]].

**Powtórka 2026-09-28 (recenzja dokumentacji etapu 7):** brief recenzji `-Access read` bez jawnego zakazu powłoki — Gemini sięgnął po `run_command` (pewnie `git diff`/grep mimo wklejonego diffu), odrzucenie → pusta tura, wrapper exit 3 po 32 s. Każdy brief Gemini `-Access read` ma zdanie: „Nie uruchamiaj żadnych poleceń powłoki (`run_command`) — używaj wyłącznie `view_file`, `grep_search`, `find_by_name`, `list_dir`; żadnych narzędzi MCP (`call_mcp_tool`) ani przeglądarki; diff masz w briefie” + jawne ścieżki plików, które ma porównać. Druga próba tego samego dnia padła na `call_mcp_tool` (`azure-devops/search_code` — szukał szablonu po nazwie), bo zakaz obejmował tylko powłokę.
