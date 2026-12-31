---
name: proby-modeli-na-prawdziwej-historii
description: Próby porównujące modele robić na prawdziwych briefach z historii, nie na wymyślonych zadaniach ani czekając na nowe
metadata:
  type: feedback
---

Gdy właściciel chce porównać modele, odtwarzaj prawdziwe briefy z historii przebiegów (setki w `~/.claude/worker-status/logs`) na kopii repozytorium sprzed zmiany, a wyrocznią są testy, które wtedy weszły.

**Why:** 2026-12-24, próba EM: właściciel nie chciał czekać na nowe zadania, a wymyślane od zera poprawił słowami „masz przecież pełną historię naszego wykorzystywania, na setkach zadań”.

**How to apply:** gotowe skrypty, paczka ślepej oceny i ukryte testy leżą w `D:\projects\DTCode\_robocze\EM-ocena\`. Przy FE dodaj od razu `npx --no-install ngc -p tsconfig.app.json --noEmit` (`tsc` pomija szablony), bo testy z `--include` nie wykryły niedziałającego buildu. Ocenę robi Opus `xhigh` na ślepo (decyzja właściciela).
