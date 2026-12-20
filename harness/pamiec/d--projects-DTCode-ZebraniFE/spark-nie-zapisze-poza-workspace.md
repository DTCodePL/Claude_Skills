---
name: spark-nie-zapisze-poza-workspace
description: "Spark na hoście WSL (-MuseHost wsl) i Codex (workspace-write) nie zapiszą pliku poza workspace - raport zleceniowy kieruj do katalogu repo, nie do scratchpada sesji"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-12-20T17:44:14.220Z
---

**Zakres: host WSL (`-MuseHost wsl`).** Na hoście `windows` (od 2026-11-01) tych ograniczeń Sparka nie ma — zapis na C: działa, `/tmp` nie znika (skill `external-workers`). Ograniczenia Codexa (piaskownica `workspace-write`: zapis tylko w repo) obowiązują bez zmian.

Na hoście WSL Spark (`muse`) nie zapisze pliku pod ścieżką na dysku C:. Dwie niezależne
blokady naraz: `/mnt/c` jest zamontowane jako `9p (ro)` na poziomie jądra WSL
(`touch` zwraca `Read-only file system`), a wbudowane `muse.write_file` odrzuca
każdą ścieżkę spoza workspace'u komunikatem `absolute path is outside the
workspace`. Eskalacja piaskownicy wymaga zgody człowieka, więc przy
`--approval-mode never` kończy się `tool denied`.

Skutek: brief żądający raportu w windowsowym scratchpadzie
(`C:\Users\...\Temp\claude\...`) jest niewykonalny. Spark zrobi robotę, zapisze
raport w `/tmp` i zgłosi problem w podsumowaniu — ale wynik trzeba odzyskać
ręcznie: `wsl.exe -d Ubuntu -- cat /tmp/plik.md | Out-File -Encoding utf8 <cel>`.

**Dlaczego:** to ograniczenie piaskownicy, nie błąd Sparka ani wrappera. Nie da
się go obejść z wnętrza przebiegu.

**Odczyt też bywa zawodny (2026-10-05):** recenzent `-Access read` (bez powłoki) raz odczytał
specyfikację wskazaną ścieżką `C:\Users\...\scratchpad\briefs\be2a.md`, a godzinę później nie znalazł
`be2b.md` w tym samym katalogu i recenzował bez niej. Fragmenty specyfikacji potrzebne do oceny wklejaj
do briefu recenzji, nie odsyłaj do scratchpada.

**Jak stosować:** w briefie żądaj raportu w `/tmp/<nazwa>.md` (gdy zadaniem jest
sam raport i repo ma zostać nietknięte) albo w katalogu wewnątrz workspace'u
(gdy i tak zmienia kod). Podaj też md5 do kontroli i odzyskaj plik z WSL po
zakończeniu. Powiązane: [[spark-w-wsl-psuje-windowsowe-drzewo]],
[[spark-nie-zbuduje-dotnet-w-wsl]] oraz skill `external-workers`.

**Uzupełnienie 2026-09-09: `/tmp` nie przeżywa restartu WSL.** Po dwóch
równoległych przebiegach oba raporty zniknęły z `/tmp`, zanim zdążyłem je
odzyskać — dystrybucja Ubuntu zdążyła się w międzyczasie wyłączyć i wstać
ponownie. `wsl -d Ubuntu -- cat /tmp/raport.md` zwracał wtedy
`No such file or directory`, mimo że chwilę wcześniej `ls -la` pokazywał plik.

Dlatego **żądaj w briefie, żeby worker wypisał raport także na stdout** jako
ostatnią rzecz przebiegu. Wrapper streamuje stdout do
`%USERPROFILE%\.claude\worker-status\logs\<id>.log`, a ten plik leży na dysku
Windows i nie znika. To jest właściwy kanał odbioru; `/tmp` traktuj jako kopię
zapasową, nie jako źródło.

Pułapka przy odzysku z logu: równoległe przebiegi mają sąsiednie identyfikatory
(`spark-20260909-210358` i `...-210400`), a znacznik w nazwie jest w **UTC**,
nie w czasie lokalnym. Który log to które repo, rozstrzyga treść
(`grep -c ZebraniBE <log>`), nie kolejność na liście.

**Uzupełnienie 2026-09-10: TO SAMO DOTYCZY CODEXA — wcześniejsze zdanie w tej
notatce było błędne.** Stało tu „dotyczy tylko Sparka, Codex chodzi natywnie na
Windows i zapisuje na C: normalnie". Nieprawda: wrapper uruchamia Codexa
z `-s workspace-write`, a ta piaskownica pozwala pisać **wyłącznie w katalogu
repozytorium**. Brief żądający raportu w scratchpadzie sesji
(`C:\\Users\\...\\Temp\\claude\\...`) kończy się `patch rejected: writing outside
of the project; rejected by user approval settings` — po pełnym, opłaconym
przebiegu. Zmierzone: research animacji, 348 s i 128 tys. tokenów wyrzucone,
bo raport nie miał gdzie wylądować.

Mylące jest to, że Codex **potrafi ODCZYTAĆ** tę ścieżkę — sam sprawdził
`Test-Path` i dostał `True`, więc katalog widzi. Blokada jest wyłącznie na
ZAPISIE i ujawnia się dopiero przy pierwszej próbie utworzenia pliku, czyli na
samym końcu pracy.

**Reguła dla obu silników:** raport zleceniowy żądaj w katalogu **repozytorium**
(np. `<repo>\\raport-<temat>.md`), z wyraźnym zakazem dotykania czegokolwiek
innego, i przenieś go stamtąd po odbiorze. Dodatkowo każ wypisać raport na
stdout — patrz uzupełnienie wyżej.

**Uzupełnienie 2026-09-15:** Spark potrafi **zignorować polecenie `cat` raportu na
stdout** — audyt architektury FE (13 min, `xhigh`) zostawił w logu wrappera 1152 B
(tylko `md5` i „Audyt zakończony"), a pełny raport 38 kB wylądował wyłącznie w
`docs/` wewnątrz repo. Kanał repo zadziałał bez zarzutu; stdout traktuj jako
kopię zapasową, nie odwrotnie. Cały audyt read-only całego `src/` (636 `.ts`)
zajął mu 13 min — to skala referencyjna dla podobnych zleceń.

**Uzupełnienie 2026-09-28: Spark nie przeczyta też pliku poza workspace'em.** Brief kontynuacji odsyłał do pierwotnego briefu w scratchpadzie (`/mnt/c/Users/Damian/AppData/Local/Temp/claude/.../briefs/…md`). Spark (`-Access write`) zgłosił ścieżkę jako pustą i pracował wyłącznie ze streszczenia architekta. Zwykłe `wsl.exe -d Ubuntu -- ls` ten katalog widzi, więc blokada siedzi w narzędziach muse, nie w montowaniu. Sam `--prompt-file` działa, bo wrapper podaje go wprost.

**Jak stosować:** brief kontynuacji dla Sparka **skleja treść pierwotnego briefu** (np. `cat stary.md >> nowy.md`) zamiast linkować ścieżkę. Pliki kontekstu spoza repo wklejaj; ścieżki podawaj tylko wewnątrz workspace'u.

**Potwierdzone 2026-10-05 przy recenzjach (`-Access read`, 2×: FE piny i BE-4a PBI #1603):** odsyłacz do briefu wykonawcy w scratchpadzie = „plik nie istnieje”. Brief recenzji wkleja istotę specyfikacji i diff plików śledzonych; pliki nowe w repo Spark czyta sam.
