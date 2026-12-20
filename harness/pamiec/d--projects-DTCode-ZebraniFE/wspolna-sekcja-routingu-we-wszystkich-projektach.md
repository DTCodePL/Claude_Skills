---
name: wspolna-sekcja-routingu-we-wszystkich-projektach
description: "Od 2026-12-20 reguły wykonawców DTCode mają jedno źródło: bloki Claude_Skills/reguly + AGENTS.projekt.md repo → generator reguly.py; harness (~/.claude) ma źródło w Claude_Skills/harness. sync-routing.py wycofany."
metadata:
  node_type: memory
  type: project
  modified: 2026-12-20T14:25:03.682Z
  originSessionId: 2833ac78-2034-48e6-bf86-051850938c58
---

Decyzja właściciela 2026-12-20: jeden globalny plik wspólnych reguł, a w projektach tylko to, co ich dotyczy; główny plik przechowywany w `Claude_Skills`, „żebyśmy go nigdy nie stracili”.

- **`AGENTS.md` repozytorium jest generowany** — nigdy go nie edytuj. Źródła: wspólne bloki `D:\projects\DTCode\Claude_Skills\reguly\` (`kontrakt-wykonawcy.md`, `fe\NN-*.md`, `be\NN-*.md`) oraz `AGENTS.projekt.md` w korzeniu repo (frontmatter `tytul/stos/produkt/pomin/zastap`, kontenery `# Wstęp`, `# Wspólne dla produktu`, `# Fakty projektu`, `# Wyjątki`; warianty bloków w `.reguly/`). Polecenie: `python Claude_Skills\narzedzia\reguly\reguly.py --generuj --repo <repo>` (`--check`, `--check --wszystkie --korzen D:\projects\DTCode`, `--porownaj <stary>`).
- Nagłówek `AGENTS.md` niesie SHA `Claude_Skills` — najpierw push `Claude_Skills`, potem `--generuj`, inaczej nagłówek ma `+zmiany` i CI `reguly.yml` (każde repo z Actions) odrzuca plik.
- Generator przerywa przy powtórzonym nagłówku `## …`: fakty i wyjątki projektu nie używają nagłówków bloków (`## FE · …`), odstępstwo od bloku idzie przez `zastap`.
- **Harness** (`~/.claude/CLAUDE.md`, agenci, `external-workers`, `bin`, hooki, strażniki Gemini, pamięć) ma źródło w `Claude_Skills\harness\`; instalacja `python Claude_Skills\narzedzia\harness\harness.py --instaluj`, kontrola `--sprawdz`, pamięć w drugą stronę `--zbierz`, skan sekretów `--skanuj` przed każdym pushem (repo PUBLICZNE). Hook SessionStart ostrzega o rozjeździe.
- Pliki architekta `.claude/CLAUDE.md` zostają w repo i mają tylko projekt (koordynaty, środowiska, lista high-stakes); sekcje `(both stacks)` identyczne w FE i BE produktu.
- DomSztukiFE poza systemem ([[domsztuki-nie-ruszac]]). Gałęzie funkcyjne DTCodeFE/BE: commity reguł przez worktree `main`; przy merge'u `AGENTS.md` z `main` + regeneracja.

**Why:** ręczne kopie (sync-routing.py, `instrukcje.yml`) rozjeżdżały się, a `~/.claude` nie miał kopii. **How to apply:** zmiana reguły wykonawcy = blok w `Claude_Skills\reguly` albo `AGENTS.projekt.md` → push `Claude_Skills` → `--generuj --wszystkie`; zmiana harnessu = `Claude_Skills\harness` → `--skanuj` → push → `--instaluj`.
