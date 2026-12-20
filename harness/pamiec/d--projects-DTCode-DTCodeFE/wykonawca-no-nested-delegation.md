---
name: wykonawca-no-nested-delegation
description: "Brief dla agenta `wykonawca` musi wprost zakazać narzędzia Agent — inaczej potrafi przekazać zadanie dalej i rozdwoić pracę"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 309475fe-5524-49bf-be74-d0f08a23cf3a
  modified: 2026-09-24T09:34:28.858Z
---

Agent `wykonawca` wywołany z briefem, w którym stało „Silnik: `wykonawca`”, sam uruchomił drugiego `wykonawcę` w tle i zwrócił tylko „zleciłem” (Dom Sztuki, Zad. 15, 2026-09-24). Po wznowieniu z poleceniem „zrób sam” oba przebiegi pisały równolegle do tych samych plików (nadpisywane `.webm`, `cinematic-assets.ts`); drugi agent nie dał się zatrzymać `TaskStop` („owned by inny agent”).

**Why:** brief zawierał tabelę routingu / linię „Silnik”, którą wykonawca odczytał jako polecenie dla siebie; zagnieżdżony agent żyje poza kontrolą architekta.

**How to apply:** w każdym prompcie dla `wykonawca`/`tester`/`mechanik` pisz wprost „Pracujesz sam — nie używaj narzędzia Agent ani żadnej formy delegowania”. Gdy agent zwróci „zleciłem/uruchomiłem agenta”, nie wznawiaj go od razu — najpierw sprawdź, czy dziecko nie pracuje (zmiany w drzewie narastają?), bo powiadomienie o zakończeniu nie gwarantuje, że potomek stoi. Powiązane: [[domsztuki-project]].
