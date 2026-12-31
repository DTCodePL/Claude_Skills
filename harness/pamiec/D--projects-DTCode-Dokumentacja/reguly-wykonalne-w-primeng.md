---
name: reguly-wykonalne-w-primeng
description: Każda reguła projektowania i makieta musi dać się zrobić w PrimeNG; sprawdzać w kodzie pakietu, nie z pamięci
metadata:
  type: feedback
---

Damian (27.12.2026): „Pamiętaj że te reguły trzeba ogrywać tak żeby dało się używać ich w prime ng”.

**Why:** aplikacje DTCode stoją na PrimeNG; makieta z układem, którego komponent nie umie, kończy się własnym kodem albo odstępstwem.

**How to apply:** przy każdej nowej regule i nowym elemencie makiety podaję, czym go zrobić (komponent i właściwość, token, `pt`, szablon), po sprawdzeniu w `node_modules/primeng/fesm2022`. Gdy komponent czegoś nie umie, zmieniam makietę albo mówię wprost, ile własnego kodu to wymaga. Przykład: `p-paginator` nie ma wielokropka, więc strony list pokazują pięć kolejnych numerów. Kod przykładów nie trafia do ogólnych standardów, zob. [[dokumentacja-reguly-nie-kod]].
