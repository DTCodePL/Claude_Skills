---
name: tabela-prettiera-w-agents-md-to-spacje
description: "Tabela markdown wyrównana Prettierem w AGENTS.md zjadała ~8,4 kB samych spacji — przekroczyła limit 64 000 B i od 2026-09-24 wywalała FE CI; role jako lista"
metadata:
  node_type: memory
  type: reference
  originSessionId: a382c3e4-362e-4d28-b63c-fda616a890c6
  modified: 2026-09-25T19:28:31.360Z
---

Prettier wyrównuje tabelę markdown do najdłuższej komórki w kolumnie. Tabela
ról w `ZebraniFE/AGENTS.md` miała dwie komórki po 884 znaki, więc każdy
z 14 wierszy dostawał dopełnienie: 14,2 kB tabeli, z czego ~8,4 kB spacji.
Commit c239057 (2026-09-24) dopisał wiersz Gemini i plik doszedł do 67 284 B —
krok CI „Instrukcje projektu (zgodnosc kopii + limit Sparka)" padał na `main`
(2 czerwone przebiegi: 24.09 i 25.09). 2026-09-25 tabela → lista `- **Rola** —
…`: 58 693 B, ta sama treść.

**Why:** nikt nie zauważył czerwonego CI przez dobę; `format:check` obejmuje
`AGENTS.md` (`prettier --check .`), więc ręcznego wyrównania nie da się
zostawić.

**How to apply:** w `AGENTS.md` / `CLAUDE.md` repozytoriów nie trzymaj tabel
z długimi komórkami — lista. Po każdej edycji reguł: `wc -c AGENTS.md` (limit
64 000 B, [[spark-obcina-plik-regul-powyzej-64kb]]) i `gh run list --workflow
ci.yml -L 3`. Working copy `ZebraniBE` ma CRLF, `ZebraniFE` LF — kopiując
preambułę między repo, zamień końce linii (zob.
[[zebrani-instrukcje-to-dwie-osobne-kopie]]).
