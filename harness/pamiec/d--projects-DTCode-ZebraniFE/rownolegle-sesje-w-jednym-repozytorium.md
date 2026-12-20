---
name: rownolegle-sesje-w-jednym-repozytorium
description: "Kilka sesji Claude Code potrafi pracować naraz w repozytorium Dokumentacja — sprawdź git log i git status przed pisaniem, bo cudza praca wygląda jak Twoja; przed commitem sprawdź gałąź (cudzy checkout feature/* → commit przez worktree main)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 495596d0-0442-4ea7-be4f-b67e6be321ea
  modified: 2026-12-20T17:42:55.456Z
---

Damian uruchamia **kilka sesji Claude Code naraz** na tych samych repozytoriach. 2026-08-27 dwie sesje pisały jednocześnie w `DTCodePL/Dokumentacja`: jedna budowała zadania dla ekranu logowania, druga dla rejestracji.

**Why:** skutki są takie, jakich nie widać z wnętrza jednej sesji.

- **Podwójne źródło prawdy.** Obie sesje utworzyły w `architektura-techniczna/` dokument o tym samym zakresie (`AT-UWIERZYTELNIANIE-I-SESJA` i `AT-UWIERZYTELNIANIE-KONTA`) — dokładnie to, czego zabrania §14 instrukcji. Wykryte dopiero z raportu wykonawcy.
- **Rozstrzygnięcie kontra kwestia otwarta.** Ta sama sprzeczność (zmiana hasła a trwałość sesji) została u mnie rozstrzygnięta decyzją człowieka, a równolegle zapisana jako `KO` twierdząca, że jest nierozstrzygnięta.
- **Znikające i pojawiające się pliki.** Sześć plików zmodyfikowanych na starcie zniknęło ze `status`, bo tamta sesja je scommitowała. Zlecenie oparte na zastanym stanie **przestało być prawdziwe w trakcie wykonywania**.

- **Cudzą pracę można wziąć za scope creep i skasować.** W tej samej sesji subagent napisał w raporcie, że pliki tworzy „równoległy wykonawca", którego nie uruchamiałem. Uznałem to za konfabulację i cofnąłem pięć plików jako wyjście poza zakres — była to ukończona praca drugiej sesji. Uratowała ją wyłącznie kopia zrobiona przed usuwaniem.

**How to apply:**

- **`ListAgents` rozstrzyga to, czego `git status` nie pokaże** — wypisuje równoległe sesje peer. Uruchom je, **zanim** cofniesz cokolwiek, czego nie zlecałeś. Cudza praca w toku i agent po briefie wyglądają w diffie identycznie.
- Zawsze zabezpiecz kopię przed usuwaniem: `git diff` do pliku plus `cp` plików nieśledzonych. To jedyny powód, dla którego tamta praca przetrwała.
- Twierdzenie subagenta o cudzej pracy **weryfikuj, nie odrzucaj** — patrz [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]].
- Przed pisaniem briefu sprawdź `git log --oneline -5` **i** `git status --porcelain`, a nie tylko drzewo plików. Cudzy commit sprzed dziesięciu minut wygląda jak stan wyjściowy.
- W briefie podaj **zastany stan każdego pliku** i każ wykonawcy zweryfikować go na wejściu, a przy rozbieżności zatrzymać się. To zadziałało: wykonawca zatrzymał się zamiast nadpisać cudzą pracę.
- **Nie pisz w briefie, że rozdział pracy jest rozłączny, jeśli tego nie sprawdziłeś** — deklaracja rozłączności bywa fikcją, a wykonawca zaufa jej i wejdzie w cudzy plik.
- Indeksy (`decyzje/README.md`, `kwestie-otwarte/README.md`) są **polem kolizji** — obie sesje muszą do nich dopisać. Zostaw je na sam koniec, w jednym przebiegu.
- Przy commicie pamiętaj, że drzewo robocze niesie **cudzą pracę w toku**. Commit „wszystkiego" utrwala cudzy stan pośredni; commit ścieżkowy i tak zabierze cudze zmiany w plikach współdzielonych.
- **`git add -A` w tym repo jest błędem, nie skrótem.** 2026-08-27 użyłem go dwa razy mimo tej notatki: za drugim razem wypchnąłem na origin cudzy katalog roboczy `.tmp-*` z 700 kB zrzutów oraz decyzję, która odwracała rozstrzygnięcie właściciela produktu. **Zawsze `git add <ścieżki>`**, a przed commitem przeczytaj `git status` i wypisz sobie, który plik jest czyj.
- Sprzeczne decyzje o tej samej sprawie potrafią powstać **tego samego dnia w dwóch sesjach**, obie ze statusem `zatwierdzona`. Przy dokumencie decyzyjnym sprawdź, czy nie istnieje bliźniak o przeciwnej treści — po `zakres:` w front matter, nie po nazwie pliku.

Powiązane: [[figma-rownolegli-wykonawcy-pokazuja-rozbebeszony-plik]], [[ado-mcp-niedostepny-w-claude-code]]

## Cudza sesja potrafi zostawić swoje pliki w INDEKSIE

Zaobserwowane 2026-08-28: równoległa sesja pracująca na `ZebraniFE` zsynchronizowała paczkę
`Zebrani.pl Design System/` w repozytorium `Dokumentacja` i **zostawiła osiem plików w indeksie**
(prawdopodobnie przez `git add -A`), razem z moimi. `git status` pokazał `M ` zamiast ` M`.

Zmiana nie była kosmetyczna — `--p-content-hover-background` przestawał być identyczny z tłem,
czyli naprawiał brak informacji zwrotnej przy najechaniu.

**Nie rób `git reset`, żeby to odczepić.** Cofnąłbyś cudzą pracę z indeksu bez pytania.

**Commituj po ścieżkach:** `git commit -m "..." -- <moje/ścieżki>`. Pathspec ogranicza commit
niezależnie od tego, co jeszcze leży w indeksie, i **nie rusza cudzych wpisów**.

**Pułapka pathspeca:** nie obejmuje plików **nieśledzonych**. Moje nowe pliki utworzone przed
cudzym `git add -A` weszły do commitu (bo już były w indeksie), a te utworzone po nim — nie.
Sprawdź `git status -s` po każdym commicie i domknij `git add` na tym, co zostało jako `??`.

## Cudza sesja rusza pliki W TRAKCIE audytu, nie tylko przed nim

Zaobserwowane 2026-09-08 w `ZebraniFE`. Zleciłem Sparkowi audyt duplikacji w 303 plikach `.ts`.
Przebieg trwał 11 minut (12:13–12:24 lokalnego). W tym oknie równoległa sesja zapisała
`login.spec.ts` (12:15:57) i uruchomiła `npm` (12:16:06 — przegenerowany
`primeui-license.generated.ts`). Pliki `public/auth/` miały mtime 12:12, tuż przed startem.

**Sprawdzenie `git status` PRZED briefem nie wystarcza.** Migawka ze startu sesji pokazywała
inny zestaw plików niż `git status` po powrocie workera — a worker raportował „`src/` nietknięte".
Obie rzeczy były prawdziwe naraz.

**Jak rozstrzygnąć, kto zapisał plik** (kolejność od najtańszego):
1. `ls --time-style=full-iso` na spornych plikach i porównanie mtime z oknem przebiegu.
   Okno licz z ID workera (**jest w UTC**) plus czas trwania z `worker-status`.
2. `grep` po logu workera za operacjami zapisu i za nazwą pliku. Zero trafień przy niezerowym
   mtime = to nie on.
3. Ślad pośredni bywa mocniejszy od bezpośredniego: `primeui-license.generated.ts` odświeża się
   tylko przy `npm`, którego worker miał zakazane i nie ma w logu.

**Skutek dla wyniku, nie tylko dla higieny.** Audyt czytał ruchomy cel: znaleziska z obszaru
przepisywanego równolegle mogą opisywać stan, który już nie istnieje — albo taki, który tamta
sesja właśnie naprawia (tu: `describe-login-failure.ts` powstał 12:12:11, dokładnie w rejonie
jednego ze znalezisk). **Znaleziska z gorącego obszaru weryfikuj u źródła przed każdym użyciem**,
a nie raz, przy odbiorze raportu. Cytowanie `plik:linia` starzeje się w minutach.

## Cudza sesja zagarnia MOJĄ pracę do swojego commita — i wypycha ją

Zaobserwowane 2026-09-08 w `ZebraniFE`, odwrotność przypadku z 2026-08-28. Zrobiłem trzy
zadania (wyniesienie `AccountLogout` do `layout/`, `preference-autosave.ts`,
`nav-match-options.ts`) i celowo **nie commitowałem**, bo drzewo niosło cudzą pracę w toku.
Równoległa sesja zrobiła wtedy `git add -A` i wszystko moje weszło do jej commita
`b042d42 feat(auth): implement progressive protection mechanism for login` — 61 plików —
**już wypchniętego na `origin/main`**, zanim zdążyłem cokolwiek przejrzeć.

**Powstrzymanie się od commita NIE chroni pracy — wystawia ją.** Niescommitowany plik jest
łupem dla cudzego `git add -A`. Plik już scommitowany przeze mnie jest bezpieczny.
To odwraca odruch „poczekam z commitem, aż drzewo się uspokoi”.

**Cena nie jest kosmetyczna.** Poprawka bezpieczeństwa (wylogowanie przestało udawać sukces,
wbrew `DEC-BLEDY-PREFERENCJI-I-WYLOGOWANIA`) siedzi teraz w historii pod komunikatem
o mechanizmie ochrony logowania i **bez numeru PBI**. Zmiana o skutku bezpieczeństwa stała
się niewyszukiwalna, a `git log --grep` jej nie znajdzie.

**Jak to wykryć** (samo `git status` tego nie pokaże — po cudzym commicie moje pliki po
prostu z niego znikają, co wygląda jak porządek):
1. `git log --oneline -3` na starcie zadania **i po każdym dłuższym przebiegu** — HEAD
   potrafi się przesunąć w środku pracy subagenta.
2. Plik, który był `??`, a nagle jest ` M`, został przez kogoś dodany do indeksu i scommitowany.
3. `git show --stat <ich commit>` i szukaj swoich ścieżek. `git branch -r --contains <sha>`
   mówi, czy jest już na zdalnym.

**Wniosek na przyszłość:** przy pracy równoległej commituj swoje ścieżki **od razu po
zamknięciu bramek**, pathspecem (`git commit -- <moje/ścieżki>`), nie czekając na ciszę
w repozytorium. Numer PBI ustal PRZED startem, żeby brak numeru nie był powodem zwłoki.

## Naprawa kontaminowanego commita bez ruszania cudzego drzewa

Przypadek z 2026-09-15 (Bug #2040, FE): `git add` na całym `app.routes.ts` wciągnął do commita cudzy hunk (provider importujący plik jeszcze `??` untracked) — commit sam nie zbudowałby się na `main`. Po raporcie wykonawcy porównaj `git diff main..branch --stat` z zakresem briefu; każdy hunk spoza zakresu to kontaminacja. Naprawa (drzewo robocze zostaje z cudzym hunkiem):

1. `git show main:<plik>`, nanieś tylko własną zmianę, `git hash-object -w`, `git update-index --cacheinfo 100644,<blob>,<plik>`, `git commit --amend --no-edit`.
2. Merge do `main`, gdy `checkout main` odrzuca lokalne zmiany: `git commit-tree <tree> -p main -p branch` + `git update-ref refs/heads/main` + `git checkout main` (drzewa identyczne, więc checkout przechodzi mimo modyfikacji).

## Cudza sesja przełącza GAŁĄŹ pod tobą — i lokalny `main` przestaje być mainem

Zaobserwowane 2026-09-10 w `ZebraniFE`. Sesja startowała na `main`. Gdy po kilkudziesięciu
minutach chciałem scommitować i zmergować swoją pracę, `git branch --show-current` pokazał
`feature/2003-wejscie-konfiguratora-w-headerze`, a **lokalny `main` stał o jeden commit przed
`origin/main`** — i był to commit cudzego PBI, niewypchnięty.

**`git checkout main && git merge && git push` wypchnąłby wtedy cudzą pracę w toku na `origin/main`.**
Zwykły odruch „wróć na maina i zmerguj" jest w tej sytuacji błędem, którego nie widać:
polecenia kończą się sukcesem, a na zdalnym ląduje kod, którego nikt nie odbierał.

**Rozwiązanie: nie przełączaj gałęzi we wspólnym drzewie — zrób sobie własne.**

```bash
git fetch origin
git worktree add -b feature/<PBI>-<slug> <ścieżka-w-scratchpadzie> origin/main
git diff -- <moje/ścieżki> > patch     # zabierz swoje zmiany ze wspólnego drzewa
git -C <worktree> apply patch && git -C <worktree> add -A && git -C <worktree> commit
git -C <worktree> push -u origin feature/<PBI>-<slug>
git -C <worktree> checkout -b tmp-merge origin/main   # NIE lokalny main
git -C <worktree> merge --no-ff feature/<PBI>-<slug> -m "merge:... (PBI #<n>)"
git -C <worktree> push origin tmp-merge:main
git worktree remove --force <worktree> && git branch -D tmp-merge
git checkout -- <moje/ścieżki>          # treść jest już w mainie
```

**Nośne szczegóły:**

- **Bazuj i mergeuj zawsze na `origin/main`, nigdy na lokalnym `main`.** Lokalny bywa cudzy.
- `git merge -F -` **nie czyta stdin** (`error: could not read file '-'`). Wieloakapitowy
  komunikat merge'a podaj jako kilka `-m`. `git commit -F -` działa normalnie.
- **Sprawdź nakładanie plików przed startem:** `git diff --name-only origin/main..HEAD`
  i porównaj ze swoimi ścieżkami. Zero wspólnych = patch nałoży się czysto.
- Na koniec **przywróć swoje pliki we wspólnym drzewie** (`git checkout -- …`). Zostawione
  jako zmodyfikowane wejdą w cudzy commit — dokładnie mechanizm z sekcji wyżej.
- Po tym zabiegu cudzy lokalny `main` rozjeżdża się z `origin/main`. To ich do pogodzenia,
  ale **powiedz o tym wprost** w raporcie, bo inaczej wyjdzie im dopiero przy pushu.

Ta sama sesja zabrała mi też profil przeglądarki Playwrighta („Browser is already in use") —
lock jest na katalogu profilu, więc jednocześnie korzysta z niego tylko jedna sesja.
Nie da się go obejść z drugiej strony; poproś o zwolnienie albo poczekaj.

## 2026-09-14: gałąź przełączona MIĘDZY utworzeniem a commitem — `--no-ff` staje się no-opem

Utworzyłem `fix/2027-…` z lokalnego `main` (18:58), zleciłem naprawę subagentowi (20 min).
W tym oknie równoległa sesja przełączyła wspólne drzewo na `main`, scommitowała i zmergowała
PBI #2030 (19:02). Mój `git commit` (19:27) poszedł więc **na `main`**, a nie na `fix/…`.
Skutek trudny do zauważenia: `git merge --no-ff fix/…` odpowiedziało „Already up to date"
(gałąź wskazywała stary tip, już przodek `main`), push wysłał fix **bez commita scalającego**,
a pushnięta gałąź `fix/…` była pusta i myląca.

**Objaw poboczny tej samej sytuacji:** Playwright zgłosił `beforeunload` w środku scenariusza
— to przeładowanie HMR po cudzej edycji `app.routes.ts`, nie mój kod.

**How to apply:** `git branch --show-current` **bezpośrednio przed każdym `git commit`** (nie
tylko przy tworzeniu gałęzi) i przed `merge`; po merge sprawdź `git log --graph -3`, że commit
scalający istnieje. Gdy commit poszedł prosto na `main` z numerem work itema w treści — to
akceptowalne (reguła Git Workflow spełniona), ale usuń pustą gałąź `fix/…` z origin.

**Uzupełnienie 2026-09-15:** stan WIP z początku sesji **nie nadaje się jako przesłanka
briefu**. Wpisałem do briefu dla Sparka listę niezacommitowanych plików ZebraniBE z
`gitStatus` startowego — w czasie pisania briefu inna sesja je zacommitowała (`223d830`), a
worker zgłosił „fałszywą przesłankę" w sekcji E. Brief ma kazać workerowi **samemu** odczytać
`git status` i oznaczać WIP według tego, co widzi, a nie według listy ode mnie.

**2026-11-04 — commit synchronizacji na cudzej gałęzi.** Pętla commitu `sync-routing` zrobiła `git commit` na bieżącej gałęzi i `git push origin main`. W DTCodeBE/DTCodeFE inna sesja miała checkout `feature/2863-*`, więc commit trafił na jej gałąź, a push `main` był odrzucany. Do tego `reset --hard origin/main` przestawił jej gałąź. Odtworzone z refloga przez `reset --keep <końcówka>`; zmiana poszła przez tymczasowy `git worktree add <scratchpad> main`.
**How to apply:** przed commitem w repo, którego nie prowadzisz, sprawdź `git branch --show-current`. Na innej gałęzi niż `main` commituj przez worktree `main` (moduł `sync-routing.py` z podmienionym `ROOT`/`TARGETS`). Nigdy `reset --hard` bez sprawdzenia gałęzi. Push odrzucony mimo `HEAD..origin/main = 0` oznacza, że stoisz na innej gałęzi.
