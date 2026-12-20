---
name: figma-tryb-ciemny-mail-nadpisywal-pusta-kolekcje
description: "Złożone ramki Mail/*-Dark w pliku Zebrani.pl nadpisywały tryb kolekcji zmiennych, która nie niosła realnych kolorów — wygląd tekstowo nazwany \"Dark\" renderował się jak Light"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 13f5146e-5902-4f1b-9c2e-fa1fa75b462b
  modified: 2026-08-30T20:51:46.343Z
---

W pliku Figma Zebrani.pl (`ZvXQhQILd9smr1Q1Gnzn5F`) złożone ramki `Mail/{Nazwa} — {Device} — Dark` (i ich instancje Header/EmailBody/Footer) nadpisywały tryb TYLKO dla kolekcji `VariableCollectionId:19:17` na mode `19:2`. Ta kolekcja ma **zero zmiennych**. Realne kolory tła/tekstu (np. `Semantic/surfaces/raised`) żyją w kolekcji **`Zebrani PrimeNG`** (`VariableCollectionId:33011c5eef672fd490f6f209ea7d0ef2f87394a8/3732:46`, tryby `Light=1569:0` / `Dark=1572:5`), której tryb nigdy nie był nadpisywany na żadnej złożonej ramce Mail. Skutek: KAŻDA strona `Mail/*` w pliku — łącznie z zatwierdzonymi `Mail/Register`, `Mail/ForgotPassword`, `Mail/ResetPassword`, `Mail/LegalUpdate` — renderowała się na jasno nawet w wariancie nazwanym „Dark”. Jedyna widoczna różnica (biały zamiast granatowego logotyp) maskowała problem przy pobieżnej kontroli wzrokowej.

**Jak wykryć:** nie ufaj samej nazwie wariantu ani pojedynczemu zrzutowi ekranu — sprawdź `node.explicitVariableModes` na złożonej ramce i porównaj z kolekcją, do której faktycznie należy `boundVariables.fills[0]` na instancji treści (`figma.variables.getVariableByIdAsync` → `variableCollectionId`). Jeśli kolekcja nadpisywana w `explicitVariableModes` różni się od kolekcji zmiennej wypełnienia, tryb nie działa, niezależnie od tego, jak wygląda podpis wariantu.

**Jak naprawić:** na złożonej ramce Dark i jej instancjach Header/EmailBody/Footer wywołać dodatkowo `node.setExplicitVariableModeForCollection("VariableCollectionId:33011c5eef672fd490f6f209ea7d0ef2f87394a8/3732:46", "1572:5")` — obok istniejącego override'u na `19:17`. Naprawione 2026-08-30 na wszystkich 14 stronach `Mail/*` istniejących w pliku (10 nowych z PBI #1915 + 4 wcześniej zatwierdzone).

**Konsekwencja na przyszłość:** przy tworzeniu KOLEJNEJ strony `Mail/*` (klonowanie wzorca) sprawdź, czy klon niesie OBA override'y trybu, nie tylko `19:17` — sam fakt sklonowania z już "naprawionego" wzorca to zapewni, ale klonowanie z nienaprawionej starszej kopii (np. z historii pliku) odtworzy błąd.

Powiązane: [Render z Figmy nie jest dowodem](figma-render-nie-jest-dowodem.md), [Tryby nie utrwalają się wsadowo](figma-tryby-nie-utrwalaja-sie-wsadowo.md).
