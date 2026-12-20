---
name: qas-brief-requirements-zawsze-z-work-itemem
description: "Brief QA Sphere — `requirements` z numerem work itemu we wszystkich przypadkach zestawu (także update), nie „jak w folderze”; hasło konta w warunku wstępnym"
metadata:
  node_type: memory
  type: feedback
  originSessionId: ec6d0433-4dc6-4af9-a4be-ace849e04aa8
  modified: 2026-11-16T07:58:48.647Z
---

Bug #2940 (2026-11-10): mój brief Q1 kazał brać `requirements` „jak w istniejących przypadkach folderu” (folder 52 nie miał żadnych), więc Spark je pominął. Recenzja Gemini B zgłosiła to jako P3 — skill QA Sphere Krok 4c wymaga wpisu `Bug/PBI #<nr> — <tytuł>` z linkiem ADO **we wszystkich przypadkach zestawu**, także w `updates[]`. Ta sama recenzja wykazała brak hasła i adresu logowania w nowych przypadkach (seq 296 w tym folderze je miał) — przypadek musi być samowystarczalny.

**Why:** jedna zbędna runda korekty (Q1-K) wynikła z błędu briefu, nie autora.

**How to apply:** w sekcji „Decyzje” briefu generatora wpisuj dosłowny wpis `requirements` z tytułem z ADO i linkiem oraz polecenie, skąd wziąć hasło (wskazany seq w `existing[]`, bez hasła w briefie). Powiązane: [[qasphere-indeks]].

**Zestaw dla kilku PBI naraz (PBI #2913 + #2914, 2026-11-16):** nie każ wpisywać wszystkich PBI w każdym przypadku. Mój brief tak zrobił. Gemini B zgłosił to jako pozorne pokrycie #2914, bo żaden nowy przypadek nie przechodził przez dostawcę tożsamości. Kosztowało to jedną rundę korekty.
- Wpis PBI dajesz tylko przypadkom, które faktycznie przechodzą przez ścieżkę danego PBI.
- Regresję podpinasz przez `update` samych `requirements` w istniejących przypadkach tej ścieżki.
- Brak przypadku manualnego dla PBI zapisujesz jawnie w `coverage.skipped` i w komentarzu ADO.

**Hasła kont demo nie leżą w seedach (#1662 Q1, 2026-11-16).** Brief kazał wziąć hasła `wlasciciel.demo` i `klient.demo` „z plików seed”. `Script950000` mówi wprost, że plaintextu tam nie ma. Spark obszedł to fixturami SQL z hashem administratora, co dało 19 bloków SQL w zestawie.
- W briefie wskazuj seq istniejącego przypadku z hasłem danego konta (dla `administrator.demo` np. 2278).
- Albo podaj, że hasło jest w [[qasphere-testy-zebrani]], bez wpisywania go do briefu.
