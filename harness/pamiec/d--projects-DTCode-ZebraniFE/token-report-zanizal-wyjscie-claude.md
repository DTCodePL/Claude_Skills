---
name: token-report-zanizal-wyjscie-claude
description: "token-report.py do 2026-10-05 zaniżał output/thinking Claude'a (brał pierwszą linię żądania) — stare raporty tokenów w ADO nieporównywalne w kolumnie output"
metadata:
  node_type: memory
  type: project
  originSessionId: f66093b7-4a52-46a1-8f83-35a82ab442c2
  modified: 2026-10-05T14:29:48.125Z
---

`~/.claude/bin/token-report.py` do 2026-10-05 liczył dla Claude'a **pierwszą**
linię transkryptu każdego `requestId`. Claude Code zapisuje jedną odpowiedź
w kilku liniach (po jednej na blok treści); wejście i cache są w nich równe,
ale `output_tokens` i `thinking_tokens` w pierwszej linii to stan z początku
strumienia (np. 3), a końcowa wartość (np. 355) jest w ostatniej. Na PBI #1603
raport podawał output Opusa 2,7 mln zamiast 7,06 mln, Haiku 201 zamiast 37 947.

Naprawione 2026-10-05 (ostatnia linia żądania w pliku; między plikami nadal
pierwszy plik). Sprawdzone różnicowo: calls/input/cache bez zmian, Codex/Spark/
Gemini bez zmian. Kopia sprzed poprawki była w scratchpadzie sesji 1603.

**Why:** kolumny output/thinking Claude'a w raportach tokenów wklejonych do ADO
przed 2026-10-05 są zaniżone kilkukrotnie; input i cache są dobre.

**How to apply:** porównując zużycie z dawnymi raportami, nie ufaj ich kolumnie
output Claude'a — przelicz z transkryptów (ostatnia linia per `message.id`,
ceny jak w `claude-okna-5h.py`). Pomiar z [[pomiar-zuzycia-claude-2026-09-28]]
liczył koszt z transkryptów, więc go to nie dotyczy, o ile użył ostatniej linii.
