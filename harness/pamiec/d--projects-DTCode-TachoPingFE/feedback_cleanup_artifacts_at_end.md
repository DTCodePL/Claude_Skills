---
name: feedback_cleanup_artifacts_at_end
description: "Na koniec KAŻDEGO zadania posprzątać własne artefakty (logi, screenshoty, temp SQL/repro) i zatrzymać scaffolding (serwery dev podniesione na potrzeby zadania)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7ac9b1e4-f877-4a43-b320-deefee7c3510
---

Na zakończenie każdego zadania ZAWSZE posprzątaj artefakty, które sam wytworzyłeś w
trakcie pracy: pliki logów (`be_run*.log`, `fe_run*.log`), screenshoty (Playwright
`repro*/fix*…png`, pobrane z Figmy `figma-*.png`), tymczasowe skrypty/repro SQL
(`repro_*.sql`) oraz inne pliki pomocnicze. Zatrzymaj też serwery dev/scaffolding, które
sam podniosłeś na potrzeby zadania (np. `npm start`/`dotnet run` w tle) — stop procesów
odblokowuje też pliki logów do usunięcia.

**Why:** artefakty zaśmiecają repo i `git status`, mylą przy kolejnych zadaniach, grożą
przypadkowym zacommitowaniem; wiszące serwery trzymają porty i uchwyty plików. Czyste
zakończenie = drzewo zostaje w takim stanie, w jakim było przed zadaniem (plus właściwa zmiana).

**How to apply:** Usuwaj WYŁĄCZNIE własne pliki (po nazwach z tej sesji) — NIE ruszaj
artefaktów/procesów innych zadań (np. cudze `bug<nr>-*.png`, równoległe `src/.../seo/`).
Nigdy nie commituj artefaktów (patrz [[feedback_partial_commit_pathspec]]). Na Windowsie
`taskkill /PID` bywa blokowany przez sandbox — używaj `Stop-Process -Id`. Jeśli usuwasz
logi trzymane przez działający serwer, najpierw zatrzymaj proces (port → `Get-NetTCPConnection`
→ `Stop-Process`). Traktuj sprzątanie jako część definicji ukończenia, nie opcję.
