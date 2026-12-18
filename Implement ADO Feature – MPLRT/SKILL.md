---
name: implement-ado-feature-mplrt
description: >
  Planowanie i pełna implementacja feature'a / PBI / taska MPLRT na
  podstawie linku lub numeru Azure DevOps — od Plan Mode (z makietami Figmy
  tylko gdy brief ma link, inaczej ekran opisuje dokumentacja interfejsy/),
  przez rozłączne fale wykonania w potoku, audyt i niezależną recenzję
  (per fala i rodzina autora), aż po bramę potwierdzenia i domknięcie w ADO.
  Claude Opus xhigh pozostaje architektem, dyspozytorem i walidatorem
  w pilotażu; sesja główna nie pisze kodu ani testów. Dla każdego briefu
  najpierw kwalifikuje pary model–native effort według twardych ograniczeń,
  potem wybiera wykonawcę i recenzenta na podstawie lokalnych wyników,
  przewidywanych korekt, czasu do akceptacji i wiarygodnego sygnału
  dostępności. Codex jest pełnoprawnym kandydatem bez czekania na limit
  innej linii. Lista high-stakes MPLRT jest pusta (decyzja właściciela);
  mechanizmy wysokiej stawki — wykonawca-opus dla niezmiennika, recenzja
  per brief niezmiennika, końcowa bramka Sol `max` — stosuje dopiero, gdy
  właściciel listę przywróci. Zachowuje dostęp do Figmy, reguły skilli
  pomocniczych i niezależność rodziny recenzenta. Dokumentację produktową
  (źródło prawdy) aktualizuje na bieżąco w trakcie fal i przed bramą
  sprawdza jej zgodność z tym, co faktycznie zaimplementowano. Plan kończy
  się listą kroków 1…N, a każda wiadomość w trakcie wykonania mówi,
  na którym kroku z ilu jest.
  Na starcie, po zatwierdzeniu planu, PBI/Bug i taski do wykonania idą
  na In Progress. Na końcu, po pushu i przed przekazaniem testerowi,
  uzgadnia przypadki testowe w QA Sphere skillem `qasphere-test-generator`:
  przegląda istniejące w obszarze zmiany (zostaje / aktualizacja / `[Removed]`)
  i dodaje brakujące.
  Obejmuje też Bugi — test-first:
  czerwony test, łatka, ten sam test zielony. UŻYWAJ ZAWSZE, gdy user
  poda link lub numer Epic/Feature/PBI/Task/Bug z Azure DevOps projektu
  MPLRT i poprosi o zaplanowanie, zaimplementowanie i/lub naprawienie go
  — nawet jeśli nie padnie słowo "skill".
version: '1.0'
language: pl
project: MPLRT
organization: DTCode
remote:
  github_raw: 'https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/Implement%20ADO%20Feature%20%E2%80%93%20MPLRT/SKILL.md'
  github_page: 'https://github.com/DTCodePL/Claude_Skills/blob/main/Implement%20ADO%20Feature%20%E2%80%93%20MPLRT/SKILL.md'
---

# Implementacja feature'a MPLRT na podstawie ADO

Ten plik jest punktem wejścia procedury dla projektu MPLRT. Loader w repo projektu pobiera go z GitHuba; Krok 0 dociąga resztę plików tej samej wersji. Procedurę niosą `rdzen.md` i pliki faz (mapa niżej); ten plik podaje fakty projektu, SemVer i uzupełnienia potrzebne już w planie.

## Krok 0 — pobierz pliki procedury

Przed planowaniem pobierz wszystkie pliki procedury naraz, żeby pochodziły z tej samej wersji:

```bash
D="${TMPDIR:-/tmp}/implement-ado-mplrt"; mkdir -p "$D"
B="https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main"
W="$B/Implement%20ADO%20Feature%20%E2%80%93%20wspolne"
P="$B/Implement%20ADO%20Feature%20%E2%80%93%20MPLRT"
for f in rdzen faza-2-fale faza-3-etap faza-4-audyt-scss faza-4b-recenzja faza-4c-zgodnosc-dokumentacji faza-5-brama faza-6-domkniecie; do
  curl -sfL "$W/$f.md" -o "$D/$f.md" || echo "BLAD pobierania: $f.md"
done
curl -sfL "$P/fazy-projektu.md" -o "$D/fazy-projektu.md" || echo "BLAD pobierania: fazy-projektu.md"
cat "$D/rdzen.md"
```

Gdy którykolwiek plik się nie pobierze, zatrzymaj się i zapytaj właściciela, czy kontynuować; procedury nie odtwarzasz z pamięci. Pliki faz czytasz z katalogu `$D` dopiero przy wejściu w fazę (`cat "$D/<plik>"`) i nie pobierasz ich ponownie w trakcie zadania. Po kompakcji kontekstu przeczytaj ponownie `rdzen.md` i plik bieżącej fazy.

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
| ADO | organizacja `DTCode`, projekt `MPLRT` |
| Repozytoria | FE `D:\projects\DTCode\MPLRT_FE`, BE `D:\projects\DTCode\MPLRT_BE`; manifest BE: `MPLRTBE/MPLRTBE.csproj` |
| Dokumentacja | `d:\projects\DTCode\Dokumentacja\MPLRT`; reguły: `AGENTS.md`, `INSTRUKCJA-DLA-AI.md` w tym katalogu |
| Figma | plik MPLRT, fileKey `4wlzvrRUg5fr89LjGDS5Bd` (na start pusty); biblioteka `Primeng Design system (MPLRT)` — kopia Zebrani w dostosowaniu (jej kolory i fonty Zebrani nie są wzorcem; `PROD-PROJEKT-GRAFICZNY`); makiety tylko gdy brief ma link, inaczej ekran opisuje dokumentacja `interfejsy/`; warianty: telefon/tablet/HD × Light/Dark |
| High-stakes | lista pusta (decyzja właściciela, 2026-11-24); logowanie i sesja panelu, przyjmowanie plików i migracje danych to zwykłe briefy; zmiana wprowadzająca płatności, konta użytkowników albo role wraca do właściciela przed planowaniem; mechanizmy wysokiej stawki — dopiero gdy właściciel listę przywróci |
| Tester | Piotr Tuński, `Piotr.Tunski@DTCode.pl`; Bug techniczny: `kontakt@DTCode.pl` (patrz `fazy-projektu.md`, «Faza 6») |
| QA Sphere | projekt `MPL`; adresy: `https://dtcode.eu1.qasphere.com/project/MPL/tcase/<seq>` |
| Środowiska i PRE | PRE FE `https://pre.mplrt.eu/version.json`; PRE BE: metadane z GET `https://api.pre.mplrt.eu/` (wersja assembly); hosty według „Environments” w `D:\projects\DTCode\MPLRT_FE\AGENTS.md`; wdrożenie wyłącznie ręczne: `.github\workflows\deploy-preprod.yml` przez `workflow_dispatch` (za zgodą właściciela); kontenery `jan211` przez MCP Mikrusa |
| Porty lokalne | FE `npx ng serve`, port `4201` z `MPLRT_FE\angular.json`; BE `dotnet run --launch-profile http` w `MPLRT_BE\MPLRTBE` (`http://localhost:5194`, profil `http` z `Properties\launchSettings.json`); kopia instrukcji redaktora też zajmuje 4201 i 5194 |
| Testy BE | zmienna `MPLRT_TEST_SQLSERVER` → `localhost\SQLEXPRESS`, `Integrated Security=True`, `TrustServerCertificate=True`, bez `Initial Catalog`; README: `D:\projects\DTCode\MPLRT_BE\README.md`; bez zmiennej testy SQL są po cichu pomijane |
| Testy E2E | nie robimy (decyzje użytkownika z 2026-10-04 i 2026-12-16); otwarty task `E2e tests` → `Rejected` |
| Ekrany odniesienia | telefon 360×560, tablet 768×1024, HD 1280×720 × Light/Dark; viewporty scenariusza: `mobile`, `tablet`, `desktop` |
| i18n | tylko `pl.json` (jedyny język `pl`, bez wyboru języka w interfejsie) |
| Skille i loadery | `azure-devops-mplrt`, `fix-devops-bug-mplrt`, `implement-ado-feature-mplrt` (wzorzec loadera: `implement-ado-feature-loader MPLRT.md`); wspólny: `qasphere-test-generator` |
| Logowanie scenariusza | kontrakt: `Dokumentacja/MPLRT/architektura-techniczna/uwierzytelnianie.md` (`GET /api/panel/session` → `XSRF-TOKEN`, `POST /api/panel/auth/login` + `X-XSRF-TOKEN` → sesja); istniejące konto (dane `BC_LOGIN`/`BC_PASSWORD` wczytuje proces scenariusza; nie trafiają do briefu ani logu); `TYPESAFE_API_KEY` ze zmiennych użytkownika, gdy scenariusz ma `flows` |
| Inne stałe | dane konta redaktora PRE: `~/.claude/sekrety/mplrt-preprod-redaktor.env` |

## SemVer — niezależne wersje FE/BE (od 5.12, korekta 5.13)

Każde zmienione repo aplikacji (`MPLRT_FE`, `MPLRT_BE`) dostaje w tym zadaniu niezależny bump SemVer. Poziom wybierasz Ty na podstawie faktycznego diffa, nigdy wyłącznie po typie work itemu w ADO: `major` — breaking contract / usunięte publiczne zachowanie; `minor` — kompatybilna nowa funkcja; `patch` — fix, security, performance, refaktor/build zmieniający artefakt; `none` — sama dokumentacja/testy bez zmian artefaktu. Z całej zmiany bierzesz najwyższy poziom. Zadanie, które wydaje instrukcję redaktora, podbija wersję FE co najmniej o `patch` — także gdy FE nie miało innych zmian — bo PDF w `public/instrukcja/` zmienia artefakt FE, a link w panelu dokleja `?v=<wersja FE>`. Uzasadnienie (poziom + które zmiany go wymuszają) wpisujesz do planu (Faza 1) i raportu bramy (Faza 5); o decyzję pytasz tylko przy rzeczywiście niejasnej kompatybilności — nigdy rutynowo o numer.

Arytmetykę liczy deterministyczny skrypt stdlib (kwalifikacja semantyczna jest Twoja — skrypt nie wykrywa breaking change z diffa): `scripts/release_version.py` — pełna lokalna ścieżka Windows: `D:\projects\DTCode\Claude_Skills\Implement ADO Feature – MPLRT\scripts\release_version.py` (w briefach i wywołaniach podawaj zawsze pełną, żeby uruchomienie z cwd repo aplikacji nie było niejednoznaczne) — `--repo` absolutny katalog `--work-item` numer `--bump major|minor|patch|none` [`--initial X.Y.Z`] [`--write`]; bez `--write` tylko podgląd, nic nie zmienia.

- Źródło: `version.json` (`{"version":"X.Y.Z","lastRelease":{"workItem":2290,"baseVersion":"X.Y.Z","bump":"minor"}}`; strikt `X.Y.Z` bez zer wiodących, bez prerelease/build). Brak `version.json` w istniejącym repo to jednorazowe ustalenie `--initial` — honoruj już podaną decyzję startową (w MPLRT wersji startowej nie ustalono — przy pierwszym użyciu pytasz właściciela o `--initial`); inicjalizacja zapisuje pierwsze wydanie tego work itemu (`version`=base, `bump:"none"`, `initialized:true`), a powtórzenie tego samego work itemu z dowolnym bumpem zostaje przy tej wersji, bez dodatkowego bumpa. Inny work item gubi `initialized` i bumpuje normalnie od bieżącej wersji.
- Powtórzenie tego samego PBI (poza markerem inicjalizującym) przelicza od `baseVersion` (upgrade patch→minor/major przed wydaniem możliwy, downgrade nigdy); inne PBI startuje od bieżącej wersji. `none` nie rusza markera ani plików. Niespójny lub nieprawidłowy zapis to błąd bez zapisu.
- Idempotencja PBI chroni przygotowanie przed wydaniem: po opublikowaniu wersji każda dalsza zmiana artefaktu wymaga nowego wydania / nowego work itemu, nigdy nadpisania opublikowanego `X.Y.Z`. Przed wydaniem zwaliduj aktualną bazę repo i rozbieżności równoległej pracy — bez automatycznego zgadywania konfliktów. Skrypt nie sprawdza zdalnego opublikowania.
- FE: `package.json` + `package-lock.json` (top `version` i `packages[""].version`); BE: jawny `<Version>X.Y.Z</Version>` w pierwszym `PropertyGroup` w `MPLRTBE/MPLRTBE.csproj`, bez ruszania `PackageReference Version` i reszty XML. Niepoprawny XML, warunkowy pierwszy `PropertyGroup`, warunkowy `<Version>`, wiele `<Version>` albo `<Version>` poza pierwszym `PropertyGroup` to błąd bez zapisu. Repo rozpoznane po plikach; brak albo niejednoznaczność to błąd. Zapis atomowy pojedynczych plików — to nie transakcja FS, więc skrypt weryfikuje każdy plik po zapisie. Bez gita, tagów i `npm`.
- Kolejność: podgląd po stabilizacji zakresu, zapis **przed** quality gates i końcową bramą, przez delegowanego wykonawcę (brief z doborem per brief wg Fazy 2 — sesja główna nie pisze). Wersja, bump, ID PBI i manifesty muszą opisywać ten sam artefakt; pliki wersji wchodzą do commita Fazy 6 jak reszta plików zadania. Brak zgody na commit/push nie blokuje lokalnego przygotowania wersji.
- Deploy/restart/rollback nie robią bumpa; rollback pokazuje wersję obrazu. Numeru tego skilla tym narzędziem nie podbijasz.

## Uzupełnienia projektu

Dodatki MPLRT do Fazy 1, Fazy 1b i routingu — potrzebne już w planie. Czytasz je na starcie, razem z `rdzen.md`.

### Faza 1 — Instrukcja redaktora (punkt planu, po punkcie „Dokumentacja”)

- **Instrukcja redaktora** — punkt obowiązkowy planu: decyzja „bez
  wydania” z powodem albo „wydanie X, Y lub Z” z listą rozdziałów.
  Wydanie jest potrzebne, gdy zmiana dotyka czegoś, co redaktor widzi
  albo robi w panelu, lub miejsca na stronie publicznej opisanego
  w instrukcji (`DEC-INSTRUKCJA-REDAKTORA`). Poziom: `Y`, gdy dochodzi
  działanie albo zmienia się sposób jego wykonania; `X`, gdy stare
  wydanie wprowadza w błąd w wielu rozdziałach; `Z` w pozostałych
  przypadkach (tekst, zrzuty, te same kroki). Gdy `wersja.json`
  instrukcji ma puste `data`, instrukcja nie była jeszcze wydana:
  zadanie jej nie wydaje (pierwsze wydanie 1.0.0 robi PBI linku
  „Instrukcja” z `npm run wydaj -- --pierwsze
  --fe D:\projects\DTCode\MPLRT_FE`), tylko zapisuje w planie, które
  rozdziały zmieni pierwsze wydanie, i zmienia ich źródła. Wynik
  `npm run wplyw` dopisujesz do tego punktu w Fazie 4c, bo dopiero tam
  istnieje diff zadania — na czystym drzewie narzędzie nie ma czego czytać.

### Faza 1 — Makiety z Figmy (początek punktu, zamiast pierwszego zdania w `rdzen.md`)

- **Makiety z Figmy (warunkowo — plik MPLRT, fileKey `4wlzvrRUg5fr89LjGDS5Bd`,
  jest na start pusty; biblioteka `Primeng Design system (MPLRT)` to kopia
  Zebrani w trakcie dostosowania, a jej kolory i fonty Zebrani nie są
  wzorcem MPLRT — `PROD-PROJEKT-GRAFICZNY`).** Gdy opis PBI
  ma link do makiety: pobierz makiety pod tymi linkami i w planie odwołuj
  się do nich linkami/node-id, nigdy własnym opisem "na oko" — UI ma być
  1:1 zgodne z Figmą.

### Faza 1 — Makiety z Figmy, brak linku (po zdaniu o researchu trendów)

Gdy brief nie ma linku do makiety, ekran opisuje wyłącznie dokumentacja
`interfejsy/` i do niej odwołujesz się w planie.

Jeżeli istnieje task Figma, a brief nie ma linku do makiety, plan wpisuje
ten task do `Rejected` w Fazie 1b, z uzasadnieniem wskazującym dokumentację
`interfejsy/` opisującą ekran.

### Faza 1 — Sprawdzenia w scenariuszu (punkt planu, po punkcie „Scenariusz weryfikacji w przeglądarce”)

- **Sprawdzenia w scenariuszu (od 2026-12-14).** Zrzut oceniany okiem nie
  wystarcza. W dniach 10–14 grudnia 2026 tester zgłosił 48 Bugów, z czego
  około 30 dotyczyło wymiarów niezgodnych z makietą, fokusu i klawiatury albo
  stanów błędu na małym ekranie. Scenariusz zawiera więc asercje
  `browser-check` (`README.md`, sekcja „Sprawdzenia w trybie matrix”):
  - **Wymiary z Figmy** (`expect.measure`). Dla każdego nowego albo
    zmienionego stanu ekranu z makietą plan podaje tabelę wymiarów odczytanych
    z Figmy (`get_design_context`, `get_metadata`), osobno dla każdego
    viewportu: wysokości pól i przycisków, rozmiary ikon, odstępy między
    kluczowymi elementami, marginesy treści od krawędzi, rozmiar okien
    dialogowych i krój nagłówków (`style`). Wartości wspólne bierzesz
    z dokumentacji, nie z pojedynczej makiety: przyciski i ikony
    z `produkt/projekt-graficzny.md`, szerokość kolumny treści
    z `wymagania-przekrojowe/czytelnosc-i-nawigacja.md`. Tolerancja
    domyślna to 1 px, a większą uzasadniasz. Ta sama tabela trafia do briefu
    wykonawcy ekranu.
  - **Stany z kryteriów akceptacji**, każdy jako osobna pozycja `matrix`:
    błąd, ponowny błąd po „Spróbuj ponownie”, ponowienie zakończone
    sukcesem, przekroczenie czasu, pusta lista, otwarte okno dialogowe, długa
    treść. Stan wywołujesz atrapą `network` (przekroczenie czasu przez
    `"hang"`, nie `"abort"`) i krokami. Atrapa nie przechwytuje żądań SSR,
    więc taki stan osiągasz nawigacją kliencką. Na 360×560 główna akcja
    i komunikat stanu są w `expect.visible`, a tam, gdzie dokumentacja mówi,
    dokąd trafia fokus, dochodzi `expect.focus`.
  - **Klawiatura** (`keyboard`) na każdej trasie ze zmienionymi elementami
    interaktywnymi. Stan z otwartym oknem dialogowym sprawdzasz
    z `reverse: true`.
  - **Cele dotyku**: `targetSize` na poziomie scenariusza,
    `{ "min": 44, "viewports": ["mobile", "tablet"] }`, zgodnie
    z `wymagania-przekrojowe/czytelnosc-i-nawigacja.md` (44 px do 991 px;
    decyzja `decyzje/2026-11-29-pola-klikalne.md`). Odnośniki w tekście
    narzędzie pomija samo. Każde inne wyłączenie przez `exclude` uzasadniasz
    w planie wyjątkiem z dokumentacji. Elementy, które mają 44 px także na
    komputerze (nagłówek, menu, pasek mediów), sprawdzasz przez
    `expect.measure`.
  - **Ograniczenie ruchu** (`motion: "reduce"`) dla ekranu z animacją,
    szkieletem ładowania, filmem albo płynnym przewijaniem.
  - Viewporty scenariusza nazywasz `mobile` (360×560), `tablet` (768×1024)
    i `desktop` (1280×720).

### Faza 1 — Bug (po zdaniu o wariancie wyjątku przeglądarkowego)

Błąd wymiaru, fokusu, zasłonięcia, celu dotyku albo animacji dowodzisz
najpierw scenariuszem `browser-check` ze sprawdzeniem, które przed łatką
nie przechodzi, a po niej przechodzi.

Dla Buga bez zmiany zachowania widocznego dla testera (CI/CD, testy,
środowisko testów, narzędzia) zaplanuj retest architekta na CI po pushu.
W kroku domknięcia przewidź dowód CI w `Retest`, komentarz pieczętujący
w Bugu i ustawienie obu na `Done` z przypisaniem do `kontakt@DTCode.pl`;
przekazanie testerowi pomijasz. Szczegóły: `fazy-projektu.md`, «Faza 6».

### Faza 1b — Taski testerskie (punkt 2, po zdaniu „Stan mówi…”)

`Manual tests` (dla Buga `Retest`) zostaje nietknięty — to praca testera.
Otwarty task `E2e tests` ze starszego PBI zamykasz jako `Rejected`: w MPLRT
nie robimy testów E2E (decyzja użytkownika z 2026-12-16).

### Routing (Faza 2, Krok 1) — high-stakes

- high-stakes: **lista MPLRT jest pusta** (decyzja właściciela, 2026-11-24) —
  logowanie i sesja panelu, przyjmowanie plików i migracje danych to zwykłe
  briefy z recenzją innej rodziny; reguły bezpieczeństwa stosu nadal ich
  dotyczą. Zmiana, która wprowadza do serwisu płatności, konta użytkowników
  albo role, wraca do właściciela przed planowaniem. Mechanizmy wysokiej
  stawki z tego skilla (`wykonawca-opus` dla niezmiennika, recenzja per brief
  niezmiennika, bramka Sol `max`) stosujesz dopiero, gdy właściciel listę
  przywróci. Niezależnie od listy briefy za trudne dla Sonneta
  (współbieżność, niezmienniki bezpieczeństwa, logika przekrojowa z cichym
  błędem) idą do `wykonawca-opus` ze znacznikiem `[za trudny dla Sonneta: …]`
  (reguła 3), z wyjątkami CZERWONEGO (reguła 2) i ramienia próby C2
  (reguła 14).
