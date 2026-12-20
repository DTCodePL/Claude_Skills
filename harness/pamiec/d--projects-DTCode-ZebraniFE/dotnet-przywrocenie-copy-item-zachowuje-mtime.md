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

**Zmierzone 4 razy:**
- 2026-09-28, PBI #1762: 2 fałszywe czerwone;
- 2026-10-14, PBI #2694;
- 2026-10-20, PBI #2723, `cp -p`: 4 fałszywe;
- 2026-11-16, PBI #2912: 20 fałszywych, dokładnie zbiór mutacji. Pełny zestaw (13 min) do powtórki.

Za czwartym razem wpis istniał, ale nie został przeczytany przed mutacją. Pomaga tylko wzorzec w samym poleceniu, nie pamiętanie o kroku „potem”.

**Why:** build przyrostowy porównuje czasy plików, nie treść. Skrót SHA-256 dowodzi przywrócenia pliku, nie przebudowy.

**How to apply:**
- Przywracaj w **tym samym poleceniu** co mutacja, tak żeby plik dostał nową datę:
  - `Copy-Item $bak $f -Force; (Get-Item $f).LastWriteTime = Get-Date`
  - albo `[IO.File]::WriteAllBytes($f, $oryginalneBajty)`, czyli zapis treści zamiast kopii.
- Sygnałem ostrzegawczym jest podejrzanie krótki build po mutacjach (~2 s zamiast ~11 s).
- W briefach BE z dowodami czerwieni wpisuj ten wzorzec dosłownie. Alternatywa: walidacyjny `dotnet build --no-incremental` przed pełnym testem.

Powiązane: [[dotnet-zablokowany-debug-buduj-release]], [[zebrani-be-testy-sql-pomijane-bez-zmiennej]], [[narzedzia-powloka-be-indeks]].
