---
name: qas-backtick-w-kodzie-wierszowym
description: "QA Sphere: backtick wewnątrz kodu wierszowego (PowerShell `n) rozbija Markdown — prawdziwy defekt treści, lint go nie łapie, wychodzi w verify"
metadata:
  type: feedback
---

Bug #2951 (2026-11-12, ZEB/2480): krok z wariantem PowerShell w kodzie wierszowym `` `curl.exe -s -o NUL -w "%{http_code}`n" …` `` — znak `` ` `` z `` `n `` zamyka kod wierszowy, więc serwer zapisał krok inaczej niż plik (URL autolinkowany, reszta poza kodem). `qas.py lint` i recenzja Gemini tego nie wykryły; wyszło w `verify --only` po `push --limit 1`. W blokach ``` problem nie występuje.

**Why:** to defekt treści widoczny dla testera (nie fałszywa różnica jak w [[qas-verify-falszywe-roznice-po-bloku-kodu]]), a jego poprawka po wysyłce kosztuje rundę korekty i `update`.

**How to apply:** w briefie generatora: polecenia PowerShell z backtickiem tylko w blokach ```; w kodzie wierszowym pojedyncze żądanie bez `` `n ``. Zawsze `push --limit 1` → `verify --only` przed resztą — tu zatrzymało to defekt na jednym przypadku. Testy limitów na okno minutowe (np. 600/min) wymagają wysyłki równoległej (`xargs -P 20`, PowerShell 7 `ForEach-Object -Parallel`): kolejne curl na PRE to ~166 ms, 601 żądań ≈ 100 s. Powiązane: [[qasphere-indeks]].
