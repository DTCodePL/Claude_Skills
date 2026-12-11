---
name: wizualizacja
description: >
  Wizualizacja (makieta) strony internetowej dla klienta DTCode. Wyzwalacze:
  „/wizualizacja”, „zrób wizualizację / makietę strony dla…”, „przygotuj projekt
  strony dla klienta”, „pokaż, jak mogłaby wyglądać ich strona”, a także powrót
  do zaczętej wizualizacji: wklejony wybór kierunków (np. „1A 2C 3B”), „złóż
  gotową stronę”. UŻYWAJ ZAWSZE, gdy user podaje firmę albo adres strony i chce
  zobaczyć nowy wygląd — nawet jeśli nie padnie słowo „skill”. Nie dotyczy
  ekranów własnych aplikacji DTCode (Zebrani, MPLRT, TachoPing).
argument-hint: '<firma, adres strony, wszystko, co wiesz o kliencie>'
version: '1.1'
language: pl
organization: DTCode
remote:
  github_raw: 'https://raw.githubusercontent.com/DTCodePL/Claude_Skills/main/wizualizacja/SKILL.md'
  github_page: 'https://github.com/DTCodePL/Claude_Skills/blob/main/wizualizacja/SKILL.md'
---

# Wizualizacja strony klienta

Właściciel wkleja to, co wie o kliencie. Resztę wymyślasz i robisz Ty. Wracasz do
niego z **działającym podglądem 5 kierunków**, a nie z pytaniami ani opisem stylów.

## 1. Pobierz zasady

Zasady, szablon i przykłady są w prywatnym repo `DTCodePL/Dokumentacja`, w folderze
`Wizualizacje`. Ten skill ich nie powtarza.

```powershell
$repo = 'D:\projects\DTCode\Dokumentacja'
if (Test-Path $repo) { git -C $repo pull --ff-only } else { gh repo clone DTCodePL/Dokumentacja $repo }
```

Przeczytaj w całości cztery pliki z `Wizualizacje\Instrukcje\`:

1. `Tworzenie-wizualizacji.md` — przebieg krok po kroku, obowiązuje dosłownie;
2. `AI-Slop.md` — czego nie wolno;
3. `UI-UX-2026.md` — wzorzec bazowy, kierunki, kroje, kolory, ruch;
4. `Polszczyzna.md` — kontrola tekstów.

Obejrzyj też obrazy z `Instrukcje\wzory\`. To podglądy, które właściciel uznał za dobre.

- `pull` się nie udał, ale pliki są: pracuj na nich i powiedz o tym jednym zdaniem.
- Plików nie ma: zatrzymaj się i zgłoś to. Nie odtwarzaj zasad z pamięci.

## 2. Ustal, od czego zaczynasz

Wszystko, co właściciel napisał po `/wizualizacja`, to dane klienta.

| Co widzisz | Co robisz |
| --- | --- |
| Nazwa firmy albo adres jej strony lub profilu | Zaczynasz od razu. Resztę znajdujesz sam: strona, profile, opinie |
| Ani nazwy, ani adresu | Jedna wiadomość z jednym pytaniem: „Jak nazywa się firma albo jaki ma adres strony?” |
| Folder klienta w `Wizualizacje\` już istnieje | Czytasz jego `README.md` i idziesz od miejsca, w którym praca stanęła |
| Obrazy albo adresy stron, które podobają się właścicielowi | Są wiążącym wzorem: odtwarzasz układ, proporcje i nastrój, a teksty i fakty bierzesz od klienta |
| Wklejony wybór kierunków | Przechodzisz do etapu B |

**Czego nie wiesz, o to nie pytasz.** Godziny, adres, zakres oferty, podstrony,
technologia, odcień koloru: szukasz w źródłach albo decydujesz sam. Decyzję zapisujesz
w `README.md` klienta w sekcji „Założenia”. Faktu bez źródła (cena, termin, opinia,
rodzaj oferty) nie ma na stronie — zamiast niego dajesz treść, którą możesz potwierdzić.

- Dane od właściciela są ważniejsze niż strona klienta. Różnicę zapisujesz w „Założeniach”.
- Życzenia klienta, np. „bez różu” albo „prosto i czysto”, obowiązują we wszystkich 5 kierunkach.
  Kierunki nadal różnią się zdjęciem, nastrojem, krojem i kształtem kart. „Prosto” znaczy przejrzyście,
  a nie pusto: strona nadal ma zdjęcia, ikony i dopracowane detale.
- Telefon i e-mail bierzesz tylko od właściciela albo z oficjalnej strony lub profilu firmy.
- Strona się nie otwiera: szukasz firmy po nazwie. Gdy nic nie znajdziesz, robisz podgląd
  z danych od właściciela i piszesz o tym w wiadomości po etapie A.
- Pliki podane ścieżką kopiujesz do folderu klienta, oryginałów nie ruszasz.
- **Zdjęcia** w podglądzie wczytujesz z adresów na oficjalnej stronie firmy (`<img src="https://…">`),
  bez zapisywania na dysk. Na dysk pobierasz je dopiero za zgodą właściciela, np. „zdjęcia weź
  ze strony”. Gdy zgody nie ma, pytasz o nią w wiadomości po etapie A.
- **Zdjęcia się nie wczytują** (częste na Facebooku i Instagramie), są słabe albo ich nie ma: generujesz
  własne w Figmie (`generate_image`, konto DTCode, zużywa kredyty AI) według kroku 3 z `Tworzenie-wizualizacji.md`.
  Strony z samego tekstu ani pustych ramek „miejsce na zdjęcie” nie pokazujesz. Wygenerowanych zdjęć nie
  podpisujesz jako zdjęć firmy, a ich listę do podmiany zapisujesz w `README.md` klienta.
- **Folder klienta** to nazwa firmy bez spacji i polskich znaków, np. `KwiaciarniaPodLipa`.
  Ta sama nazwa trafi do adresu strony.

## 3. Przebieg

| Etap | Kroki z `Tworzenie-wizualizacji.md` | Kiedy się kończy |
| --- | --- | --- |
| A. Podgląd | 1–6 | Porównanie 5 kierunków działa i jest pokazane. **Tu czekasz na wybór** |
| B. Gotowa strona | 7–8 | Cała lista odbioru zaliczona, gotowa strona pokazana |
| C. Na polecenie | 9, oferta, e-mail, commit i push | Tylko to, o co właściciel poprosił |

Na koniec każdego etapu wpisujesz w `README.md` klienta linię „Stan: …”. Po niej następna
sesja poznaje, od czego zacząć.

Etap A robisz w jednej turze, bez przystanków. Mało czasu nie zmienia liczby kierunków:
gdy właściciel ma mniej niż 3 godziny, robisz 4 sekcje zamiast pełnej strony. Zostaje
5 kierunków i kontrola polszczyzny.

**Podział pracy.** Zdjęcia, pierwszy ekran i teksty każdego kierunku przygotowuje sesja główna,
bo od tego zależy, czy strona sprzedaje. Kodowanie możesz zlecić: każdy kierunek to osobny
folder, więc zlecenia idą równolegle. Wykonawców i recenzenta dobierasz według globalnego
`~/.claude/CLAUDE.md`. Zlecenie zawiera gotowe teksty, zdjęcia, obraz wzoru, opis każdej sekcji i ścieżki do czterech
plików z zasadami. Wykonawca porównuje swój zrzut ze wzorem obok siebie i poprawia go, aż nie wygląda gorzej.

## 4. Wiadomości do właściciela

**Po etapie A.** Najpierw otwórz porównanie w przeglądarce i sprawdź je sam. Wiadomość ma cztery części:

1. link do `<Klient>/wizualizacja/index.html`;
2. prośba: „Przy każdej sekcji kliknij kierunek, który lepiej sprzeda. Potem »Kopiuj wybór« i wklej tutaj.”;
3. najwyżej 3 założenia do sprawdzenia z klientem, każde jako zdanie o tym, co jest teraz na
   stronie, np. „Na stronie jest: <treść> (źródło: <adres>)”;
4. skąd są zdjęcia: pytanie o zgodę na pobranie ze strony klienta albo informacja, że są wygenerowane,
   zużyły kredyty AI Figmy i są do podmiany.

Kierunków nie opisujesz i żadnego nie polecasz. Właściciel wybiera oczami.

**Po etapie B.** Wiadomość ma trzy części:

1. link do gotowej strony;
2. lista wszystkiego, co wygląda inaczej niż w podglądzie, z nazwą sekcji, albo zdanie „Sekcje są takie jak w podglądzie”;
3. niezaliczone punkty odbioru, jeśli są. Gdy brakuje czasu przed spotkaniem, pokazujesz stronę
   z tą listą, a nie ogłaszasz, że jest gotowa.

**Składanie strony:**

- Remis w liczbie wybranych sekcji: bazą jest kierunek wybrany dla nagłówka.
- Właściciel napisał „połącz po swojemu”: zmieniasz przejścia między sekcjami, tła i odstępy.
  Układ i treść wybranej sekcji zostają.

## 5. Zanim napiszesz do właściciela

Wróć do pracy, jeśli prawdziwe jest którekolwiek zdanie:

- wiadomość pyta o styl, kolory, układ, technologię albo liczbę podstron;
- są mniej niż 5 kierunków albo dwa różnią się głównie kolorem;
- pierwszy ekran nie ma dużego zdjęcia albo obok obrazu z `Instrukcje\wzory\` wygląda gorzej;
- eksperyment albo efekt 3D zasłania ofertę firmy;
- opisujesz wygląd, zamiast dać link;
- pliki leżą poza `Dokumentacja\Wizualizacje\<Klient>\`;
- `npm run build` nie przeszedł albo nikt nie obejrzał wyniku;
- na stronie jest liczba, cena lub opinia bez źródła.

## Zmiany w tym skillu

Repo `Claude_Skills` jest **publiczne**: bez danych klientów, cen i kluczy. Zasady
projektowania zmieniasz w `Dokumentacja/Wizualizacje/Instrukcje`, a tutaj tylko przebieg.
