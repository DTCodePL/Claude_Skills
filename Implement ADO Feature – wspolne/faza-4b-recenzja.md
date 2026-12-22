## Faza 4b — Recenzja niezależna (przed bramą)

Czytasz ten plik przy pierwszej odebranej jednostce recenzji, razem z sekcją «Faza 4b» z `fazy-projektu.md`.

**Recenzję uruchamiasz od razu po odbiorze jej jednostki**, przed zależną
falą i bramą potwierdzenia.
Jednostkę recenzji, recenzenta, próbę G4 i recenzję zastępczą bierzesz z reguły 13 globalnego `CLAUDE.md`; nie streszczasz jej tutaj.
Recenzję zastępczą oznaczasz w rejestrze routingu. Po audycie SCSS
sprawdzasz kompletność recenzji przed bramą.

Ponownej recenzji poprawki nie zlecasz po drobnej korekcie z Fazy 2 (krok 4b),
chyba że poprawka zmienia logikę poza wskazanym miejscem.
Liczby recenzji nie limitujesz. Brief recenzenta wymaga sprawdzenia
zgodności z sekcją „Kod dla człowieka, nie dla agentów” z globalnego
`CLAUDE.md` i zgłaszania jej naruszeń jako znalezisk. Wymaga też
sprawdzenia scenariusza każdego P0/P1 przed zgłoszeniem i dosłownego
cytatu linii, a Ty każde P0/P1 potwierdzasz albo obalasz jednym poleceniem
przed poprawką. Architekt odbiera
rzeczywisty diff, lint, format, testy, build i wymagane dowody po każdej fali;
raport wykonawcy ani recenzenta nie jest sam w sobie dowodem.

**Sol:**

Ustaw `$repoFE` na bezwzględną ścieżkę repo FE z Faktów projektu («Repozytoria»).

```powershell
& "$env:USERPROFILE\.claude\bin\worker-run.ps1" `
  -Engine codex -Mode review `
  -Repo "$repoFE" `
  -Model gpt-6.2-sol -Effort high `
  -Title "Recenzja PBI #<numer>"
```

(bez `-BriefFile` wrapper sam dokleja `--uncommitted`; dla repo BE projektu
`-Repo` wskazuje na to repo; ścieżki obu repo: patrz Fakty projektu, «Repozytoria»).
To przykład wywołania Sola `high`, nie automatyczny
przydział; `-Model` i `-Effort` mają odpowiadać parze wybranej w briefie.
`--uncommitted` obejmuje całe drzewo, więc używasz go tylko wtedy, gdy
w drzewie jest wyłącznie recenzowana praca. Przy recenzji briefu w trakcie
fali, przy mieszanej fali i przy cudzej pracy w drzewie Sol dostaje
`-BriefFile` z listą plików briefu albo autora jako instrukcją przeglądu
(wtedy wrapper nie dokleja `--uncommitted`).
Nie wolno objąć recenzją kodu własnej rodziny.

**Muse:** wrapper nie ma dla niego trybu `review`, a Muse nie uruchamia
gita — diff przydzielonego zbioru plików innej rodziny (`git diff HEAD -- <pliki>`)
i listę nowych plików wklejasz do briefu wg szablonu „Recenzja przez Muse"
z `external-workers`; `-Repo` to repozytorium, więc Muse czyta `AGENTS.md`
i dowolne pliki dla kontekstu. Po przebiegu `git status` — recenzja niczego
nie zmienia.

**Gemini:** `worker-run.ps1 -Engine gemini` z jawną konfiguracją
pary `model/native effort` zapisanej w briefie po kwalifikacji i `-Access read`;
effort musi odpowiadać suffixowi identyfikatora modelu, więc pomiń `-Effort`
albo podaj wartość zgodną z suffixem — nigdy sprzeczną. Brief według
sekcji „Gemini (Antigravity CLI `agy`)” skilla `external-workers`:
wklejony diff przydzielonych plików innej rodziny, **wszystkie ścieżki
bezwzględne**, jawne polecenie przeczytania `AGENTS.md` (w trybie bez
interfejsu nie ładuje się sam) i zakaz poleceń powłoki.
Uprawnienia Antigravity dopuszczają tylko odczyt `D:\projects\DTCode`
i stron WWW, więc recenzja z definicji niczego nie zmienia.
**Konto (od 2026-12-02):** konto B w WSL ma wyłącznie Helium i Hydrogen (bez MCP),
więc recenzja Neonem (`-Access read`) idzie bez parametru na konto A —
wrapper sam kieruje tam modele, których B nie ma. Odczyt Helium idzie
bez parametru na B (ścieżki Windows tłumaczy wrapper, ścieżki bezwzględne
dawaj w backtickach); na A tylko z `-GeminiHost windows -GeminiPowod
"<powód>"`, gdy B jest zablokowane albo brief wymaga MCP. Materiał spoza
`D:\projects\DTCode` (np. `~/.claude/bin`) skopiuj do `_robocze`. Przed
kwalifikacją sprawdź `Gemini: …` w linii `[pule]`: przy `zablokowane do …`
wrapper odmówi startu, więc kwalifikujesz inną linię albo czekasz na reset.

**Lokalny sygnał jakości** wspiera recenzje Spark/Gemini. To preferencja do
weryfikowania w rejestrze, nie wyłączność ani warunek limitu dla Sola.

**Recenzent dodatkowy (feature high-stakes):** Gemini Helium `xhigh` na
koncie B (`-Access read`), przy blokadzie B Gemini 4 Neon `high` na koncie A.
Czyta raz cały diff po recenzjach fal i poprawkach, przed bramką Sol `max`,
FE i BE osobno, z wyłączeniem plików napisanych przez Gemini (lista
wyłączeń w raporcie i rejestrze). Potwierdzone znaleziska poprawiasz przed
bramką Sol. Recenzja dodatkowa nie zastępuje recenzji fal ani bramki,
a recenzent dodatkowy nie liczy się do ich niezależności. Po 3 funkcjach
porównujesz w rejestrze routingu potwierdzone i obalone P0/P1 obu recenzji
i decydujesz o utrzymaniu recenzenta dodatkowego.

**Bramka końcowa — `gpt-6.2-sol` `max`, raz na feature wysokiej stawki
(od 2026-10-05; wcześniej Astra).** Gdy feature dotyka pozycji z listy
high-stakes projektu (patrz Fakty projektu, «High-stakes»), **po** recenzjach
etapów i ich poprawkach, a przed bramą potwierdzenia, zlecasz recenzję całego
niescommitowanego diffu feature'a (ta sama komenda, `-Model gpt-6.2-sol -Effort max`,
`-Title "Bramka Sol PBI #<numer> FE|BE"`) — osobno na każde repozytorium,
każde w całości w jednym przebiegu.
Uzupełnienie projektu: `fazy-projektu.md`, sekcja «Faza 4b».
Oba przebiegi puszczasz **równolegle**,
gdy `[pule]` pokazuje zapas okna 5 h Codexa na oba (od 2026-11-16). Przy
sygnale ostrzegawczym albo bez odczytu idą **sekwencyjnie** — dwie równoległe
bramki na dużym diffie potrafią wyczerpać okno Plus. Brief przez
`-BriefFile` (niestandardowe instrukcje; zakres: `git diff HEAD` +
`git status --porcelain -uall`) — sprawdź w nim kontrakt FE ↔ BE z kodem,
bo błędna przesłanka psuje wynik recenzji; klauzula stopu w wersji recenzji
(globalny `CLAUDE.md`, «Kontrakt briefu»). Bramka
**uzupełnia** recenzje etapów, nigdy ich nie zastępuje. Jej niezależność dotyczy plików niosących
niezmiennik high-stakes (pisze je `wykonawca-opus`, w wyjątku CZERWONEGO
Muse Wonder Full `max`, w próbie C2 `wykonawca-sonnet-xhigh`); briefy bez niezmiennika, także pisane przez Codex, mają
niezależność z recenzji fali z rodziny innej niż Codex — bramka czyta
cały diff funkcji w jednym przebiegu (recenzji nie dzielisz na porcje
≤ 5 plików, te dotyczą implementacji/testów Codexa), ale dla nich nie
zastępuje recenzji fali. Wyłącznie `max`, bez obniżania po limicie:
limit Codexa blokuje bramkę do resetu. Darmowy pełny reset Codexa, gdy
`[pule]` go pokazuje, to rezerwa bramki — proponujesz go właścicielowi
zamiast czekania i nie zużywasz go na zwykłe briefy. Bramka raz na feature
łapie defekty, które przeszły recenzje etapów. Znaleziska triażujesz razem
z recenzjami etapów; w raporcie przed bramą zaznaczasz, co znalazła tylko
bramka. Kryterium stawki wpisujesz do planu (Faza 1), nie decydujesz o nim
po fakcie.

**Dlaczego nie Astra (decyzja właściciela 2026-10-05, reguła 6 globalnego
`CLAUDE.md`).** `gpt-6-astra` `max` nie mieści się w ChatGPT Plus (widełki
5–45 wiadomości / 5 h wobec 15–160 Sola 6.1), a 6.1 Sol `max` ma prawie
Intelligence Index Astry `max` (51,8 wobec 52,7) za 4,5× niższy koszt
zadania. Próba Astra/Sol z 2026-09-30 jest zamknięta jako niewykonalna.

**Próba A6 (od 2026-12-19, reguła 14 globalnego `CLAUDE.md`).** W najbliższej
funkcji wysokiej stawki `gpt-6.3-astra` `high` (`-Mode review`) czyta ten sam
diff co bramka, zaraz po Solu `max` i przed poprawkami jego znalezisk; FE i BE
osobno, sekwencyjnie. Przed i po każdym przebiegu zapisujesz z `[pule]` procent
okna 5 h i tygodnia Codexa. Bramką do decyzji właściciela pozostaje Sol `max`;
znaleziska obu przebiegów triażujesz razem i zapisujesz w rejestrze osobno.

Co robisz z wynikiem — **triaż, nie posłuszeństwo** (skill
`superpowers:receiving-code-review` obowiązuje):

1. Każde znalezisko klasyfikujesz: **defekt** (naprawić), **sporne**
   (rozstrzygasz Ty, z uzasadnieniem w raporcie), **fałszywy alarm** (recenzent
   nie zna konwencji repo — np. zgłasza brak `standalone: true`, `p-button`
   zamiast `[pButton]` albo kolor z tokenu jako „błąd"). Fałszywe alarmy
   wypisujesz z jednym zdaniem dlaczego; nie naprawiasz ich.
2. Defekty wracają **do tej samej linii, która pisała kod** (Muse do
   Muse, Gemini do Gemini, `wykonawca` do `wykonawcy`, `wykonawca-opus`
   do `wykonawca-opus`, Codex do wybranej linii Codexa) jako brief korekty
   — nie łatasz sam. Wyjątek to drobna korekta z Fazy 2 (krok 4b): plik bez
   niezmiennika, znana treść, do ~10 linii w ≤ 2 plikach. Po limicie albo rzeczywistym niepowodzeniu ponownie
   kwalifikujesz i wybierasz pary wg Fazy 2; brak bezpiecznej linii oznacza
   zatrzymanie i zgłoszenie blokady.
3. Po korekcie **nie zlecasz drugiej recenzji** — weryfikujesz poprawkę
   dowodem (diff + lint + testy). Druga runda tylko wtedy, gdy korekta
   dotknęła > ~5 plików albo zmieniła kształt API.
4. Do raportu przed bramą dołączasz: liczbę znalezisk w każdej klasie
   i listę spornych z Twoim rozstrzygnięciem.

Diff czysto mechaniczny (i18n, rename, przeniesienie pliku) nie pomija tej
fazy — reguła 13 nie ma wyjątku; kwalifikujesz go jako niską stawkę
i piszesz to wprost w raporcie.

### Rejestr istotnych briefów i okresowa ocena routingu

Po istotnym briefie architekt zapewnia wpis do
`docs/model-routing-evaluation.md` w repozytorium `Claude_Skills`,
zgodnie z kanonicznymi polami wpisu (szablon w sekcji 4 rejestru): neutralny identyfikator lub typ
zadania bez treści biznesowej; archetyp; stawka; niepewność; linia/model/
native effort wykonawcy i recenzenta; dopuszczone alternatywy; powód,
sygnał dostępności i pewność; wynik pierwszego podejścia; liczba rund korekt;
czas do akceptacji; potwierdzone i odrzucone znaleziska z priorytetem;
defekty po odbiorze; wymagane testy i dowody. Wpis obejmuje rzeczywiste
wyniki i zmiany linii; dane jeszcze nieustalone oznaczasz jawnie, zamiast
zgadywać, i uzupełniasz po odbiorze lub wykryciu defektu. Mechaniczne
drobiazgi bez istotnej pracy nie wymagają wpisu.

Rejestr nie zawiera promptów, diffów, danych osobowych, poświadczeń,
tajemnic handlowych ani surowych zestawień tokenów. Nie dubluje
`token-report.py` ani raportu per ADO; Faza 1b i Faza 6 nadal je stosują.

Pierwszy przegląd po **10–15 istotnych briefach**, kolejne po kolejnych
**10–15** albo istotnej zmianie modeli/pomiaru limitów. Istotny błąd lub
kilka kosztownych poprawek uruchamia dodatkowy przegląd. Wyniki oceniasz
per archetyp; mała próbka nie uzasadnia rankingu. To rytm operacyjny,
nie próg statystycznej wystarczalności ani scoring. Recenzja kodu (od razu
po odbiorze jej jednostki) i odbiór dowodów przez architekta (po każdej
fali) obowiązują bez zmian.
