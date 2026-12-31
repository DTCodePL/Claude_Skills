---
name: nowe-id-modelu-claude-wymaga-klienta
description: "Claude Code odrzuca nieznane ID modelu (unrecognized_model) bez wywołania API — agentów na nowym modelu instaluj dopiero, gdy WSZYSTKIE klienty (VS Code Insiders, desktop, npm) mają wersję, która go zna"
metadata:
  node_type: memory
  type: reference
  originSessionId: 1233fddc-1d97-4c24-bd2f-1e6f58b13d72
  modified: 2026-12-21T20:24:56.162Z
---

Premiera Claude Opus 5.6 i Sonnet 5.6 (2026-12-21): Claude Code 2.1.353 odrzucał `claude-opus-5-6` i `claude-sonnet-5-6` komunikatem `[claude-code:unrecognized_model]`, zanim cokolwiek poszło do API (koszt 0). Działa to dopiero od 2.1.354. Agent w `~/.claude/agents/` z takim ID przestałby działać w każdej sesji starego klienta.

Na tym PC są trzy niezależne klienty, każdy z własną wersją:
- rozszerzenie VS Code **Insiders** (`~/.vscode-insiders/extensions/anthropic.claude-code-<wersja>-win32-x64`, tu chodzi większość sesji);
- aplikacja desktopowa (`AppData\Local\Claude-Data\…\claude-code\<wersja>`);
- CLI z npm (`npm i -g @anthropic-ai/claude-code@<wersja>`; samo `claude` to skrypt pośredni do `bin/claude.exe`).

Jak sprawdzić: procesy `Get-Process claude | Select Path` pokazują wersję w ścieżce. Test modelu: `claude -p --model <id> --effort xhigh --output-format json "ok"` **bez `--bare`** (`--bare` nie czyta logowania abonamentu: „Not logged in”); model, który odpowiedział, jest w polu `"model"` transkryptu sesji. Wersję w Marketplace zwraca POST `marketplace.visualstudio.com/_apis/public/gallery/extensionquery`.

Alias `opus`/`sonnet` (sesja architekta ma `"model": "opus"`) przechodzi na nowy model sam po aktualizacji klienta, a pełne ID w agentach trzeba zmienić w `Claude_Skills/harness` i zainstalować. Wyjątek z 2026-12-21: rozmowa w VS Code wznowiona po restarcie na 2.1.354 dalej odpowiadała jako `claude-opus-5-5`, a wznowiona sesja desktopowa przeszła na 5.6 — model sesji sprawdzaj w transkrypcie (pole `"model"` wpisów `assistant`), nie zakładaj. Powiązane: [[wspolna-sekcja-routingu-we-wszystkich-projektach]], [[aa-api-coding-index-nowych-modeli-opoznia-sie]].
