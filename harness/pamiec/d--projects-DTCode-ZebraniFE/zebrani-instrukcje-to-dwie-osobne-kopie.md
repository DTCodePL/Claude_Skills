---
name: zebrani-instrukcje-to-dwie-osobne-kopie
description: "Od 2026-11-05 (D1): AGENTS.md = pełne reguły dla wszystkich wykonawców; .claude/CLAUDE.md = odchudzony plik architekta (~8 KB). CI sprawdza zawieranie bloków, nie identyczność."
metadata:
  node_type: memory
  type: project
  modified: 2026-11-16T11:25:23.379Z
  originSessionId: ebb20338-b74f-4115-8eb6-1b5809f368e2
---

Reguły Zebrani.pl żyją w czterech plikach, po dwa na repozytorium. **Od 2026-11-05 to już nie są kopie** (decyzja właściciela D1, plan „tańszy architekt”):

| Plik | Kto czyta | Zawartość |
| --- | --- | --- |
| `ZebraniFE/AGENTS.md`, `ZebraniBE/AGENTS.md` | Muse, Codex, Gemini natywnie; nazwani agenci Claude'a jako pierwszy krok (E3, `omitClaudeMd`) | pełne reguły: Working Mode, sekcje wspólne, standard stosu `FE · …` / `BE · …` |
| `ZebraniFE/.claude/CLAUDE.md`, `ZebraniBE/.claude/CLAUDE.md` | tylko Claude Code (sesja architekta) | nagłówek architekta + indeks sekcji `AGENTS.md` + linia walidacji fali + kontrakt briefu (dosłownie) + sekcje wspólne Planning/Coordinates/Environments/Git (dosłownie) |

- **Zmiana reguły stosu** dotyczy tylko `AGENTS.md` danego repo. Architekt czyta potrzebną sekcję Grepem po nagłówku.
- **Zmiana sekcji wspólnej** (Planning, Coordinates, Environments, Git) albo kontraktu briefu dotyczy czterech plików, bajt w bajt.
- **Od 2026-12-20 `AGENTS.md` jest generowany** z bloków `Claude_Skills/reguly` i `AGENTS.projekt.md` (generator `reguly.py`, CI `reguly.yml`); punkty niżej o CI `instrukcje.yml` i limicie 64 000 B ze starego układu są historią — zob. [[wspolna-sekcja-routingu-we-wszystkich-projektach]].
- **CI obu repo** (krok „Instrukcje projektu (CLAUDE.md zawarty w AGENTS.md + limit Sparka)”) sprawdza, że kontrakt briefu i sekcje wspólne z CLAUDE.md występują dosłownie w `AGENTS.md`, oraz `AGENTS.md` ≤ 64 000 B. Lokalnie: kod kroku z `ci.yml` uruchomiony w korzeniu repo. Sprawdzone w obie strony 2026-11-05.
- **Końce linii:** BE ma CRLF (CLAUDE.md, AGENTS.md, `ci.yml`), FE ma LF. Edytując skryptem, normalizuj i zapisuj z właściwym końcem. Heredoc w Git Bash potrafi zjeść `\\` w kodzie Pythona — skrypt edycji zapisuj plikiem.

- **Limit FE (2026-11-16, PBI #2967):** `ZebraniFE/AGENTS.md` ma 63 621 B przy limicie 64 000 B — zapas ~380 B. Proza jest już zwięzła (Spark `max` znalazł tylko ~1,4 KB bezpiecznych skrótów). Cztery wyjątki marki (PIN sprzedawcy, znaki logowania, Stripe, portfele) żyją w `docs/agents/fe-wyjatki-marki.md`, a w `AGENTS.md` zostały tylko tytuły z DEC i odsyłacz (decyzja właściciela). Następna reguła FE wymaga zrobienia miejsca. Największą rezerwą jest sekcja Working Mode (16,7 KB), ale jej odchudzenie to zmiana polityki dla wszystkich repo i osobne PBI.

**Why:** `.claude/CLAUDE.md` był kopią `AGENTS.md` (64 KB FE / 45 KB BE ≈ 28 tys. tokenów) w podłodze każdego kroku architekta, a architekt nie potrzebuje całego standardu stosu w stałym kontekście (pomiar 25.10–4.11).

**How to apply:** nie przywracaj kopii przez `cp AGENTS.md .claude/CLAUDE.md`. Reguły stosu dopisuj do `AGENTS.md`; sekcje wspólne zmieniaj w czterech plikach naraz. Zob. [[tabela-prettiera-w-agents-md-to-spacje]], [[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]].
