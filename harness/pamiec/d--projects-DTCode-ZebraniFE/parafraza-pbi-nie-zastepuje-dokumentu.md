---
name: parafraza-pbi-nie-zastepuje-dokumentu
description: "Opis PBI parafrazuje dokument i potrafi odwrócić jego sens — decyzję o brzmieniu/regule podejmuj z cytatu dokumentu (status zatwierdzony), nie z PBI; recenzja Opus wyłapała odwrócone „ta sama para tekstów\""
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 29bc905e-f8f9-405c-9e9c-927f14daf090
  modified: 2026-09-18T22:51:28.349Z
---

PBI #1545 mówiło: „Program zakończony nie podaje, ile brakuje — podaje, ile zebrano; **ta sama
para tekstów pozostaje poprawna na karcie wstrzymanej**, bo zawieszenie jest chwilowe". Odczytałem
„ta sama para" jako parę karty zakończonej i kazałem pokazywać „Zebrano X z Y" także na karcie
wstrzymanej. Dokument `UI-KLIENT-PROGRAMY-BENEFITOWE` (zatwierdzony) mówi odwrotnie: „na karcie
wstrzymanej ta sama para jest poprawna: … «ile brakuje» nadal ma sens i zostaje bez zmian" —
czyli para NORMALNA. Błąd przeszedł przez brief, wykonawcę, testera (test utrwalił złe brzmienie)
i wyszedł dopiero w recenzji Opus `max` z cytatem dokumentu.

**Why:** PBI to streszczenie pisane przez kogoś, kto dokument znał — zaimek „ta sama" traci
odniesienie po skróceniu. Zwiadowca dokumentacji cytował ten wers, ale w planie oparłem D3
na PBI, bo było pod ręką.

**How to apply:** każda decyzja o tekście/regule w planie ma obok cytat z dokumentu z
`path:line` (zwiadowca już je dostarcza — używaj ich, nie PBI). Gdy PBI i dokument brzmią
różnie, wygrywa dokument o statusie `zatwierdzony`; rozbieżność zgłaszam jako defekt PBI.
Pokrewne: [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]],
[[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]]
