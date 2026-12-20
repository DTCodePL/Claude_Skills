---
name: ng-serve-po-taskstop-trzyma-port-4200
description: "TaskStop na tle `npm start` nie zabija procesu `ng serve` — port 4200 serwuje stary kod; zabij PID z portu. Nie uruchamiaj `npm test` równolegle ze startem serwera"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 1982acfc-7db0-4e45-8760-2fe253f84806
  modified: 2026-10-28T12:47:29.801Z
---

`TaskStop` na zadaniu tła `npm start` zatrzymuje tylko opakowanie npm; potomny `node ...@angular\cli\bin\ng.js serve` zostaje i dalej trzyma port 4200 oraz **serwuje nieaktualny build** (nie widzi nowych zmian plików po części edycji wykonawcy). Objaw 2026-10-28 (PBI #2800): kontrola w przeglądarce pokazała kod sprzed poprawki (`tabindex` na nagłówku = null), choć testy jednostkowe były zielone — dopiero restart naprawił; drugi `npm start` kończył się „Port 4200 is already in use”.

**Why:** zielone testy jsdom i czerwona przeglądarka rozjechały się tylko przez stary serwer — gdybym uwierzył przeglądarce, odrzuciłbym dobrą poprawkę; gdyby było odwrotnie, zaakceptowałbym niezweryfikowaną.
**How to apply:** przed kontrolą w przeglądarce po edycji wykonawcy sprawdź, czy serwer widzi zmianę (np. atrybut dodany w `.html`); restart = `Get-NetTCPConnection -LocalPort 4200 -State Listen` → `Stop-Process -Id <PID> -Force`, potem `nohup npm start > log 2>&1 &` w Git Bash i pętla `curl` do HTTP 200 (~40 s). Drugi, niepotwierdzony objaw: pełny `npm test` uruchomiony w trakcie restartu serwera dał „535 failed / no tests” (oba procesy odpalają skrypty `pre*` generujące pliki środowiskowe); powtórka bez równoległych procesów przeszła — nie startuj `npm test` razem z `npm start`. Powiązane: [[workerzy-indeks]].
