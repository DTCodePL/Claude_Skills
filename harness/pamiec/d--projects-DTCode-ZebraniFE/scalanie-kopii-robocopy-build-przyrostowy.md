---
name: scalanie-kopii-robocopy-build-przyrostowy
description: Po scaleniu plików z izolowanej kopii robocopy build przyrostowy .NET może pominąć zmienione pliki — zawsze --no-incremental
metadata:
  node_type: memory
  type: feedback
  originSessionId: 49f8edde-b328-49e5-8a4c-3d97073f5dd1
  modified: 2026-11-10T20:45:43.070Z
---

Po skopiowaniu (robocopy) ZMIENIONYCH plików z izolowanej kopii `_robocze\<nr>-<brief>\ZebraniBE` do głównego drzewa
`dotnet build` bywa przyrostowo „zielony” w 3 s, choć nic nie skompilował: robocopy zachowuje znacznik czasu źródła,
starszy niż wyjścia ostatniego buildu, więc CoreCompile uznaje wejścia za aktualne. Wykryte 2026-11-10 (PBI #1548,
B7-K): liczba testów nie urosła o nowe testy. Same NOWE pliki wymuszają kompilację (zmienia się lista wejść), zmiany
istniejących — nie.

Ta sama pułapka przy mutacjach: plik przywrócony `Copy-Item` z kopii zapasowej ma starą datę, więc przyrostowy build
zostawia ZMUTOWANY DLL (B3-K2, 2026-11-10: fałszywe „15/15 czerwonych” z poprawką). Brief z mutacjami każe dotknąć
przywrócony plik albo budować `--no-incremental`, a mutacje wprowadzać narzędziem Edit, nie `sed` (Git Bash zamienia
CRLF na LF). Nowe pliki od workerów sprawdzaj też na CRLF — B3-K2 zgłosił CRLF, a plik miał same LF.

**Why:** walidacja po scaleniu mogła zatwierdzić stary kod; raport workera nie jest dowodem.

**How to apply:** po każdym scaleniu z kopii — `dotnet build … --no-incremental` (albo dotknięcie plików), potem testy;
porównaj liczbę testów z raportem workera. Scalanie: `robocopy /L /XO` pokazuje tylko pliki workera (Older = cudze
poprawki w drzewie), diff do ponownej recenzji zapisz `git diff --no-index` PRZED kopiowaniem. Zob. [[workerzy-indeks]].
