---
name: dotnet-format-include-sciezka-bezwzgledna
description: dotnet format --include z BEZWZGLĘDNĄ ścieżką po cichu nie dopasowuje żadnego pliku — exit 0 i pusty wynik nawet przy złamanym formatowaniu
metadata:
  node_type: memory
  type: feedback
  originSessionId: 3534532d-1ef1-4a0d-9cd0-bb80af2a7051
  modified: 2026-10-13T00:20:50.100Z
---

`dotnet format <sln> --verify-no-changes --include <ścieżka>`: ze ścieżką
**względną** wobec katalogu rozwiązania (`ZebraniBE.Tests\Features\...\X.cs`)
złamane wcięcie daje `error WHITESPACE` i kod wyjścia 2. Ta sama ścieżka
**bezwzględna** (`D:\projects\...\X.cs`) nie dopasowuje niczego: pusty wynik
i kod 0. Zmierzone 2026-10-13 (ZebraniBE, PBI #2715) na celowo zepsutym pliku,
zarówno w `dotnet format`, jak i `dotnet format whitespace`.

**Why:** walidacja formatu przez wykonawcę i przez architekta po poprawce
B3 używała `Join-Path`/ścieżek bezwzględnych i „przeszła”, niczego nie
sprawdzając. Workerzy dodatkowo wyciągali z tego fałszywy wniosek, że
`--verify-no-changes` zawsze zwraca 0.

**How to apply:** w walidacji i w każdym briefie BE podawaj `--include`
ścieżkami względnymi od katalogu z `.slnx` (np. z `git diff --name-only` /
`git ls-files --others --exclude-standard`). Zielony format bez żadnego
dopasowanego pliku nie jest dowodem — przy wątpliwości zepsuj jeden plik
w kopii roboczej i sprawdź, że wynik zmienia się na 2. Powiązane:
[[zebrani-be-testy-sql-pomijane-bez-zmiennej]].
