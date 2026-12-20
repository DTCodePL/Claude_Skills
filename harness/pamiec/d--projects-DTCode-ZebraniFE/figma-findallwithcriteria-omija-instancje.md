---
name: figma-findallwithcriteria-omija-instancje
description: findAllWithCriteria nie schodzi w poddrzewa instancji, wiec spis uzyc komponentu wychodzi pusty tam, gdzie komponent na pewno jest
metadata:
  type: reference
---

`page.findAllWithCriteria({ types: ['INSTANCE'] })` **nie wchodzi w poddrzewa instancji** —
znajduje tylko instancje lezace bezposrednio w zwyklych ramkach. `page.findAll(predykat)`
wchodzi i znajduje wszystko.

Zmierzone 2026-09-09 przy spisie uzyc `Toggle-Button` w pliku `Zebrani.pl`. Spis przez
`findAllWithCriteria` na 64 stronach zwrocil **3 strony i zero trafien na
`Public/BuySubscription`** — czyli na stronie, z ktorej minute wczesniej odczytalem te
instancje po ID. Ten sam spis przez `findAll` zwrocil **4 strony i 219 instancji**.

**Why:** Ekrany produktu sa budowane jako instancje layoutu z trescia w slocie
(`figma-views-start-from-layout-instance`), wiec KAZDY komponent na ekranie siedzi wewnatrz
instancji. Indeksowany `findAllWithCriteria` jest tam strukturalnie slepy — a zwraca pusta
liste, nie blad. To cichy falszywy negatyw: audyt „nic tego nie uzywa" przechodzi na zielono
i mozna na tej podstawie skasowac albo przemalowac komponent bez swiadomosci zasiegu.

**How to apply:** Do spisu uzyc komponentu uzywaj `findAll`, nie `findAllWithCriteria` —
wolniej, ale prawdziwie. `findAllWithCriteria` zostaw do skanu wlasnych komponentow na
stronie `Components`, gdzie instancji po drodze nie ma. Zawsze skonfrontuj wynik z jednym
miejscem, o ktorym WIESZ, ze komponent tam jest — pusty wynik dla tego miejsca demaskuje
slepote metody. Powiazane: [[figma-dzieci-instancji-ladowane-leniwie]],
[[figma-green-audit-false-positives]], [[podmiana-nadmiarowa-jest-niewidoczna]].
