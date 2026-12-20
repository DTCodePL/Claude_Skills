---
name: figma-query-nie-lyka-spacji-w-nazwie
description: Selektor node.query z atrybutem name zawierajacym spacje zwraca null zamiast bledu — uzywaj children.find
metadata: 
  node_type: memory
  type: reference
  originSessionId: 6e059ada-4e5c-4c27-b87e-a14810ae778f
  modified: 2026-08-10T19:30:29.667Z
---

`node.query('RECTANGLE[name=Klucz trzon]')` **nie znajduje niczego**, choć węzeł o takiej
nazwie istnieje. Selektor atrybutu urywa się na spacji. Nie ma błędu składni — jest cichy
`null`, który wybucha dopiero linijkę dalej jako `cannot read property 'clone' of null`.

**Why:** nazwy warstw w tym pliku są wielowyrazowe (`Klucz trzon`, `Belka pozycja`,
`Lupa soczewka`), więc trafia to niemal każde wyszukiwanie po nazwie. Jednowyrazowe
(`[name=Awatar]`) działają normalnie, co maskuje problem — część zapytań w tym samym
skrypcie przechodzi.

**How to apply:** do wyszukiwania po nazwie używaj
`frame.children.find(c => c.name === 'Klucz trzon')` albo
`findAll(n => n.name === '…')`. Gdy węzeł jest wymagany, rzuć własny błąd
(`if (!n) throw new Error('brak wezla …')`) — inaczej diagnoza pokaże mylące miejsce awarii.

Powiązane: [[figma-nie-kasuj-wezla-po-samej-nazwie]]
