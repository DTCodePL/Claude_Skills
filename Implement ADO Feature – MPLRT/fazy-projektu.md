# Uzupełnienia projektu MPLRT do faz 2–6

Czytasz sekcję fazy razem z plikiem tej fazy (mapa: `SKILL.md` projektu, sekcja «Mapa czytania»). Poszczególne punkty mówią, do którego miejsca pliku fazy się odnoszą.

## Faza 2 — MPLRT

### Krok 3 odbioru — testy SQL (zamiast zdania «Bez tej zmiennej testy SQL są pomijane»)

Bez tej zmiennej testy SQL są po cichu pomijane.

### Krok 3 odbioru — uwaga o narzędziu (po zdaniu o logu odbioru)

   Uwaga o narzędziu: `fala-odbior.py` w komunikatach nadal sprawdza
   `ZEBRANI_TEST_SQLSERVER`. W MPLRT sprawdza poprawność samego `pl.json`;
   parzystość kluczy weryfikuje w repozytoriach, które mają też `en.json`.

## Faza 3 — MPLRT

### Dowód w przeglądarce — logowanie (po zdaniu o `TYPESAFE_API_KEY`)

Kontrakt logowania opisuje `D:\projects\DTCode\Dokumentacja\MPLRT\architektura-techniczna\uwierzytelnianie.md`.
`GET /api/panel/session` wydaje `XSRF-TOKEN`, a `POST /api/panel/auth/login`
z nagłówkiem `X-XSRF-TOKEN` tworzy sesję w ciasteczku. Dane konta
(`BC_LOGIN`/`BC_PASSWORD`) wczytuje proces scenariusza; nie trafiają do
briefu ani logu. Korzystasz z istniejącego konta.

### Dowód w przeglądarce — niezaliczone sprawdzenia (po zdaniu o `passedWithoutActions`)

Niezaliczone sprawdzenie (`checks` z `ok: false`) blokuje odbiór jak czerwony
test. Najpierw porównujesz wartość ze scenariusza z Figmą albo dokumentacją:
błąd scenariusza poprawiasz, a defekt aplikacji wraca do autora.

## Faza 4 — MPLRT

Brak uzupełnień.

## Faza 4b — MPLRT

### Bramka końcowa — warunek (początek akapitu, przed słowami «**po** recenzjach etapów»)

Lista high-stakes MPLRT jest pusta (decyzja właściciela, 2026-11-24):
logowanie i sesja panelu, przyjmowanie plików i migracje danych to zwykłe
briefy z recenzją innej rodziny, a zmiana wprowadzająca płatności, konta
użytkowników albo role wraca do właściciela przed planowaniem. Gdy właściciel
listę przywróci i feature dotyka jej pozycji,

## Faza 4c — MPLRT

### Instrukcja redaktora (po triażu, przed «Odbiorem fazy»)

**Instrukcja redaktora** — weryfikacja decyzji z planu na difie zadania.
W katalogu narzędzi instrukcji uruchamiasz (Ty — polecenie czyta lokalne
repozytoria git):

```powershell
cd D:\projects\DTCode\Dokumentacja\MPLRT\instrukcja-redaktora\narzedzia
npm run wplyw -- --fe D:\projects\DTCode\MPLRT_FE --dokumentacja D:\projects\DTCode\Dokumentacja
```

Narzędzie czyta niezatwierdzone zmiany obu repozytoriów i wskazuje
rozdziały do sprawdzenia po identyfikatorach dokumentów interfejsów,
ścieżkach FE i kluczach tłumaczeń (`opisuje` w nagłówku rozdziału);
przy zmianie pliku współdzielonego każe sprawdzić wszystkie rozdziały.
`wplyw` porównuje tylko zmiany w `MPLRT_FE` i w `interfejsy/` — zmiana
w `MPLRT_BE`, `reguly-biznesowe/` albo `procesy-biznesowe/` wymaga
ręcznego porównania z krokami i częściami „Dobrze wiedzieć” rozdziałów.
Wynik dopisujesz do punktu „Instrukcja redaktora” w planie. Gdy wynik
nie zgadza się z decyzją z Fazy 1 (narzędzie wskazuje rozdział, który
plan pominął, albo nic nie wskazuje mimo zmiany opisanego zachowania),
rozstrzygasz na korzyść wydania: brak rozdziału na liście nie zwalnia
z wydania, gdy zmiana dotyka opisanego zachowania.

Gdy `wersja.json` instrukcji ma puste `data`, instrukcja nie była jeszcze
wydana: zadanie jej nie wydaje, tylko zapisuje w planie, które rozdziały
zmieni pierwsze wydanie, i zmienia ich źródła (punkt „Instrukcja redaktora”
w Fazie 1). Wyjątkiem jest PBI linku „Instrukcja”, które robi pierwsze
wydanie: zostawia w `ZMIANY.md` gotową sekcję `## 1.0.0` i kończy
poleceniem `npm run wydaj -- --pierwsze --fe D:\projects\DTCode\MPLRT_FE`
zamiast `--poziom`.

Przy wydaniu brief dokumentacji zmienia tylko źródła instrukcji: tekst
rozdziałów, definicje zrzutów, dane przykładowe i nową sekcję `ZMIANY.md`
z nagłówkiem `## <nowy numer X.Y.Z>` bez daty na górze (numer =
`wersja.json` podbity o wybrany poziom) i punktami `Nowe:`, `Zmienione:`,
`Poprawione:`, `Usunięte:` językiem redaktorki. Resztę robisz Ty, w tej
kolejności: przygotowanie lokalnej kopii (zdanie niżej), `npm run dane`
(zawsze, bez `--rozdzial`: `-NowaBaza` zaczyna od pustej bazy, a rozdziały
wskazują zawody z `00-zawody.yaml`), `npm run zrzuty -- --rozdzial NN-nazwa` dla
każdego zmienionego rozdziału albo `npm run zrzuty` bez `--rozdzial`,
gdy `wplyw` kazał sprawdzić wszystkie, `npm run pdf -- --robocza`
i obejrzenie zmienionych stron, recenzja językowa modelem z innej rodziny
niż autor tekstu (każdy poziom wydania; przy `Z` tylko zmienione strony)
z pytaniem „Co jest niejasne dla osoby bez doświadczenia z komputerem?”,
poprawki, zapisane podbicie wersji FE (sekcja „SemVer” w `SKILL.md` projektu,
co najmniej `patch`; gdy plan przyjął „bez wydania” i FE nie ma jeszcze podbicia
w tym
zadaniu, zlecasz je teraz, bo `wydaj` zapisuje w `wersja.json` instrukcji
bieżącą wersję FE), a na końcu `npm run wydaj -- --poziom X|Y|Z
--fe D:\projects\DTCode\MPLRT_FE` i odbiór PDF. Wersja jest podbijana
dopiero przez `wydaj`, więc poprawki po recenzji nie wymagają drugiego
numeru. Zadanie, które zmienia opisane zachowanie bez nowego wydania
instrukcji, nie jest skończone.

Przygotowanie kopii (szczegóły w `README.md` instrukcji
`d:\projects\DTCode\Dokumentacja\MPLRT\instrukcja-redaktora\README.md`):
kopia uruchamia FE z `D:\projects\DTCode\MPLRT_FE` i BE z
`D:\projects\DTCode\MPLRT_BE`, więc zwolnij porty 4201 i 5194 (zatrzymaj
serwer deweloperski z wcześniejszych faz), uruchom
`powershell -NoProfile -File D:\projects\DTCode\Dokumentacja\MPLRT\instrukcja-redaktora\narzedzia\srodowisko.ps1 -NowaBaza`,
ustaw `INSTRUKCJA_EMAIL` i `INSTRUKCJA_HASLO` z konta demo z README BE (bez
wypisywania) oraz `LANGUAGETOOL_DIR`, a po pracy to samo polecenie
z `-Zatrzymaj`.

### Odbiór fazy — pliki instrukcji (w «Odbiorze fazy»)

Odbiór obejmuje też pliki instrukcji redaktora z tego kroku.

## Faza 5 — MPLRT

### Raport bramy — Instrukcja redaktora (przed punktem «SemVer»)

Oraz punkt **„Instrukcja redaktora”**: decyzja z planu („bez wydania”
z powodem albo „wydanie X, Y lub Z” z listą rozdziałów), wynik
`npm run wplyw`, numer wydania, recenzja językowa (model z innej rodziny
niż autor tekstu) i odbiór PDF.

## Faza 6 — MPLRT

### Pkt 1 — commit przy wydaniu instrukcji (po zdaniu o manifestach)

   Przy wydaniu instrukcji redaktora do commita FE wchodzi też
   `public/instrukcja/instrukcja-panelu-redaktora.pdf` razem z wersją
   FE, a na commicie instrukcji w repo `Dokumentacja` stawiasz znacznik
   `git tag mplrt-instrukcja-v<wersja>` (np. `mplrt-instrukcja-v1.2.0`)
   i wysyłasz go osobno (`git push origin mplrt-instrukcja-v<wersja>`),
   bo sam push gałęzi znaczników nie wysyła.

### Pkt 1 — wdrożenie PRE (po zdaniu «Sam push niczego nie wdraża»)

Kontenery na `jan211` sprawdzasz przez MCP Mikrusa. Nazwy zmiennych
kontenera odczytujesz wyłącznie z `.Config.Env` przez `docker inspect`:
dzielisz każdy wpis przy pierwszym `=` po stronie serwera i wypisujesz tylko
nazwę. Nigdy nie używasz `printenv`.

### Pkt 2 — nagłówek (zamiast nagłówka w pliku fazy)

2. **Statusy tasków deweloperskich** PBI (FE/BE/DB itd. — nie Manual
   tests, ten zostaje otwarty, zwykle już przypisany do testera):

### Pkt 2 — Task Figma (początek punktu; dalej od słów «Figma, nie opis taska…» w pliku fazy)

Plik makiet MPLRT startuje pusty, więc task bez linku do makiety w briefie
idzie do `Rejected` z uzasadnieniem, że ekran opisuje dokumentacja
`interfejsy/`. Gdy brief ma link: dowodem jest makieta w pliku

### Pkt 2 — Bug techniczny (po punkcie o Bugu)

   - **Bug techniczny — retest robi architekt** (decyzja właściciela
     2026-12-07). Dotyczy Buga, który nie zmienia zachowania aplikacji
     widocznego dla testera: przebiegi CI/CD, testy automatyczne,
     środowisko testów, narzędzia. Tester go nie sprawdza. Plan (Faza 1)
     zapisuje to w kroku domknięcia. Po pushu sprawdzasz kryteria
     akceptacji na CI: wynik każdego wymaganego przebiegu, liczby plików
     i testów (bez pominiętych i ponowionych) oraz wymagane braki w logu.
     Wynik wpisujesz w komentarzu do taska `Retest` (tabela kryterium ×
     przebieg). Następnie zapisujesz komentarz pieczętujący w Bugu (pkt 4).
     Po obu komentarzach ustawiasz `Retest` i Bug na `Done` w pkt 8,
     z przypisaniem do `kontakt@DTCode.pl`, a pkt 6 i 7 pomijasz.
     Bug ze zmianą zachowania aplikacji idzie dalej do testera.

### Pkt 3 — projekt QA Sphere (po pierwszym zdaniu)

   Przypadki trafiają do projektu QA Sphere `MPL`.

### Pkt 3 — brief generatora, linki do makiet (po słowach «wyłącznie jako `links`»)

(gdy brief miał link — inaczej pomijasz)

### Pkt 3 — brief generatora, konto redaktora (po zdaniu o werdyktach dla łatki)

Dane konta redaktora PRE są w `~/.claude/sekrety/mplrt-preprod-redaktor.env`.

### Pkt 4 — nagłówek (zamiast nagłówka w pliku fazy)

Dla Buga technicznego zapisujesz go po komentarzu z dowodem CI w `Retest`
(pkt 2), z sekcją dostępności z pkt 5, przed ustawieniem któregokolwiek
z nich na `Done`. Po naprawieniu buga dodaj komentarz bezpośrednio do
work itemu Buga (`wit_work_item_comment_write`), z **nazwą i lokalizacją
testu, który go pieczętuje**, w stałym układzie:

### Pkt 5 — szablon, odczyt (zamiast linii «- Odczyt: …»)

```text
   - Odczyt (hosty według „Environments” w D:\projects\DTCode\MPLRT_FE\AGENTS.md):
     FE — https://pre.mplrt.eu/version.json; BE — metadane z GET
     https://api.pre.mplrt.eu/ (wersja assembly). Dla SHA i run BE
     porównujesz digest obrazu uruchomionego kontenera z digestem
     z przebiegu wdrożenia BE, który wskazuje commit.
```

### Pkt 6 (zamiast treści w pliku fazy)

6. **Stan PBI / Buga → "Ready for tests"** (Bug techniczny: `Done`, patrz
   pkt 2). Przed zapisem zweryfikuj dokładną
   nazwę stanu dla typu work itemu (`Task`, `Product Backlog Item` i `Bug`
   mogą się różnić) przez `mcp__azure-devops__wit_work_item`
   `action: get_type`, żeby nie trafić błędem API na literówkę w nazwie stanu.

### Pkt 7 (zamiast treści w pliku fazy)

7. **Przypisanie PBI / Buga** (`System.AssignedTo`) na testera — **Piotr
   Tuński**, `Piotr.Tunski@DTCode.pl` (Bug techniczny: `kontakt@DTCode.pl`,
   patrz pkt 2).
