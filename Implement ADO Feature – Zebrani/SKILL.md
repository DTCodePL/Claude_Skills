---
name: implement-ado-feature-zebrani
description: >
  UŻYWAJ ZAWSZE, gdy użytkownik poda link lub numer Epic/Feature/PBI/Task/Bug
  z Azure DevOps projektu Zebrani.pl i poprosi o zaplanowanie, zaimplementowanie
  lub naprawienie go. Prowadzi od planu z makietami Figmy, przez delegowane
  fale, audyt, niezależną recenzję (high-stakes i bramka końcowa) i dokumentację
  po domknięcie w ADO; obsługuje też Bugi (test-first, dowód
  BEFORE/AFTER). Nie tworzy nowych work itemów ADO — tworzenie:
  `azure-devops-zebrani`.
version: '5.35'
language: pl
project: Zebrani.pl
organization: DTCode
remote:
  github_raw: 'https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/Implement%20ADO%20Feature%20%E2%80%93%20Zebrani/SKILL.md'
  github_page: 'https://github.com/DTCodePL/Claude_Skills/blob/main/Implement%20ADO%20Feature%20%E2%80%93%20Zebrani/SKILL.md'
---

# Implementacja feature'a Zebrani.pl na podstawie ADO

Ten plik jest punktem wejścia procedury dla projektu Zebrani.pl. Loader w repo projektu pobiera go z GitHuba; Krok 0 dociąga resztę plików tej samej wersji. Procedurę niosą `rdzen.md` i pliki faz (mapa niżej); ten plik podaje fakty projektu, SemVer i uzupełnienia potrzebne już w planie.

Skill obsługuje również **Bugi** (test-first: najpierw czerwony test odtwarzający błąd, potem łatka, na końcu ten sam test zielony; dowód BEFORE/AFTER według `faza-3-etap.md` wspólnej procedury).

Loader (wzorzec: `implement-ado-feature-loader Zebrani.md`) jest celowo
**neutralny silnikowo** — nie wymienia silników, modeli ani effortów, bo jego
streszczenie routingu rozjeżdżało się z tym plikiem przy każdej zmianie
(2026-09-28: loader w ZebraniFE wciąż mówił „Opus `max`”, „Gemini do
researchu”, „Codex recenzuje Sparka” i nie znał `wykonawca-opus`). Zmiana
routingu = ten plik + globalny `~/.claude/CLAUDE.md`; loadera nie ruszasz.

## Krok 0 — pobierz pliki procedury

Przed planowaniem ustal raz SHA gałęzi `main` repozytorium `DTCodePL/Claude_Skills` i pobierz wszystkie pliki procedury z tego jednego SHA, żeby pochodziły z tej samej wersji:

```bash
D="${TMPDIR:-/tmp}/implement-ado-zebrani"; mkdir -p "$D"
SHA="$(git ls-remote https://github.com/DTCodePL/Claude_Skills.git refs/heads/main | awk '{print $1}')"
if [ -z "$SHA" ]; then
  echo "STOP: nie udało się ustalić SHA gałęzi main repozytorium DTCodePL/Claude_Skills." >&2
  exit 1
fi
echo "$SHA" > "$D/sha.txt"
B="https://raw.githubusercontent.com/DTCodePL/Claude_Skills/$SHA"
W="$B/Implement%20ADO%20Feature%20%E2%80%93%20wspolne"
P="$B/Implement%20ADO%20Feature%20%E2%80%93%20Zebrani"
for f in rdzen faza-2-fale faza-3-etap faza-4-audyt-scss faza-4b-recenzja faza-4c-zgodnosc-dokumentacji faza-5-brama faza-6-domkniecie; do
  if ! curl -sfL "$W/$f.md" -o "$D/$f.md"; then
    echo "STOP: błąd pobierania $f.md z SHA $SHA — nie pracuj na części plików." >&2
    exit 1
  fi
done
if ! curl -sfL "$P/fazy-projektu.md" -o "$D/fazy-projektu.md"; then
  echo "STOP: błąd pobierania fazy-projektu.md z SHA $SHA — nie pracuj na części plików." >&2
  exit 1
fi
sed '/^## Faza 1 /,$d' "$D/rdzen.md"
```

`rdzen.md` w całości przekracza limit wyniku jednego polecenia i wraca wtedy ucięty, dlatego czytasz go w dwóch częściach. Pierwszą wypisało polecenie wyżej, drugą wypisz osobnym poleceniem:

```bash
D="${TMPDIR:-/tmp}/implement-ado-zebrani"
sed -n '/^## Faza 1 /,$p' "$D/rdzen.md"
```

Przy błędzie ustalenia SHA albo pobrania któregokolwiek pliku **STOP z komunikatem**, bez pracy na części plików i bez odtwarzania procedury z pamięci. Ustalony SHA zapisz w notatkach zadania. Pliki faz czytasz z katalogu `$D` dopiero przy wejściu w fazę (`cat "$D/<plik>"`) i nie pobierasz ich ponownie w trakcie zadania. Po kompakcji kontekstu przeczytaj ponownie `rdzen.md` (w dwóch częściach, jak w Kroku 0) i plik bieżącej fazy.

## Mapa czytania

| Plik | Kiedy czytasz |
| --- | --- |
| Ten `SKILL.md` | na starcie: fakty, SemVer i uzupełnienia do planowania |
| `rdzen.md` | na starcie, po pobraniu: mapa, wstęp, Rola sesji głównej, Dokumentacja produktowa, Lista kroków i postęp, Faza 1, Faza 1b i routing z Fazy 2 |
| `faza-2-fale.md` + `fazy-projektu.md` «Faza 2» | przed pierwszą falą |
| `faza-3-etap.md` + `fazy-projektu.md` «Faza 3» | przed pierwszą walidacją etapu albo przed dowodem Buga |
| `faza-4-audyt-scss.md` + `fazy-projektu.md` «Faza 4» | gdy diff zawiera SCSS, przed bramą |
| `faza-4b-recenzja.md` + `fazy-projektu.md` «Faza 4b» | przy pierwszej odebranej jednostce recenzji |
| `faza-4c-zgodnosc-dokumentacji.md` + `fazy-projektu.md` «Faza 4c» | przed bramą |
| `faza-5-brama.md` + `fazy-projektu.md` «Faza 5» | gdy wynik jest gotowy do akceptacji; gdy commit/push nie jest autoryzowany, już w Fazie 5 przeczytaj pkt 5 w `faza-6-domkniecie.md` i uzupełnienie do pkt 5 w sekcji «Faza 6» pliku `fazy-projektu.md`; raport bramy niesie wypełniony szablon. |
| `faza-6-domkniecie.md` + `fazy-projektu.md` «Faza 6» | po potwierdzeniu właściciela |

## Fakty projektu

| Stała | Wartość |
| --- | --- |
| ADO | organizacja `DTCode`, projekt `Zebrani.pl` |
| Repozytoria | FE `D:\projects\DTCode\ZebraniFE`, BE `D:\projects\DTCode\ZebraniBE`; manifest BE: `ZebraniBE/ZebraniBE.csproj` |
| Dokumentacja | `d:\projects\DTCode\Dokumentacja\Zebrani`; reguły: `AGENTS.md`, `INSTRUKCJA-DLA-AI.md` w tym katalogu |
| Figma | makiety pod linkami z opisu PBI; warianty: Desktop/Mobile × Light/Dark, koperta |
| High-stakes | uwierzytelnianie i sesja, płatności Stripe, PIN sprzedawcy, migracje danych, naliczanie pieczątek, punktów i nagród, kody jednorazowe i limity prób |
| Tester | Piotr Tuński, `Piotr.Tunski@DTCode.pl` |
| QA Sphere | nieużywane od 2026-12-22, tylko na wyraźne polecenie właściciela (Faza 6, pkt 3); projekt `ZEB`; adresy: `https://dtcode.eu1.qasphere.com/project/ZEB/tcase/<seq>` |
| Środowiska i PRE | PRE FE `https://pre.zebrani.pl/version.json`; PRE BE `https://pre.zebrani.pl/api/version`; w UI pasek/stopka FE · BE, jeśli to miejsce pokazuje wersje; wdrożenie wyłącznie ręczne: `.github\workflows\deploy-preprod.yml` przez `workflow_dispatch` (za zgodą właściciela) |
| Porty lokalne | FE `npx ng serve --port 4300 --no-hmr` (z HMR zrzuty `browser-check` potrafią pokazać stary styl); BE `dotnet run --launch-profile http` w `ZebraniBE\ZebraniBE` (port z profilu `http` w `launchSettings.json`) |
| Testy BE | zmienna `ZEBRANI_TEST_SQLSERVER` → `localhost\SQLEXPRESS`, `Integrated Security=true`, `TrustServerCertificate=true`; README: `D:\projects\DTCode\ZebraniBE\README.md`; bez zmiennej testy SQL są pomijane; pełny zestaw ok. 12–13 min |
| Testy E2E | prowadzi kto inny (decyzja użytkownika z 2026-10-04); taski `Manual tests` / `E2e tests` zostają otwarte dla testera |
| Ekrany odniesienia | macierz 2×2 — 360×530 i 1280×720 × Light/Dark; ciemny motyw = klasa `.app-dark` na `<html>` (serwis `ThemeMode`, `core/theme/`); SSR zawsze renderuje Light, motyw z pamięci wraca po hydracji |
| i18n | `pl.json` / `en.json` |
| Skille i loadery | `azure-devops-zebrani`, `implement-ado-feature-zebrani` (wzorzec loadera: `implement-ado-feature-loader Zebrani.md`); wspólny: `qasphere-test-generator` (tylko na polecenie właściciela) |
| Logowanie scenariusza | konta demo `BC_LOGIN`/`BC_PASSWORD`, gdy scenariusz loguje; `TYPESAFE_API_KEY` ze zmiennych użytkownika, gdy scenariusz ma `flows` |
| Inne stałe | — |

## SemVer — niezależne wersje FE/BE (od 5.12, korekta 5.13)

Każde zmienione repo aplikacji (`ZebraniFE`, `ZebraniBE`) dostaje w tym zadaniu niezależny bump SemVer. Poziom wybierasz Ty na podstawie faktycznego diffa, nigdy wyłącznie po typie work itemu w ADO: `major` — breaking contract / usunięte publiczne zachowanie; `minor` — kompatybilna nowa funkcja; `patch` — fix, security, performance, refaktor/build zmieniający artefakt; `none` — sama dokumentacja/testy bez zmian artefaktu. Z całej zmiany bierzesz najwyższy poziom. Uzasadnienie (poziom + które zmiany go wymuszają) wpisujesz do planu (Faza 1) i raportu bramy (Faza 5); o decyzję pytasz tylko przy rzeczywiście niejasnej kompatybilności — nigdy rutynowo o numer.

Arytmetykę liczy deterministyczny skrypt stdlib (kwalifikacja semantyczna jest Twoja — skrypt nie wykrywa breaking change z diffa): `scripts/release_version.py` — pełna lokalna ścieżka Windows: `D:\projects\DTCode\Claude_Skills\Implement ADO Feature – Zebrani\scripts\release_version.py` (w briefach i wywołaniach podawaj zawsze pełną, żeby uruchomienie z cwd repo aplikacji nie było niejednoznaczne) — `--repo` absolutny katalog `--work-item` numer `--bump major|minor|patch|none` [`--initial X.Y.Z`] [`--write`]; bez `--write` tylko podgląd, nic nie zmienia.

- Źródło: `version.json` (`{"version":"X.Y.Z","lastRelease":{"workItem":2290,"baseVersion":"X.Y.Z","bump":"minor"}}`; strikt `X.Y.Z` bez zer wiodących, bez prerelease/build). Brak `version.json` w istniejącym repo to jednorazowe ustalenie `--initial` — honoruj już podaną decyzję startową (FE/BE: `1.0.0`); inicjalizacja zapisuje pierwsze wydanie tego work itemu (`version`=base, `bump:"none"`, `initialized:true`), a powtórzenie tego samego work itemu z dowolnym bumpem zostaje przy tej wersji, bez dodatkowego bumpa. Inny work item gubi `initialized` i bumpuje normalnie od bieżącej wersji.
- Powtórzenie tego samego PBI (poza markerem inicjalizującym) przelicza od `baseVersion` (upgrade patch→minor/major przed wydaniem możliwy, downgrade nigdy); inne PBI startuje od bieżącej wersji. `none` nie rusza markera ani plików. Niespójny lub nieprawidłowy zapis to błąd bez zapisu.
- Idempotencja PBI chroni przygotowanie przed wydaniem: po opublikowaniu wersji każda dalsza zmiana artefaktu wymaga nowego wydania / nowego work itemu, nigdy nadpisania opublikowanego `X.Y.Z`. Przed wydaniem zwaliduj aktualną bazę repo i rozbieżności równoległej pracy — bez automatycznego zgadywania konfliktów. Skrypt nie sprawdza zdalnego opublikowania.
- FE: `package.json` + `package-lock.json` (top `version` i `packages[""].version`); BE: jawny `<Version>X.Y.Z</Version>` w pierwszym `PropertyGroup` w `ZebraniBE/ZebraniBE.csproj`, bez ruszania `PackageReference Version` i reszty XML. Niepoprawny XML, warunkowy pierwszy `PropertyGroup`, warunkowy `<Version>`, wiele `<Version>` albo `<Version>` poza pierwszym `PropertyGroup` to błąd bez zapisu. Repo rozpoznane po plikach; brak albo niejednoznaczność to błąd. Zapis atomowy pojedynczych plików — to nie transakcja FS, więc skrypt weryfikuje każdy plik po zapisie. Bez gita, tagów i `npm`.
- Kolejność: podgląd po stabilizacji zakresu, zapis **przed** quality gates i końcową bramą, a skrypt uruchamia architekt (globalny `CLAUDE.md`, reguła 11): to jedno polecenie, tańsze od briefu. Wersja, bump, ID PBI i manifesty muszą opisywać ten sam artefakt; pliki wersji wchodzą do commita Fazy 6 jak reszta plików zadania. Brak zgody na commit/push nie blokuje lokalnego przygotowania wersji.
- Deploy/restart/rollback nie robią bumpa; rollback pokazuje wersję obrazu. Numeru tego skilla tym narzędziem nie podbijasz.

## Uzupełnienia projektu

Dodatki Zebrani potrzebne już na starcie: do Fazy 1, Fazy 1b i routingu oraz jedna notatka do «Roli sesji głównej». Czytasz je na starcie, razem z `rdzen.md`.

### Rola sesji głównej — Pliki pracy (uzasadnienie zdania o katalogach bez kroku sprzątania)

dawne `_qasphere-*`, `_review-*`, `_weryfikacja-*`, `_pbi*` nie miały kroku
sprzątania i zostawały na zawsze (32 foldery, ~1,2 GB, usunięte 2026-10-19).

### Faza 1 — Zakres PBI (przykład, na końcu punktu)

Przykład: #2913 po dołączeniu migracji 12 kolumn i #2914 przeszedł pełną
ścieżkę high-stakes i trwał 10,6 h aktywnej pracy, a sam walidator FE był
małą zmianą.

### Faza 1b — Taski testerskie (punkt 2, po zdaniu „Stan mówi…”)

`Manual tests` / `E2e tests` (dla Buga `Retest`) zostają nietknięte — to praca testera.

### Routing (Faza 2, Krok 1) — high-stakes

- high-stakes: pliki niosące niezmiennik (uwierzytelnianie i sesja, płatności
  Stripe, PIN sprzedawcy, migracje danych, naliczanie pieczątek, punktów
  i nagród, kody jednorazowe i limity prób) oraz briefy za trudne dla Sonneta
  (współbieżność, niezmienniki bezpieczeństwa, logika przekrojowa z cichym
  błędem) — przydział według «Twardych bramek» globalnego `CLAUDE.md`:
  `wykonawca-opus`, z wyjątkami CZERWONEGO (reguła 2) i ramienia próby C2
  (reguła 14).
