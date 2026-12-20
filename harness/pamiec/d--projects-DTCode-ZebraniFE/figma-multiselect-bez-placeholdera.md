---
name: figma-multiselect-bez-placeholdera
description: "Biblioteczny `Muti-Select` (PrimeNG DS Zebrani, key 5e5c7ab0…) nie ma ŻADNEGO węzła tekstowego w stanie pustym — ani w State=Default, ani w Active z Chips=false; do instancji nie da się dodać dzieci, więc stanu „placeholder Wszystkie programy” nie da się narysować z pliku konsumującego"
metadata:
  node_type: memory
  type: project
  originSessionId: b504c37d-d5ce-48e2-962a-aaca89db395c
  modified: 2026-09-21T22:12:04.172Z
---

Zmierzone 2026-09-22 (brief G1, filtr programów jako MultiSelect, PBI #2230): po
`importComponentSetByKeyAsync('5e5c7ab0be0101af54be60cb6d1f8a1259ff828e')` (zestaw
`Muti-Select`, `remote: true`, warianty `State=Active|Default|Error|Disabled`, boole
`Chips#783:5`, `Focused#783:6`) świeża instancja w `State=Default` ma w ramce `right`
**0 dzieci**; w `State=Active` z `Chips=false, Focused=false` — też 0. Struktura to tylko
`Muti-Select-Input > right (pusta) + chevron-down`. Sprawdzone bezpośrednim odczytem
`.children` na instancjach testowych (nie `findAll` — leniwe ładowanie).

**Why:** rozszerza [[figma-multiselect-chipy-tylko-w-active]] — brak nie tylko chipów
w Default, ale placeholdera w ogóle. [[figma-instancja-narzuca-geometrie]]: dzieci do
instancji nie dodasz, więc luki nie da się załatać z pliku Zebrani.pl.

**How to apply:** makieta kontrolki wielokrotnego wyboru pokazuje stan `Active` z chipami
(stan „coś zaznaczone”), a stan pusty z placeholderem opisuje się słownie w `description`
komponentu. Luka do zgłoszenia właścicielowi biblioteki „Primeng Design system (Zebrani)”:
węzeł tekstowy placeholdera w `State=Default`. Nie zlecaj briefu „MultiSelect z
placeholderem” dopóki biblioteka go nie ma.
