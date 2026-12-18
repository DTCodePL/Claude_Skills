## Faza 2 — Wykonanie: architekt + linie wykonawcze + recenzent

Czytasz ten plik przed pierwszą falą, razem z sekcją «Faza 2» z `fazy-projektu.md`; routing z Fazy 2 (kwalifikacja, macierz, wybór linii i recenzentów, limity, high-stakes, pułapki) jest w `rdzen.md`.

Główny wątek nigdy nie jest wykonawcą tego, co da się zlecić:

1. **Projektujesz** — podejmujesz z góry każdą decyzję (nazwy, pliki, tokeny,
   kształt API, przypadki brzegowe), żeby wykonawca nie musiał zgadywać.
   Fakty z repo z więcej niż ~3 plików zbiera `zwiadowca` (Haiku — odczyt
   kontekstu ~20× tańszy niż w sesji architekta); sam czytasz tylko diff
   i pliki potrzebne do decyzji.
2. **Dzielisz na fale i dysponujesz** — briefy fali o rozłącznych zbiorach
   plików wysyłasz naraz w jednej wiadomości, każde na linię zakwalifikowaną
   i wybraną dla briefu; fala zależna od plików poprzedniej startuje dopiero
   po jej walidacji i niezależnej recenzji. Każdy brief dostaje pełną
   specyfikację plus właściwe sekcje `AGENTS.md`, klauzulę "jeśli premisa w tej
   specyfikacji jest błędna, ZATRZYMAJ SIĘ i zgłoś zamiast wykonywać
   dosłownie" oraz wymaganą sekcję raportu "Co uważasz za błędne w tej
   specyfikacji?". Każdy brief piszący kod albo test cytuje sekcję „Kod
   dla człowieka, nie dla agentów” z globalnego `CLAUDE.md`. Brief
   implementacji i brief korekty podaje też ścieżki
   dokumentów z mapy, które jego zakres realizuje, i ma drugą wymaganą
   sekcję raportu: **„Odchylenia od dokumentacji”** — zachowania, napisy
   i reguły wdrożone inaczej, niż mówi brief albo dokument, oraz te, których
   żaden dokument nie opisuje, z `plik:linia` — albo jawnie „brak”.
3. **Walidujesz raz na falę** — nigdy na słowo wykonawcy. Dowodem zamykającym
   zadanie jest diff, lint, testy, build, zrzut ekranu — nie deklaracja
   sukcesu. Odbiór robi jedno polecenie (od 2026-11-05):
   `python D:\projects\DTCode\Claude_Skills\narzedzia\fala-odbior\fala-odbior.py`.
   `ng test` i `fala-odbior.py --repo` uruchamiasz ze ścieżką z wielką
   literą dysku (`D:\…`). Przy `d:\…` Vitest kończy cały pakiet błędem
   „failed to find the runner”.
   Przed falą piszesz pakiet (`_robocze\<numer>-odbior\pakiet.json`: `stos`
   i `briefy` z `id`, `autor` oraz globami `pliki`) i zapisujesz bazę:
   `--repo <repo> --zapisz-baze <baza.json>`. Po briefie: `--repo <repo>
   --baza <baza.json> --pakiet <pakiet.json> --brief <id>` — tylko pliki
   tego briefu (FE: eslint, stylelint, prettier i zgodność kluczy i18n;
   BE: zakres i statystyka). Błąd i18n w briefie, który nie dotyka
   tłumaczeń, rozstrzygasz po zakończeniu briefów i18n. Po **każdej** fali
   i przed bramą: to samo bez `--brief`, z `--pelny` i `--katalog-logow
   <_robocze\<numer>-odbior>` — zakres całej fali (pliki bez właściciela,
   nakładki), a do tego FE: pełne lint, format, testy, build; BE: build
   i testy. **Pełny zestaw BE** uruchamiasz raz po fali BE i raz przed bramą
   Sol albo bramą potwierdzenia (od 2026-11-16, reguła 14). W procesie
   odbioru ustawiasz zmienną bazy testowej z Fakty projektu («Testy BE»)
   na lokalny `localhost\SQLEXPRESS` według `README.md` repo BE.
   Bez tej zmiennej testy SQL są pomijane.
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 2».
   W logu odbioru sprawdzasz, czy testy SQL rzeczywiście się wykonały.
   Korekty między nimi sprawdzasz bez `--pelny`: `fala-odbior --brief`,
   `dotnet build` i `dotnet test --filter` dotkniętych klas. Zależna fala
   czeka na recenzję tylko wtedy, gdy zależy od recenzowanych plików. Baza odcina
   cudze pliki, nie cudze zmiany: plik zmieniony już przed falą i ruszony
   w fali niesie obie — wymieniasz go w raporcie bramy, a do commita
   bierzesz tylko fragmenty briefu (łatka zawężona do nich, `git apply
   --cached`). Przy częściowym commicie tłumaczeń sprawdzasz klucze
   wymagane przez commitowane zmiany w indeksie poleceniem
   `git show :src/assets/i18n/pl.json`.
   Werdykt ma ≤ 40 linii; pełne logi (`00-werdykt-pelny.log`
   i logi poleceń) czytasz przy błędzie albo werdykcie niejasnym lub uciętym. Przy walidacji fali przenosisz do dziennika rozbieżności każdą
   przyjętą pozycję z obu sekcji raportu i każdą decyzję podjętą po planie,
   a briefy dokumentacji dla nowych wpisów wysyłasz z kolejną porcją pracy.
4. **Zlecasz recenzję od razu po odbiorze jej jednostki** (od 2026-11-16,
   reguła 13; Faza 4b) niezależnemu recenzentowi z innej rodziny niż autor.
   Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 2».
   Jednostki recenzji:
   - **brief z plikami niezmiennika** — recenzja per brief (Wonder Full
     `max`);
   - **briefy bez niezmiennika** — jedna recenzja na falę i rodzinę autora,
     czyli cały diff fali tej rodziny w jednym przebiegu, po odbiorze
     ostatniego briefu tej rodziny w fali;
   - **feature bez niezmiennika mieszczący się w jednej fali** — jedna
     recenzja na cały feature, gdy recenzent jest z innej rodziny niż
     każdy autor. W pozostałych mieszanych falach dzielisz zmiany według
     autora i każdemu zbiorowi dajesz recenzenta innej rodziny.

   Recenzja biegnie równolegle z następną niezależną falą; czeka na nią
   tylko fala zależna od recenzowanych plików. Nie zastępujesz jej okresową
   oceną routingu.
4a. **Potok zamiast szeregu** (od 2026-11-16, reguła 14). Niezależny brief
   nie czeka na recenzję, korektę ani odbiór innego. Gdy w tle działa jedno
   zadanie, a graf zależności z planu ma niezależne, uruchamiasz je od razu.
4b. **Drobną korektę robisz sam** (od 2026-11-16, reguła 11). Dotyczy
   potwierdzonego znaleziska w plikach bez niezmiennika, z poprawką o znanej
   treści do ~10 zmienionych linii w ≤ 2 plikach. Robisz ją bez briefu
   korekty. Dowodem są ciche sprawdzenia tych plików: eslint i prettier,
   `ng test --include` albo `dotnet test --filter`. Ponownej recenzji nie
   zlecasz, chyba że poprawka zmienia logikę poza wskazanym miejscem.
   Poprawkę wpisujesz do dziennika rozbieżności, jeśli zmienia zachowanie.
   Pliki niezmiennika zawsze wracają do `wykonawca-opus`.
5. **Nie odpytujesz workerów** (od 2026-11-05). Wrapper uruchamiasz w tle
   (domyślnie `-Console summary`: linia startu, raport końcowy, zmiany
   w repo i ścieżka logu) i czekasz na powiadomienie. Logu ani
   `worker-status` nie czytasz w trakcie przebiegu; po nim — tylko przy
   błędzie i tylko potrzebny fragment.

**Tory poboczne równolegle** (decyzja użytkownika 2026-09-25, reguła 14
globalnego `CLAUDE.md`). Gdy decyzja jest ustalona — w kodzie albo w planie —
prace pochodne ruszają naraz, w jednej wiadomości, a nie jedna po drugiej
po kodzie:

- **makiety w Figmie** → po wyborze wariantu przez właściciela zlecasz
  brief linii z faktycznym dostępem do Figmy (Claude, Codex albo Gemini po
  potwierdzeniu dostępu; Muse nie). Przypadki brzegowe zostają w wybranym
  wariancie. Gdy QA stoi przez limit odczytu Figmy u testera, to blokada
  jego środowiska. Makiet nie eksportujesz ani tego nie proponujesz.
- **dokumentacja produktowa** (repo i pliki `AGENTS.md` /
  `INSTRUKCJA-DLA-AI.md` z katalogu dokumentacji projektu — patrz Fakty
  projektu, «Dokumentacja» — oraz `status` w front matter) → linia
  kwalifikująca się do tego briefu; **obowiązkowo przy każdej zmianie
  zachowania, napisu, reguły albo decyzji** — to źródło prawdy, nigdy pomijane.
  Każdy wpis dziennika rozbieżności dostaje brief w tej samej fali,
  najpóźniej w następnej; brief obejmuje rozłączne pliki dokumentacji
  (równoległe briefy nie edytują jednego dokumentu);
- **ADO** (nowe taski, komentarze, opisy) → Ty sam; większa porcja to brief
  na wybraną linię z potwierdzonym MCP ADO i właściwymi uprawnieniami;
- **briefy kolejnej fali**, które od tej decyzji zależą.

Czekają wyłącznie na decyzję, którą odzwierciedlają — nie na koniec etapu
ani na siebie nawzajem. Warunek jak w fali: rozłączne cele (inne pliki, inne
strony i ramki Figmy, inne work itemy). Brama potwierdzenia (Faza 5) nadal
wstrzymuje domknięcie — commit, push i statusy końcowe idą dopiero po niej.
Dwa znane ograniczenia współbieżności: w jednej sesji przeglądarki karta jest
wspólna (równolegli workerzy dostają osobne sesje — nazwaną `-s=<nazwa>`
w Playwright CLI, osobny przebieg z `--isolated` w MCP — i sprawdzają
`location.href` przed każdym zrzutem), a równoległa przebudowa jednej sekcji
Figmy zostawia plik widocznie rozbebeszony — uprzedź o tym jednym zdaniem,
gdy użytkownik ogląda plik na żywo.
