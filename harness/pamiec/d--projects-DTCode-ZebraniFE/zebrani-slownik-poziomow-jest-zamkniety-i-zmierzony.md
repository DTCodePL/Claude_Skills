---
name: zebrani-slownik-poziomow-jest-zamkniety-i-zmierzony
description: Slownik poziomow karty ma 35 zatwierdzonych pozycji z juz zmierzonym kontrastem — nie wymyslaj kategorii ani kolorow i nie poprawiaj kontrastu wlasnym doborem barwy
metadata: 
  node_type: memory
  type: project
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-11T17:57:43.241Z
---

`AT-SLOWNIK-POZIOMOW-KARTY` (status `zatwierdzony`) zamyka temat kolorów poziomów karty. Sześć kategorii — `METALS`, `GEMS`, `CLUB`, `FLOWERS`, `FABRICS`, `FLAVOURS` — i **35 pozycji**, każda z `BackgroundColor`, trzema odmianami toru i `ForegroundColor`. Kolor tekstu może być wyłącznie **Ink 950** albo **Cream 50** i jest przypisany do pozycji, nie do motywu.

**Kontrast jest już zmierzony i spełniony.** Każda para tło–tekst osiąga ≥ 4,5:1; najniższa w słowniku to 4,72. Obowiązują też progi ΔE między pozycjami w kategorii i trzy twarde warunki na kolorach toru.

**Why:** Przy budowie makiet Owner Onboarding v2 (2026-08-11) właściciel narysował w mockupie kategorię „Natury" z pozycjami Nasionko–Puszcza, której w słowniku nie ma. Przeniosłem ją bezrefleksyjnie, potem zmierzyłem kontrast, uznałem że pięć barw nie przechodzi, i **wymyśliłem pięć nowych kolorów** — rozwiązując problem, który nie istniał, i tworząc drugi, równoległy słownik. Poprawne działanie to podmiana na istniejącą kategorię.

Dodatkowa pułapka z tej samej naprawy: podmieniając kolor tekstu na paśmie poziomu łatwo trafić też w teksty leżące na **własnym** tle w środku pasma (litera awatara na jasnym kółku). Jeśli taki tekst jest związany ze zmienną, nadpisanie koloru zmienia tylko zasiew — render zostaje poprawny, więc błąd jest niewidoczny do czasu, aż ktoś odczyta literał. Rozdzielaj: związane reseeduj wartością rozwiązaną, literalne ustawiaj wprost.

**How to apply:** Zanim narysujesz cokolwiek z poziomami, otwórz `Dokumentacja/Zebrani/architektura-techniczna/slownik-poziomow-karty.md` i weź kod pozycji, tło i `ForegroundColor` dosłownie. Jeden program to jedna kategoria, od 2 do 5 pozycji. Powiązane: [[zebrani-danger-text-nie-dziala-na-messages-error]], [[figma-zamrozony-czarny-fallback]].
