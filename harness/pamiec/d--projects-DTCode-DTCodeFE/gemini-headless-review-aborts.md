---
name: gemini-headless-review-aborts
description: "Recenzja na Gemini (agy, -Access read) kończy się exit 3 bez raportu przy pierwszej odmowie dowolnego narzędzia"
metadata:
  node_type: memory
  type: reference
  originSessionId: 87789856-ade2-47b3-8998-3087d7854a83
  modified: 2026-10-29T10:51:20.900Z
---

Gemini `agy` w trybie `-Access read` przerywa cały przebieg (exit 3, puste wyjście), gdy model spróbuje narzędzia, którego nie ma — `run_command`, a po zakazie powłoki w briefie także MCP ADO. Zakaz w treści briefu nie pomaga. Zmierzone 2026-10-29 na recenzji SQL w DTCodeBE (2 nieudane przebiegi z rzędu).

**How to apply:** recenzje, przy których model może chcieć coś uruchomić (SQL, porównanie wyników, BE), kieruj na Spark `-Access read` albo Sol `-Mode review`; po pierwszym exit 3 od razu przekwalifikuj, bez trzeciej próby. Zob. [[reviewer-trial-log]].
