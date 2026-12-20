---
name: primeng-first-in-figma
description: W Figmie nigdy nie rysuj komponentu od zera bez wcześniejszego sprawdzenia inwentarza biblioteki PrimeNG
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b3d00754-daff-496a-9afc-2a22018d9f66
  modified: 2026-08-02T10:24:21.052Z
---

Zanim powstanie JAKIKOLWIEK komponent w pliku Figma Zebrani.pl, trzeba sprawdzić, czy odpowiednik jest w podpiętej bibliotece „Primeng Design system (Community)". Dopiero gdy go nie ma — komponować z istniejących, a dopiero w ostateczności budować natywnie i oznaczyć to jako `LIBRARY GAP` w `component.description`.

**Why:** 2026-08-02 zbudowałem cztery atomy (NavItem, IconButton, LangSelect, AccountTrigger) ręcznie od zera, bo wpisałem „buduj natywnie" do briefu subagenta, zanim sprawdziłem bibliotekę. Damian to wychwycił („czemu nie używasz tych assetów tylko z naniesionymi kolorami? przecież taki był plan"). Odpowiedniki istniały dla wszystkich czterech — trzeba było wyrzucić i przebudować. Reguła nr 1 design systemu mówi wprost: *„Do not author new base components. Target: 0."*

**How to apply:** `search_design_system` zwraca szczątkowe wyniki — nie ufaj pojedynczemu zapytaniu. Odpal serię ~30 zapytań po nazwach komponentów PrimeNG i zsumuj, albo zaimportuj zestaw przez `importComponentSetByKeyAsync` i odczytaj `componentPropertyDefinitions` (sam import do odczytu **nie** tworzy węzłów na kanwie). Instancje z biblioteki da się przekolorować przez `setBoundVariableForPaint` na węzłach instancji — sprawdzone. Nie wymuszaj też własnych metryk (wysokości, promieni) na instancjach PrimeNG; natywne wartości są bliżej tego, co da realny kod Angulara. Powiązane: [[zebrani-figma-file-layout]].
