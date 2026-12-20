---
name: zebrani-audyt-dokumentacji-falszywe-alarmy
description: "Skrypt sprawdzający linki w Dokumentacja/Zebrani daje ~20 fałszywych alarmów, jeśli nie odkoduje %20 i nie wyłączy katalogów nienormatywnych"
metadata: 
  node_type: memory
  type: project
  originSessionId: 63d96296-022f-4684-ad2d-605b2136a17c
  modified: 2026-08-17T11:19:04.319Z
---

Kontrola linków i metadanych w `d:\projects\DTCode\Dokumentacja\Zebrani` (wymagana przez `AGENTS.md` tego repozytorium przed zakończeniem każdej zmiany) zgłasza trzy rodzaje fałszywych alarmów, dopóki nie uwzględnisz:

1. **`decodeURIComponent` na celu linku.** Katalog `Zebrani.pl Design System` ma spacje w nazwie, więc poprawne linki zapisane są jako `../Zebrani.pl%20Design%20System/...`. Bez odkodowania wychodzi kilkanaście „martwych linków", które są poprawne.
2. **Blok YAML obowiązuje tylko w katalogach normatywnych** — `produkt`, `reguly-biznesowe`, `procesy-biznesowe`, `interfejsy`, `wymagania-przekrojowe`, `architektura-techniczna`, `integracje`, `decyzje`, `kwestie-otwarte`. Katalogi `plany/`, `zasoby/`, `szablony/` i paczka design systemu bloku nie mają **i mieć nie muszą**. Indeksy `README.md` w katalogach normatywnych również go nie mają — to indeksy, nie dokumenty merytoryczne.
3. **Wyrażenie na `id:` musi brzmieć `^id:[ \t]*([^\r\n]+)$`.** Ze `\s*` regex przeskakuje nową linię i w szablonach z pustym `id:` wciąga wartość następnego pola, produkując zmyślony „zduplikowany identyfikator `status:`" w ośmiu plikach naraz.

Stan odniesienia po sprzątaniu z 2026-08-17: **0 martwych linków i 0 zduplikowanych ID w 313 plikach.** Każdy wynik inny niż zero jest długiem wprowadzonym przez bieżącą zmianę, nie zastanym — to czyni z tej kontroli użyteczną bramkę.

Ta sama pułapka co [[figma-green-audit-false-positives]] i [[figma-odcisk-musi-czytac-wagi-obrysu]]: audyt sprawdza tylko to, co potrafi poprawnie odczytać, a hałas fałszywych alarmów uczy ignorowania prawdziwych. Powiązane: [[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]].
