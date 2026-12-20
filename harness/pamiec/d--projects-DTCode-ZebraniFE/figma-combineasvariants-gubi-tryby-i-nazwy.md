---
name: figma-combineasvariants-gubi-tryby-i-nazwy
description: combineAsVariants po cichu gubi tryby zmiennych i przemianowane warianty; rozszerzenie zestawu zmienia jego ID i zrywa istniejące instancje
metadata: 
  node_type: memory
  type: reference
  originSessionId: 7b7a0f6f-942b-4e78-b2cf-60b173eabe34
  modified: 2026-08-23T19:35:07.291Z
---

Trzy pułapki `combineAsVariants`, wszystkie ciche — bez wyjątku, bez ostrzeżenia. Zmierzone przy budowie makiet Owner Onboarding 2026-08-11.

**Gubi tryby zmiennych.** Wariant, który miał komplet trzech trybów po `clone()`, może mieć dwa po połączeniu w zestaw. Weryfikuj `Object.keys(node.explicitVariableModes).length` **po połączeniu**, nie tylko po klonowaniu. Przy 24 wariantach `ModelTile` pierwsza próba zostawiła wszystkie 12 ciemnych na dwóch trybach.

**Nie respektuje zmiany nazwy komponentu żyjącego już w zestawie.** Przemianowanie wariantu wewnątrz istniejącego `COMPONENT_SET`, a potem `combineAsVariants` — przemianowane warianty po cichu wypadają, mimo że `variantProperties` odczytuje się poprawnie zaraz po zmianie nazwy. Trzeba wyrzucić **wszystkie** warianty z zestawu przed łączeniem, także te, których nie zmieniasz.

**Rozszerzenie zestawu przez `combineAsVariants` daje NOWE ID** — ale samo dołożenie wariantu go nie zmienia, patrz [[figma-rozszerzenie-zestawu-przez-appendchild]]. Stary zestaw zostaje pusty i idzie do kasacji, a wszystkie istniejące instancje wskazują na nieistniejący komponent. Przed skasowaniem starego przemigruj je przez `instance.swapComponent(...)` — także te na ekranach, których zadanie w ogóle nie wymienia.

**Zwęża warianty, gdy zestaw dostanie auto-layout.** Zmierzone 2026-08-23 przy budowie `PasekZakladek`: `combineAsVariants` plus auto-layout na powstałym zestawie **po cichu przestawił wszystkie warianty z 992 na 612 px**. Zapis przeszedł bez błędu ani ostrzeżenia; wyłapał to dopiero odczyt kontrolny szerokości. To ten sam wzorzec co reszta rodziny — **zapis przechodzi, nie zachodząc tak, jak zakładasz** — patrz [[figma-instancja-nie-hydratuje-po-swapcomponent]].

**Why:** Każda z tych czterech psuje coś, co wygląda na zbudowane poprawnie. Tryb ciemny „działa" do momentu przełączenia motywu, brakujący wariant zauważa się przy próbie użycia, a zerwane instancje odkrywa dopiero ktoś otwierający cudzy ekran.

**How to apply:** Po każdym `combineAsVariants` odczytaj i wypisz: liczbę wariantów, ich nazwy, **szerokość i wysokość każdego**, liczbę trybów na każdym ciemnym, oraz — jeśli zestaw powstał na nowo — listę instancji wskazujących na stare ID.

**Osobno o dowodzie:** zamiana ramki na instancję komponentu **z definicji zmienia odcisk strukturalny, nie zmieniając ani piksela** — Figma nie eksponuje ukrytych dzieci instancji w `children`, więc znikają one z odcisku. Surowe porównanie hashy pokaże wtedy „zmianę" tam, gdzie robota jest poprawna. Dowodem musi być **odcisk węzłów widocznych** porównany z odciskiem odpowiedniego wariantu, plus wyliczenie delty (np. „−4 ukryte `Wskaznik` na kopię × 2 kopie = −8"). Powiązane: [[zebrani-figma-file-layout]], [[figma-zestaw-wariantow-nie-rosnie]].
