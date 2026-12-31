---
name: dotnet-przywrocenie-copy-item-zachowuje-mtime
description: Mutacja/dowód czerwieni przywrócone Copy-Item albo `cp -p` mają stary mtime — build przyrostowy .NET zostawia mutanta w DLL i pełny test biegnie na nim; przywracaj zapisem treści albo dotknij datę w TYM SAMYM poleceniu
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-11-16T15:29:47.995Z
---

Dowód czerwieni albo mutacja kontrolna przebiega tak:
1. kopia pliku;
2. chwilowe zepsucie;
3. test;
4. przywrócenie przez `Copy-Item` albo `cp -p`.

W kroku 4 plik wraca bajt w bajt, ale ze **starym czasem modyfikacji**, starszym niż wyjście `obj/` zbudowane z mutantem. Kolejny `dotnet build` przyrostowy uznaje wynik za aktualny, więc w DLL zostaje mutant (kod albo osadzony zasób `.sql`). Pełny `dotnet test` daje wtedy fałszywe czerwone, a SHA-256 pliku jest poprawny.

Sam dowód buduje się dobrze, bo zepsuty plik jest nowszy od wyniku kompilacji.

**Zmierzone 5 razy:**
- 2026-09-28, PBI #1762: 2 fałszywe czerwone;
- 2026-10-14, PBI #2694;
- 2026-10-20, PBI #2723, `cp -p`: 4 fałszywe;
- 2026-11-16, PBI #2912: 20 fałszywych, dokładnie zbiór mutacji. Pełny zestaw (13 min) do powtórki.
- 2026-12-21, PBI #3623, O5: brief z mutacją SQL nie miał wzorca; wykonawca sam zauważył build 2 s i 3 fałszywe czerwone, dotknął daty. Architekt i tak przebudował z `--no-incremental` przed pełnym zestawem.

Za czwartym i piątym razem wpis istniał, ale nie trafił do briefu (piąty: brief O5 mówił tylko „kopia + hash”). Pomaga tylko wzorzec w samym poleceniu, nie pamiętanie o kroku „potem”.

**Why:** build przyrostowy porównuje czasy plików, nie treść. Skrót SHA-256 dowodzi przywrócenia pliku, nie przebudowy.

**How to apply:**
- Przywracaj w **tym samym poleceniu** co mutacja, tak żeby plik dostał nową datę:
  - `Copy-Item $bak $f -Force; (Get-Item $f).LastWriteTime = Get-Date`
  - albo `[IO.File]::WriteAllBytes($f, $oryginalneBajty)`, czyli zapis treści zamiast kopii.
- Sygnałem ostrzegawczym jest podejrzanie krótki build po mutacjach (~2 s zamiast ~11 s).
- W briefach BE z dowodami czerwieni wpisuj ten wzorzec dosłownie. Alternatywa: walidacyjny `dotnet build --no-incremental` przed pełnym testem.

**Ten sam mechanizm przy scalaniu z izolowanej kopii** (`_robocze\<nr>-<brief>\ZebraniBE`, PBI #1548, B7-K, 2026-11-10): `robocopy` zachowuje znacznik czasu źródła, starszy niż wyjścia ostatniego buildu, więc `dotnet build` bywa „zielony” w 3 s bez kompilacji, a liczba testów nie rośnie o nowe. Same NOWE pliki wymuszają kompilację (zmienia się lista wejść), zmiany istniejących nie. W B3-K2 (2026-11-10) ta sama pułapka dała fałszywe „15/15 czerwonych” z poprawką. Raport workera nie jest dowodem.

- Po każdym scaleniu z kopii: `dotnet build … --no-incremental` (albo dotknięcie plików), potem testy; porównaj liczbę testów z raportem workera.
- `robocopy /L /XO` pokazuje tylko pliki workera (Older = cudze poprawki w drzewie). Diff do ponownej recenzji zapisz `git diff --no-index` PRZED kopiowaniem.
- Mutacje wprowadzaj narzędziem Edit, nie `sed` (Git Bash zamienia CRLF na LF). Nowe pliki od workerów sprawdzaj też na CRLF — B3-K2 zgłosił CRLF, a plik miał same LF.

Powiązane: [[workerzy-indeks]], [[dotnet-zablokowany-debug-buduj-release]], [[be-testy-integracyjne-lokalny-sqlexpress]], [[narzedzia-powloka-be-indeks]].
