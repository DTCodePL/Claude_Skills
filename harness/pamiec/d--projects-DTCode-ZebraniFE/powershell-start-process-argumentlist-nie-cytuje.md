---
name: powershell-start-process-argumentlist-nie-cytuje
description: "Start-Process -ArgumentList z tablicą skleja argumenty spacjami bez cytowania, więc polecenie ze spacją cicho się rozpada i test daje fałszywy wynik"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2fb2ff73-bf25-498a-a5bc-545833343464
  modified: 2026-09-06T12:06:55.816Z
---

`Start-Process -FilePath X -ArgumentList @('a','b','polecenie ze spacja')`
**skleja tablicę spacjami i niczego nie cytuje**. Element zawierający spacje
rozpada się na osobne argumenty.

**Why:** dwa razy pod rząd dało mi to fałszywy wynik pomiaru. Testowałem, czy
`wsl.exe` żyje tak długo jak polecenie w środku:
`@('-d','Ubuntu','--','bash','-lc','sleep 20; echo KONIEC')` — `bash` dostał
`-c sleep`, a `20;` i resztę jako argumenty pozycyjne. Polecenie kończyło się
natychmiast, więc `wsl.exe` znikał po 1 s i wyglądało to na potwierdzenie
hipotezy „PID nie nadaje się na wskaźnik życia". Po poprawnym cytowaniu wyszło
odwrotnie: `wsl.exe` **żyje pełne 20 s**, dokładnie tyle co polecenie w WSL —
czyli jego PID jest prawidłowym wskaźnikiem życia procesu Sparka.

**How to apply:** przekazuj `-ArgumentList` jako **jeden string** z jawnie
wpisanymi cudzysłowami, albo użyj `ProcessStartInfo.ArgumentList` (kolekcja
`Add()`), która cytuje każdy element poprawnie. Gdy test potwierdza hipotezę
„coś kończy się szybciej, niż powinno", **najpierw sprawdź, czy polecenie w
ogóle wykonało się w całości** — znacznik czasu z obu stron, nie samo wyjście.

Pokrewne: [[bash-heredoc-zjada-odwrotne-ukosniki]] — ta sama rodzina pułapek
cytowania między powłokami.
