---
name: qas-verify-autolink-to-nie-roznica
description: qas.py verify zgłasza autolinki URL jako RÓŻNICA i ucina długie linie „…” — nie traktuj tego jako błędu wysyłki
metadata:
  node_type: memory
  type: reference
  originSessionId: 0737ef27-0a76-4fae-84d9-8163019fecb9
  modified: 2026-09-30T20:09:57.740Z
---

`qas.py verify` (skill qasphere-test-generator v1.5) porównuje plik z odczytem Markdown z serwera bez normalizacji:
serwer zamienia goły URL w treści (`https://pre.zebrani.pl/kup`) na `[https://…](https://…)`, więc każdy przypadek
z adresem w precondition/krokach wychodzi jako „RÓŻNICA”, a exit bywa 1 przy `--only` i 0 przy pełnym przebiegu.
Wyświetlane linie `plik:`/`live:` są ucinane „…”, więc porównanie z wyjścia bywa nierozstrzygające.

Zmierzone 2026-09-30 przy Bugu #2467 (ZEB-1200…1207): 9 różnic, wszystkie autolinkami.
Sprawdzenie: w wyjściu `verify` zastąp regexem `\[([^\]]+)\]\(\1\)` → `\1` i porównaj; linie ucięte „…”
dociągnij `get_test_case` (MCP) i porównaj pełny tekst. URL w `steps[].data[].text` (plaintext) się nie autolinkuje.

Trwała poprawka należy do skryptu w `Claude_Skills` (normalizacja autolinków w `verify`), nie do sesji.
Powiązane: [[qasphere-indeks]], [[qasphere-mcp-server]].
