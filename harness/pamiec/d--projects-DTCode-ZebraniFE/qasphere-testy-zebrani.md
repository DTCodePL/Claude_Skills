---
name: qasphere-testy-zebrani
description: "Gdzie w QA Sphere (projekt ZEB) leżą testy manualne Zebrani.pl — foldery, zakresy seq, konta demo i świadome pominięcia dla każdego zestawu"
metadata: 
  node_type: memory
  type: reference
  originSessionId: b504c37d-d5ce-48e2-962a-aaca89db395c
  modified: 2026-10-25T18:13:10.125Z
---

Testy manualne Zebrani.pl mieszkają w QA Sphere, projekt **`ZEB`**.
Link do pojedynczego przypadku: `https://dtcode.eu1.qasphere.com/project/ZEB/tcase/<seq>`.

## Zasady wspólne dla wszystkich zestawów

- **API nie ma DELETE** (ani REST, ani MCP) — pomyłkę naprawia się `update_test_case`/`PATCH`-em po `seq`, nie kasowaniem ([[qasphere-api-bez-delete]]); `seq 612` był 2026-09-22 obiektem odwracalnych pomiarów formatu (`version` 1→9, treść identyczna).
- **Treść z polskimi znakami** — od 2026-09-22 zmierzone, że diakrytyki przechodzą przez MCP i REST
  ([[qasphere-api-niszczy-diakrytyki]], obalone); zestawy `seq ≤ 612` są ASCII-only z powodu dawnego
  ustalenia i zostają, jak są. Transport od v1.3 skilla: serwer MCP `qasphere` ([[qasphere-mcp-server]]),
  treść w Markdown (pojedynczy `\n` = akapit; pusta linia tylko po liście); REST zapasowo, w HTML.
- Generatory (Python: payloady + POST) żyły w scratchpadzie sesji i nie przetrwały.
  Przy aktualizacji **PATCH po `seq`** jest tańszy niż odtwarzanie generatora.
- ZEB ma **dwa** foldery najwyższego poziomu: korzeń `Zebrani.pl` (id 30) i „Programy klienta” (zmierzone 2026-09-29;
  pochodzenie drugiego nieustalone, zgłoszone użytkownikowi). `qas.py` uznaje za korzeń tylko folder o tytule projektu.
- Hasło kont demo: `Zebrani-Admin3!`, ale `klient.demo` ma `Zebrani-Klient1!` (2026-09-29), a **`wlasciciel.demo` ma `Zebrani-Wlasciciel2!`** (PRE 2026-11-03; seq 1021 miał błędne `Zebrani-Admin3!` — PBI #2368 Q1 to poprawia). W briefie podawaj seq z folderu 108 jako źródło hasła `wlasciciel.demo`, nie 1021. Pozostałe: [[zebrani-konta-demo-w-skryptach-seed]].

## Zestawy

| Zestaw | Foldery | seq | Data |
| --- | --- | --- | --- |
| Kody QR właściciela (PBI #1523/#1524/#1525) | 59–64 | 489–552 (64 szt.) | 2026-09-15 |
| Sprzedawcy właściciela (Feature #1493, PBI #1494–#1497) | 65–70 | 553–603 (51 szt.) | 2026-09-16 |
| Kontekst konta w lewym menu (PBI #2121) | 71 › 72 | 604–612 | 2026-09-18 |
| Klienci właściciela (Feature #1573 + poprawki #2226–#2230) | 73 › 74–80 | 613–678 (66 szt.) | 2026-09-22 |
| Skanowanie kodu przez klienta (PBI #2137) | 71 › 81 oraz 82 › 83–87 | 679–729 (51 szt.) | 2026-09-23 |
| CR #2263 alfabet bez O/I/L/B i limit prób + Bug #2264 | 82 › 88 (+ #749 w 85) | 730–750 (21 szt.) + aktualizacje 525, 689, 690, 694, 698, 712, 719–721, 723 | 2026-09-23 |
| Kupon w ramce marki (PBI #2273) | 58 › 89 (A1–A11, PDF) oraz 82 › 90 (B1–B4, zapis N) | 751–765 (15 szt.) + aktualizacje 525, 693, 709, 729, 749 | 2026-09-23 |
| Motyw od pierwszej chwili (Bug #2349) | 30 › 103 „Wybór motywu” › 104 | 865–877 (13 szt.) | 2026-09-26 |
| Ustawienia (Feature #1755, PBI #1756–#1762) | 30 › 105 „Ustawienia” › 106 (1756), 107 (1758), 108 (1757), 109 (1759), 110 (1760), 114 (1761), 115 (1762) | 242 szt. razem; 1756 = 878–922, 1761 = 32 szt. (m.in. 1051–1082), 1762 = 1089–1126 (38 szt.) + aktualizacje 1051, 1057, 1075, 1076, 1081, 1082 (v2); PBI #2617 (edytor godzin, „Zamknięte” i przełącznik) = 1180–1182 w 114 + wymaganie #2617 dopisane do 1071–1074, 1080, 1082 | 2026-09-27…30 |

**Zasady programu (PBI #1762, 2026-09-29):**
- Przypadki opisują zachowanie **poprawne**, a znane defekty (Bug #2556 dwa toasty, #2557 przełącznik poziomu przy odmowie granic, #2558 sekcja zasad edytowalna po wykryciu zamknięcia) tester oznacza jako nieudane z linkiem — decyzja użytkownika. Nie „obchodź” Buga odświeżeniem w kroku; tak zrobił Spark w 1076 i trzeba było przepisać.
- Karencję 24 h testuje SQL przesuwający `EffectiveAt` w przeszłość. Zmianę wprowadza cykl co 60 s, a dispatcher wiadomości działa co 30 s. Każdy przypadek na wspólnym koncie ma też skrypt odczytu i skrypt przywracający (progi, oczekujące zmiany, kolejka wiadomości, poziomy klientów).
- Fakty z seedów:
  - `DeclaredRewardCost` leży w `Programs`, nie w `StampProgramSettings`;
  - nadwyżkę ma włączoną tylko Myjnia; skan pełnej karty bez nadwyżki (Kawiarnia, Piekarnia, Kwiaciarnia) BE odrzuca (`RewardPendingException` → ekran „Masz nagrodę do odbioru” bez karty), więc wynik skanowania z kartą w stanie nagrody daje tylko Myjnia. Brief Q1 Buga #2943 tego nie podał i recenzja zgłosiła niewykonalny 4. skan (P1) — przed briefem generatora czytaj ten plik, nie tylko indeks;
  - hasło `klient.demo` = `Zebrani-Klient1!`, nie `Zebrani-Admin3!`;
  - sprzedawca `+48504444444` jest przypisany tylko do programu `wlasciciel.demo`, więc skutki przy ladzie dla `programy.demo` są poza zestawem.
- F5 z niezapisanymi zmianami otwiera **natywny** dialog `beforeunload`, a nie nakładkę aplikacji. Lista klientów właściciela: `/panel/biznes/klienci`.
- Payloady i `updates-istniejace.json` leżały w `D:\projects\DTCode\_qasphere-1762\` — usunięte 2026-10-19 (sprzątanie, treść jest w QA Sphere). Doraźne skrypty z tamtej sesji zastąpił trwały `qas.py`.

**Motyw od pierwszej chwili (Bug #2349):** folder 103 „Wybór motywu” to moduł dla wymagania przekrojowego
WP-WYBOR-MOTYWU — kolejne testy motywu (np. Bug #2361, zapis motywu systemu) idą tam jako sąsiedni podfolder.
„Pierwsza chwila” sprawdzana przy „Slow 4G” (ustawienie per karta!) oraz deterministycznie przez blokowanie żądań
`*main-*.js` + `*styles-*.css` (ZEB-871). Przypadki „bez zapisu” (869, 870, 875) każą czyścić dane witryny przed każdą
obserwacją, bo aplikacja zapamiętuje motyw systemu po pierwszym wejściu (Bug #2361) — po naprawie #2361 ten warunek
można uprościć. Regresja przycisku motywu świadomie niedublowana: pokrywają ją 780 i 858. Konta: `klient.demo`,
`programy.demo`, sprzedawca `+48504444444`/`1234`. Payloady i `qas_push.py` (JSON-RPC, tryb `--only KEY`, wznawialny)
w scratchpadzie sesji `a106fe70…` — nie przetrwają.

**Kupon w ramce marki (PBI #2273):** payloady i skrypt `qas_push.py` (tryby `push [--only KEY]`, `update`, `verify`)
w scratchpadzie sesji `0f8d0494…` — nie przetrwają; wzór do odtworzenia jak przy #2137. Tag funkcji `kupon-w-ramce` (id 2806).
Logo w danych demo mają **Cukiernia Lukrowa** (`onboarding-kopia2.demo`) i **Kwiaciarnia Zofia** (`onboarding-kopia1.demo`,
seed `Script950002`); nazwa 80-znakowa i najszerszy kod `WWW-WWW-WWW` przygotowywane SQL-em z przywróceniem. Po tej
zmianie adres z kuponu ma identyfikator **bez myślników** — przykłady z myślnikami w starych przypadkach (693, 709, 729)
poprawione; ~20 neutralnych wzmianek `/k/<PublicId>` (adres odczytywany z QR) zostało. Test API (B4 = seq 765) używa
PRAWDZIWEGO kodu w złym zapisie — zmyślony identyfikator dałby 404 zawsze i niczego by nie dowodził.

**CR #2263 (PBI) i Bug #2264:**
- Payloady i skrypt pushu leżały w `D:\projects\DTCode\_qasphere-2263\` — usunięte 2026-10-19 (sprzątanie; treść w QA Sphere, wysyłkę robi `qas.py`, trwały od 2026-09-29).
- Limit nieudanych prób (5 nieznanych kodów z rzędu daje blokadę 1/5/15 min) **blokuje konto testera** przy seryjnym wykonywaniu przypadków z nieznanymi kodami. Przypadki 689, 694, 698, 712, 719–721 i 723 mają w warunku SQL zdejmujący blokadę:
  - `DELETE FROM dbo.LoginThrottles WHERE ScopeCode='ReceiptCodeAccount' AND ScopeKey='<AccountId>'`;
  - `AccountId` bierzesz z `dbo.Accounts` po `Email`.
- `klient.demo` ma w seedzie pełne karty (10/10 z nagrodą), więc naliczenie „na świeżo” wymaga programu bez udziału. W3 użył `administrator.demo` w Kawiarni Dobra Kawa.

**Skanowanie kodu (PBI #2137):**
- Foldery:
  - 81 „Wejścia „Skanuj kod”” leży pod 71 „Layout zalogowany”.
  - Korzeń 82 „Skanowanie kodu przez klienta” ma podfoldery: aparat i wpisanie (83), odrzucenia i błędy (84), adres z kuponu /k/ (85), skutki u właściciela i sprzedawcy (86), a11y/motywy/szerokość (87).
- Konta:
  - klient `klient.demo`; kody generuje `programy.demo` (Kody QR → partia → PDF);
  - współistnienie z kreatorem testuje `onboarding3.demo` (role `{Customer, Owner}`, 3 wolne miejsca);
  - drugie konto do równoległego użycia to `administrator.demo` (ma rolę klienta);
  - sprzedawca `+48504444444` / PIN `1234`.
- Stany z seedu `Script950004`: Piekarnia Pod Chmurką 10/10 → nagroda do odbioru, Spa Rubinowe → najwyższy poziom, Pizzeria Wstrzymana i Bar Zamknięty → nieaktywny.
- SQL tylko dla partii po terminie i ustawienia liczników pod konfetti.
- Świadomie pominięte:
  - konto bez roli klienta (wg RB-KONTO-MODEL-ROL nie istnieje);
  - ręczny pomiar 300/400 ms;
  - zegar telefonu.
- Wysyłka poszła skryptem JSON-RPC ([[qasphere-mcp-server]]), nie 51 wywołaniami narzędzia.

**Kody QR** — podfoldery: lista/filtry (59), krok Podstawy (60), krok Aktywność+Potwierdzenie (61),
menu karty (62), a11y/motywy/mobile (63), stany po wykorzystaniu kodów (64). Ostatni folder wymaga
`UPDATE dbo.ReceiptCodes SET RedeemedAt`, bo produkt nie ma jeszcze skanowania `/k/{id}`.
Konta: `wlasciciel.demo@zebrani.pl` (1 program), `onboarding-kopia2.demo@zebrani.pl` (3 programy —
wolne miejsce, więc nakładka kreatora do odłożenia). Świadomie pominięte (brak implementacji):
e-maile o puli kodów, karta sygnału na Pulpicie, błąd zadania w tle.

**Sprzedawcy** — podfoldery: lista/filtrowanie/stany (66, seq 553–570), dodawanie (67, 571–581),
zmiana PIN-u (68, 582–588), odebranie dostępu (69, 589–597), a11y/motywy/mobile (70, 598–603).
Konta: `onboarding-kopia2.demo` (3 programy) i `onboarding-kopia1.demo` (1 program); kreator
onboardingu zamykany X-em. Testy czasu względnego (567) i kolizji PIN-ów (586) wymagają SQL na
`StaffAssignments.LastLoginAt` / odczytu `Pin`. Świadome odstępstwa opisane testerowi w komentarzach
PBI: jedno okno odebrania + toast (nie Tak/Nie), okno cofnięcia 8 s po stronie serwera, ikona zamiast
ilustracji pustego stanu, teksty sukcesu bez odmiany imion.

**Kontekst menu** — folder 71 „Layout zalogowany” to **pierwszy** folder dla powłoki zalogowanej;
kolejne testy powłoki (header, menu, szuflady) idą pod 71, nie do nowego korzenia. Oczekiwane napisy:
`onboarding1.demo` (osoba prywatna, 1 program) → nazwa programu; `wlasciciel.demo` (firma + 1 program)
→ „Program demonstracyjny”, nie nazwa firmy; `onboarding3.demo` (firma, 3 miejsca, 0 programów) →
„Kawiarnia Maja sp. z o.o.”; `klient.demo` → nic. Źródło reguły: `DEC-NAZWA-JEDYNEGO-PROGRAMU-JAKO-KONTEKST`.
Testy #57 (nazwa obok awatara) i #564 (chipy na Sprzedawcach) są **niezależne** od tej reguły — nie poprawiać.

**Klienci właściciela** — korzeń 73 („Klienci właściciela"), podfoldery: tabela i menu akcji
(74, seq 613–617; Bug #2226/#2227/#2228), filtr programów jako wielokrotny wybór (75, 618–626 + 641;
PBI #2230), wąski ekran (76, 627–640 + 642–643; Bug #2229), lista/filtry/sortowanie (77, 644–655 + 676;
PBI #1574), korekta pieczątek (78, 656–662 + 677–678; PBI #1575), usunięcie z programu (79, 663–668;
PBI #1576), historia karty (80, 669–675; PBI #1577). Pierwszy zestaw ZEB z diakrytykami i z polami
`requirements` (link do work itemu w ADO) oraz `links` (makieta Figma 939-3181 na trzech przypadkach
wyglądu karty). Konta: `programy.demo@zebrani.pl` (8 programów, jedna klientka Klaudia Klientowska —
suma historyczna 126) i `wlasciciel.demo@zebrani.pl` (1 program, klienci bez konta +48 505 555 556
i +48 506 666 667).

**Luki danych demo zmierzone przy tym zestawie** (testy je nazywają zamiast udawać pokrycie):
brak zdarzeń typu „Skorzystanie z korzyści", wszystkie naliczenia idą ścieżką „skan karty" (brak
„kod paragonowy" i „numer telefonu"), brak aktora „Klient", karta +48 505 555 556 nie ma żadnego
zdarzenia (jej historia byłaby pusta wbrew regule [[zebrani-historia-karty-bez-stanu-pustego]]),
jedna osoba na koncie wieloprogramowym uniemożliwia obserwację sortowania i stronicowania bez
przygotowania klientów. Program wstrzymany i zakończony są **nieusuwalne** (backend: 409
`ProgramNotActiveException`). Klucz `LOGGED.CUSTOMERS.REMOVE.ERROR` jest **świadomie nieużywany** —
dialog usunięcia zdaje się na toast z globalnego interceptora, żeby nie dublować komunikatu.

**Obsługa sklepu (PBI #1806/#1807 i #2813, 2026-10-25).**
- Folder 192 „Obsługa sklepu” zawiera seq 1944–1974.
- Podfolder 195 „Zakończenie obsługi po zdarzeniach konta (PBI 2813)” zawiera seq 1975–1986.
- Pułapki, które wyłapała recenzja krzyżowa:
  - **przy oknie 1280×720 pulpit sprzedawcy nie ma** przycisków „Wpisz numer telefonu” i „Zeskanuj kartę klienta” (są w `d-lg-none`). Desktop używa pola „Numer telefonu lub zeskanuj kod klienta” i przycisku „Znajdź kartę”;
  - sprzątanie odbiera dostęp **tylko** sprzedawcy dodanemu w przypadku (imię i nazwisko **oraz** numer), nigdy „każdemu z listy” — programy są wspólne dla wielu testerów;
  - „Bistro Pod Zebrą” (`onboarding-kopia2.demo`) jest **wstrzymany**. Drugi aktywny program dla tej samej osoby to „Program demonstracyjny” (`wlasciciel.demo`, `Zebrani-Wlasciciel2!`), bo jeden numer może być sprzedawcą u różnych właścicieli.
- Dowód `ACCOUNT_SESSION_ENDED`: zakładka Network w ciągu 10 minut od zalogowania, bo token konta żyje 15 minut.

**Wejście gościa z kodu (PBI #2148 → #2800, 2026-10-22).** Folder 190 „Wejście gościa z kodu i zapis
na numer telefonu (PBI 2800)”, seq 1853–1888 (36). Opisują zachowanie docelowe i wykonuje się je
dopiero po wdrożeniu #2800. Przy tym wdrożeniu przypadki przejściowe 710, 711, 726, 1503, 1504
i 1505 (gość kierowany do logowania) trzeba oznaczyć [Removed]; zastępują je 1853, 1857, 1858 i 1872.
- **PRE nie ma w UI działania, które od ręki wstrzymuje albo kończy program.** Seedowe Pizzeria
  Wstrzymana i Bar Zamknięty nie wystarczą, bo kody trzeba wygenerować, póki program jest aktywny.
  Dlatego przypadki 1870, 1871, 1883, 1884 i 1887 zmieniają `ProgramStatusId` Piekarni Pod Chmurką
  zapytaniem SQL (2 = wstrzymany, 3 = zakończony) i w ostatnim kroku przywracają stan.
- Numer bez konta: losowy `+48 600 7xxxxx`, sprawdzony filtrem „Bez konta” na liście Klienci
  właściciela. To sprawdza tylko jeden program, nie cały system.
- Okno prywatne nie omija limitu prób. Znacznik urządzenia powstaje przy pierwszym odczycie,
  a równoległe okna prywatne dzielą jedną sesję.
