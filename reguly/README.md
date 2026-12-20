# Wspólne reguły wykonawców (`reguly/`)

Ten katalog jest jedynym źródłem wspólnych części `AGENTS.md`. Plik `AGENTS.md` każdego repozytorium
**powstaje z bloków stąd i z pliku projektu `AGENTS.projekt.md`**; nie edytuje się go ręcznie.
Generator: `narzedzia/reguly/reguly.py` (Python 3, sama biblioteka standardowa).

## Bloki wspólne

```
reguly/
  kontrakt-wykonawcy.md     jeden blok dla obu stosów
  fe/NN-<temat>.md          standard frontendu (Angular)
  be/NN-<temat>.md          standard backendu (.NET)
```

- `NN` to dwucyfrowa kolejność składania, np. `fe/14-primeng.md`. Plik o innej nazwie w `fe/` albo `be/` jest błędem.
- Blok to gotowy Markdown i **zaczyna się od nagłówka `## …`** (może mieć kolejne `##` i `###`).
- Nagłówki `##` w blokach kodu generator pomija przy dzieleniu na sekcje. Blok kodu zamyka dopiero płotek tego samego znaku (` albo ~) i co najmniej tak długi jak otwierający, więc ``` wewnątrz bloku otwartego przez ```` jest zwykłą treścią.

## Plik projektu `AGENTS.projekt.md`

Leży w korzeniu repozytorium. Frontmatter to proste pola `klucz: wartość` i listy `- element`
(bez cudzysłowów i bez zagnieżdżeń); komentarz zaczyna się od `#` na początku linii albo po spacji.

```markdown
---
tytul: Project Standards — Frontend (Angular 22)
stos: fe            # fe | be
produkt: zebrani    # repozytoria jednego produktu (FE i BE) mają wspólną treść „Wspólne dla produktu”
pomin:              # bloki stosu, które w tym repo nie obowiązują
  - fe/14-primeng.md
zastap:             # blok wspólny → plik w repo z wariantem projektu
  - fe/16-styling.md: .reguly/styling.md
---
# Wstęp
Tekst między tytułem a pierwszym `##` (preambuła).

# Wspólne dla produktu
## Product Facts (both stacks)
…(identyczne we wszystkich repo z tym samym `produkt`)…

# Fakty projektu
## Project Facts for Executors (both stacks)
…
## FE · CRM UI
…

# Wyjątki
## Exceptions
…
```

Treść pliku po frontmatterze dzieli się na **kontenery pierwszego poziomu**: `# Wstęp`, `# Wspólne dla produktu`,
`# Fakty projektu`, `# Wyjątki` (każdy najwyżej raz, w dowolnej kolejności, wszystkie opcjonalne). Treść kontenera
trwa do następnego kontenera albo końca pliku i **trafia do wyniku dosłownie**, bez linii kontenera i bez pustych
linii na brzegach. Może zawierać dowolne `##` i `###` — własne nagłówki projektu zostają w wyniku bez zmian.
Linii `# …` w blokach kodu generator nie liczy jako kontenerów.

Błędem (z nazwą) jest: inny nagłówek `# …` poza blokiem kodu, tekst przed pierwszym kontenerem, pusty kontener,
powtórzony kontener, nieznane pole frontmattera. Dawna składnia `## Fakty projektu` nie działa: taka linia przed
pierwszym kontenerem to „tekst przed pierwszym kontenerem”, a w środku kontenera jest zwykłą treścią.

| Pole | Wymagane | Znaczenie |
|---|---|---|
| `tytul` | tak | nagłówek `# …` wygenerowanego pliku |
| `stos` | tak | `fe` albo `be` — z którego katalogu brać bloki |
| `produkt` | tylko z kontenerem „Wspólne dla produktu” | nazwa produktu, po niej `--check --wszystkie` łączy repozytoria |
| `pomin` | nie | bloki stosu wycięte z wyniku; nieistniejący blok to błąd |
| `zastap` | nie | `blok: ścieżka` — blok wspólny zastępuje plik z repo; wynik zachowuje miejsce bloku. Plik też zaczyna się od `## ` i **musi leżeć w katalogu `.reguly/` repozytorium** (np. `.reguly/styling.md`); inna ścieżka (także `..` i ścieżka bezwzględna) to błąd |

## Wynik `AGENTS.md`

Kolejność (najważniejsze reguły są na początku, bo Antigravity może ucinać plik po 24 000 B):

1. komentarz HTML z nagłówkiem: źródło i SHA, polecenie regeneracji, skrót SHA-256 treści poniżej nagłówka;
2. `# <tytul>`;
3. „Wstęp” (kontener z pliku projektu);
4. kontrakt wykonawcy;
5. „Wspólne dla produktu”;
6. „Fakty projektu”;
7. bloki stosu w kolejności `NN`, bez `pomin`, z podmianą `zastap`;
8. „Wyjątki”.

Kolejność kontenerów w pliku projektu nie ma znaczenia; wynik zawsze ma powyższą.

Między blokami jedna pusta linia, końce linii LF, UTF-8 bez BOM.

SHA w nagłówku to `git rev-parse HEAD` repozytorium `Claude_Skills`. Gdy `reguly/` ma niezatwierdzone zmiany,
generator zapisuje `<sha>+zmiany` i ostrzega: przed pushem repozytorium trzeba wypchnąć `Claude_Skills`
i wygenerować plik ponownie (CI odrzuca `+zmiany`).

## Polecenia

```
python narzedzia/reguly/reguly.py --generuj --repo <repo>
python narzedzia/reguly/reguly.py --generuj --wszystkie [--korzen D:\projects\DTCode]
python narzedzia/reguly/reguly.py --check --repo <repo> [--krotko] [--zrodlo <katalog bloków>] [--sha <sha>]
python narzedzia/reguly/reguly.py --check --wszystkie [--korzen …]
python narzedzia/reguly/reguly.py --sha-z-naglowka --repo <repo>
python narzedzia/reguly/reguly.py --porownaj <stary AGENTS.md> --repo <repo> [--szczegoly]
```

- `--generuj` zapisuje `AGENTS.md` i wypisuje rozmiar. Wynik większy niż 64 000 B **nie jest zapisywany**: poprzedni `AGENTS.md` zostaje, a polecenie kończy się kodem `1`. Zapis jest atomowy (plik tymczasowy w katalogu repozytorium, potem `os.replace`), więc przerwanie nie zostawia ściętego pliku. `--wszystkie` obejmuje katalogi w korzeniu
  (domyślnie `D:\projects\DTCode`), w których jest `AGENTS.projekt.md`. Opcjonalne `--sha` pomija odczyt gita
  (przydatne dla źródła spoza repozytorium).
- `--check` składa plik i porównuje z istniejącym `AGENTS.md`. Kody wyjścia:
  - `0` — zgodne;
  - `1` — różnica (zwięzły `unified diff`, najwyżej 40 linii), błąd w danych albo rozmiar ponad 64 000 B (liczony na prawdziwym pliku z dysku, np. z CRLF, oraz na wyniku generatora); tolerancja CRLF dotyczy tylko porównania treści;
  - `2` — repozytorium nieobjęte generatorem (brak `AGENTS.projekt.md`).
  Z `--krotko` różnica to jedna linia `AGENTS.md różni się od źródła — python …\reguly.py --generuj --repo .`,
  a kod `2` i zgodność nic nie wypisują (kontrakt dla hooka SessionStart). Bez `--sha` generator bierze SHA
  z nagłówka istniejącego pliku, więc samo przesunięcie `HEAD` w `Claude_Skills` nie jest różnicą;
  liczy się treść bloków i pliku projektu. Z `--sha` składa plik dla podanego SHA (tak robi CI).
- `--wszystkie` z nieistniejącym `--korzen` kończy się czytelnym błędem i kodem `2`.
- `--check --wszystkie` sprawdza każde repozytorium i dodatkowo, że treść kontenera „Wspólne dla produktu”
  jest bajt w bajt taka sama we wszystkich repozytoriach z tym samym `produkt`. Rozjazd wypisuje parami repozytoriów (z początkiem diffu).
- `--sha-z-naglowka` wypisuje samo SHA z nagłówka (używa tego CI do pobrania właściwej wersji źródła).
- `--porownaj <stary AGENTS.md> --repo <repo>` służy do weryfikacji migracji. Składa `AGENTS.md` jak `--generuj`, ale **nie zapisuje go**.
  Dzieli stary plik i wynik na sekcje `##` (bez nagłówków w blokach kodu) i wypisuje tabelę:
  nagłówek | status (`identyczna`, `zmieniona`, `tylko w starym`, `tylko w nowym`) | rozmiar sekcji w bajtach stary → nowy.
  Pierwszy wiersz to zawsze `(preambuła)`: tekst między `# tytuł` a pierwszym `##`, bez komentarza HTML z nagłówkiem
  generatora (brak po obu stronach to `identyczna`, `- → -`). Linia `# tytuł` jest porównywana osobno: gdy tytuły się różnią,
  tabela ma wiersz `(tytuł)` (zwykle `zmieniona`); identyczny tytuł nie ma wiersza.
  Nagłówki sekcji dopasowuje po tekście po `## ` bez rozróżniania wielkości liter i spacji na końcu; treść porównuje bez różnic
  w końcach linii i spacjach na końcach linii. Z `--szczegoly` pod tabelą jest `unified diff` każdego wiersza „zmieniona”
  (także preambuły i tytułu; najwyżej 30 linii na wiersz).
  Kod wyjścia: `0` wszystkie sekcje identyczne, `1` są różnice, `2` błąd danych (brak starego pliku albo `AGENTS.projekt.md`, zły plik projektu).

### Rozmiar

- powyżej **24 000 B** — ostrzeżenie z nazwą sekcji `##`, która przekracza tę granicę (Antigravity może ucinać dalszą część);
- powyżej **64 000 B** — błąd (kod `1`), bo Muse nie czyta większych plików.

Z `--krotko` ostrzeżenie 24 000 B jest pomijane, a błąd 64 000 B i różnica są zawsze **jedną linią** (hook bierze pierwszą): np. `AGENTS.md: za duży (N B) i różni się od źródła — python …\reguly.py --generuj --repo .`. Kody wyjścia bez zmian.

## CI w repozytoriach

`ci/reguly.yml` to szablon workflow do skopiowania do `.github/workflows/reguly.yml` repozytorium z `AGENTS.projekt.md`.
Czyta SHA z nagłówka `AGENTS.md`, odrzuca `+zmiany`, pobiera publiczne `DTCodePL/Claude_Skills` w tym SHA
i uruchamia `--check`. Generatora nie trzeba kopiować do repozytorium projektu.

## Zmiana reguł

1. Edytuj blok w `reguly/` (albo `AGENTS.projekt.md` / plik z `zastap` w repozytorium).
2. Zatwierdź i wypchnij `Claude_Skills`.
3. `python narzedzia/reguly/reguly.py --generuj --wszystkie`, potem commit `AGENTS.md` w każdym repozytorium.

Testy generatora: z katalogu `Claude_Skills` — `python -m unittest narzedzia/reguly/test_reguly.py`.
