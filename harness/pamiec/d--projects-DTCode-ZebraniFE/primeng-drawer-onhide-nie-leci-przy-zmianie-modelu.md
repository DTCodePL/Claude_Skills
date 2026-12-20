---
name: primeng-drawer-onhide-nie-leci-przy-zmianie-modelu
description: PrimeNG Drawer emituje (onHide) tylko gdy sam się zamyka — zgaszenie widoczności przez model chowa panel bez zdarzenia
metadata: 
  node_type: memory
  type: reference
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-09-07T18:49:46.049Z
---

`p-drawer` (PrimeNG 22) emituje `(onHide)` **wyłącznie wtedy, gdy zamyka się własną
drogą**: klawiszem `Escape` albo dotknięciem przyciemnionego tła. Ustawienie
`visible` na `false` z zewnątrz — czyli nasz `open.set(false)` z przycisku zamknięcia
albo po wyborze pozycji — **chowa panel, ale zdarzenia nie wywołuje**.

**Objaw, który to zdradził:** powrót zaznaczenia na przycisk otwierający działał przy
`Escape` i kliknięciu w tło, a przy przycisku zamknięcia i wyborze pozycji zostawiał
`document.activeElement === document.body`. Blokada przewijania zwalniała się
w każdym przypadku, więc cykl chowania wyglądał na kompletny — to właśnie myliło.

**Fałszywe tropy, które sprawdziłem i odrzuciłem:** że fokus ginie, bo panel żyje
jeszcze ~475 ms animacji wyjścia (odłożenie o klatkę nie pomogło); że pomaga zdjęcie
zaznaczenia przed zamknięciem (nie pomogło); że da się użyć `closeCallback`
z szablonu `#headless` — **w PrimeNG 22 ten szablon jest wstawiany przez
`ngTemplateOutlet` BEZ kontekstu**, więc żadnego `closeCallback` nie ma.

**How to apply:** przy zamknięciu zainicjowanym przez własny kod emituj swoje
zdarzenie **ręcznie**, obok `open.set(false)`. Drogi są rozłączne (biblioteka kontra
my), więc podwójna emisja nie grozi, a oddanie zaznaczenia i tak jest idempotentne.
Ta sama pułapka siedzi w `PublicMenuDrawer` w obszarze publicznym — zamknięcie jego
przyciskiem również gubi zaznaczenie; osobne zgłoszenie.

Pułapka pomiarowa przy diagnozie: syntetyczny `KeyboardEvent('keydown', {key:'Escape'})`
NIE zamyka szuflady — trzeba prawdziwego naciśnięcia klawisza. I nie rozpoznawaj
elementów po pierwszej klasie CSS: przycisk menu i przycisk zamknięcia mają oba
`p-ripple`, więc ślad fokusu wychodzi nieczytelny.

Pokrewne: [[zebrani-primeng-drawer-brak-role-dialog]],
[[zebrani-testy-jednostkowe-nie-lapia-cyklu-di]]
