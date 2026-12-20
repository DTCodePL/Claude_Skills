# harness

Źródło harnessu Claude Code właściciela. Edytujesz pliki tutaj, a `~/.claude` i `~/.gemini` dostają kopie instalowane skryptem `narzedzia/harness/harness.py`. Repozytorium jest publiczne, więc nic stąd nie może zawierać sekretów.

## Co jest gdzie

| W repo (`harness/`) | Na komputerze |
| --- | --- |
| `CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `agents/*.md` | `~/.claude/agents/*.md` |
| `skills/{external-workers,zebrani-design,dtcode-design}/**` | `~/.claude/skills/<nazwa>/**` |
| `bin/*` | `~/.claude/bin/*` (bez `*.bak*`, `__pycache__` i pliku stanu `opus-runs.json`) |
| `settings-hooks.json` | klucz `hooks` w `~/.claude/settings.json` (reszta pliku jest prywatna) |
| `gemini/konto-a/` | `~/.gemini/config/hooks.json` i `hooks/dtcode-guard.ps1` |
| `gemini/konto-b/` | konto WSL `gemini2`, instalowane ręcznie jako root: `instaluj.sh` |
| `pamiec/<katalog>/**` | kopia z `~/.claude/projects/<katalog>/memory/**` (kierunek odwrotny) |
| `skan-dozwolone.txt` | wyjątki skanu sekretów |

## Nowy komputer

1. Sklonuj `Claude_Skills`. Domyślne źródło to `D:\projects\DTCode\Claude_Skills\harness`; przy innym położeniu ustaw zmienną `DTCODE_HARNESS` albo podawaj `--zrodlo`.
2. Zobacz plan: `python narzedzia/harness/harness.py --instaluj --na-sucho`.
3. Zainstaluj: `python narzedzia/harness/harness.py --instaluj`. Nadpisywane pliki trafiają najpierw do `~/.claude/kopie/<data>-harness/`.
4. Konto B Gemini (WSL) zainstaluj ręcznie skryptem `gemini/konto-b/instaluj.sh`.

## Na co dzień

- `harness.py --sprawdz` porównuje repo z `~`. Hook `bin/harness-hook.mjs` robi to samo przy starcie sesji (razem ze sprawdzeniem reguł repozytorium, w jednym budżecie 5 s) i odzywa się jedną linią, tylko przy różnicach.
- Zmieniasz regułę: edytujesz plik w `harness/`, potem `--instaluj`. Zmiana zrobiona prosto w `~/.claude` jest ścieżką awaryjną: `harness.py --zbierz --wszystko` kopiuje ją z powrotem do repo.

## Pamięć projektów

`harness.py --zbierz` kopiuje pamięć projektów, których katalog zawiera `DTCode`, do `pamiec/`. Kopia jest pełna: plik usunięty w źródle znika z repo. Plik, w którym skan znajdzie sekret (także w nazwie pliku), nie trafia do kopii. Projekt, któremu zniknęły wszystkie notatki, traci też kopię; katalog `memory`, którego nie da się odczytać, jest pomijany. Dowiązania i junction w `memory` są pomijane z komunikatem, bez czytania celu. `--zbierz --wszystko` nie kopiuje nowych plików z `~/.claude/bin`, tylko je wskazuje. Jego ścieżka i rodzaj trafienia (bez treści) lądują w `pamiec/WYKLUCZONE.md`.

## Skan sekretów przed pushem

Przed każdym pushem uruchom `python narzedzia/harness/harness.py --skanuj`. Kod wyjścia 1 oznacza niezatwierdzone trafienia: wypisuje `ścieżka:linia: rodzaj`, nigdy wartość. Wyjątki są w `skan-dozwolone.txt` (`ścieżka | rodzaj | fragment wiersza`, fragment jest obowiązkowy, wiersz bez niego to błąd) i dopisuje je architekt po decyzji właściciela. Wiersz z adresem `*.demo@zebrani.pl` i hasłem przechodzi bez wpisu. W `pamiec/` przechodzą wyłącznie adresy kont demo. Plik w nieczytelnym kodowaniu (UTF-16, bajty zerowe) jest trafieniem `kodowanie`. Gdy trafienie jest prawdziwym sekretem, usuń go z pliku i zmień sekret w usłudze, której dotyczy.

## Testy

```
python -m unittest narzedzia/harness/test_harness.py
node --test harness/bin/harness-hook.tests.mjs
```
