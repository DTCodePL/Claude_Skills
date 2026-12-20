---
name: wspolna-sekcja-routingu-we-wszystkich-projektach
description: "Od 2026-12-20 reguły wykonawców DTCode mają jedno źródło: bloki Claude_Skills/reguly + AGENTS.projekt.md repo → generator reguly.py; harness (~/.claude) ma źródło w Claude_Skills/harness. sync-routing.py wycofany."
metadata:
  node_type: memory
  type: project
  modified: 2026-12-20T17:45:55.529Z
  originSessionId: 2833ac78-2034-48e6-bf86-051850938c58
---

Decyzja właściciela 2026-12-20: jeden globalny plik wspólnych reguł, a w projektach tylko to, co ich dotyczy; główny plik przechowywany w `Claude_Skills`, „żebyśmy go nigdy nie stracili”. Procedura zmiany, źródła i instalacja harnessu: globalny `CLAUDE.md`, sekcja „Reguły projektów — jedno źródło (właściciel, 2026-12-20)”. Tu tylko fakty i pułapki, których tam nie ma.

- **`AGENTS.md` repozytorium jest generowany** przez `reguly.py` z bloków `D:\projects\DTCode\Claude_Skills\reguly\` (`kontrakt-wykonawcy.md`, `fe\NN-*.md`, `be\NN-*.md`) i `AGENTS.projekt.md` w korzeniu repo — nigdy go nie edytuj ręcznie. Źródłem `~/.claude` jest `Claude_Skills\harness\`.
- `AGENTS.projekt.md`: frontmatter `tytul/stos/produkt/pomin/zastap`, kontenery `# Wstęp`, `# Wspólne dla produktu`, `# Fakty projektu`, `# Wyjątki`; warianty bloków w `.reguly/`. Polecenia generatora: `python Claude_Skills\narzedzia\reguly\reguly.py --generuj --repo <repo>` (`--check`, `--check --wszystkie --korzen D:\projects\DTCode`, `--porownaj <stary>`).
- Kolejność: najpierw push `Claude_Skills`, potem `--generuj` — inaczej nagłówek `AGENTS.md` ma SHA z `+zmiany` i CI `reguly.yml` (każde repo z Actions) odrzuca plik.
- Generator przerywa przy powtórzonym nagłówku `## …`: fakty i wyjątki projektu nie używają nagłówków bloków (`## FE · …`), odstępstwo od bloku idzie przez `zastap`.
- `Claude_Skills` jest repozytorium PUBLICZNYM: `harness.py --skanuj` przed każdym pushem; pliki z sekretem albo prywatnym adresem e-mail zostają poza repozytorium.
- Pliki architekta `.claude/CLAUDE.md` zostają w repo i mają tylko projekt (koordynaty, środowiska, lista high-stakes); sekcje `(both stacks)` identyczne w FE i BE produktu.
- DomSztukiFE poza systemem ([[domsztuki-nie-ruszac]]). Gałęzie funkcyjne DTCodeFE/BE: commity reguł przez worktree `main`; przy merge'u `AGENTS.md` z `main` + regeneracja.

**Why:** ręczne kopie (sync-routing.py, `instrukcje.yml`) rozjeżdżały się, a `~/.claude` nie miał kopii. **How to apply:** zmiana reguły wykonawcy = blok w `Claude_Skills\reguly` albo `AGENTS.projekt.md`, zmiana harnessu = `Claude_Skills\harness`; dalej procedura z globalnego `CLAUDE.md`, z pułapkami powyżej.
