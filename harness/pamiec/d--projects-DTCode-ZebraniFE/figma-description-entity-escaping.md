---
name: figma-description-entity-escaping
description: Figma eskaluje encje HTML przy każdym zapisie do component.description — nie używaj apostrofów ani znaku &
metadata: 
  node_type: memory
  type: reference
  originSessionId: b3d00754-daff-496a-9afc-2a22018d9f66
  modified: 2026-08-02T11:24:46.362Z
---

Przypisanie `node.description =...` przez Plugin API **samo eskaluje `&` na `&amp;`**. Każda kolejna edycja opisu nakłada eskalację ponownie, więc apostrof zapisany jako `&#39;` po trzech edycjach wyświetla się w Figmie dosłownie jako `&amp;amp;#39;`.

**Rozwiązanie: nie pisz w opisach prostych apostrofów (`'`) ani znaku `&`.** Używaj polskich cudzysłowów drukarskich `„` (U+201E) i `”` (U+201D) — nie ma czego eskalować, problem nie wraca, a przy okazji to poprawna polska typografia.

Jeśli musisz edytować opis, który już jest uszkodzony: odczytaj surową treść, policz poziom eskalacji (`&amp;amp;` → `&amp;` → `&`), zdekompensuj o jeden poziom PRZED przypisaniem, a po zapisie zweryfikuj świeżym, osobnym wywołaniem `use_figma`, że nie ma podciągu `&`.

**Why:** W sesji 2026-08-02 ta pułapka zadziałała trzy razy — opisy zestawów `Layout/Public/Desktop/Header` i `Footer` skończyły z podwójną i potrójną eskalacją, widoczną dla każdego, kto otworzy opis komponentu w Figmie. Kompensowanie poziomu eskalacji działa, ale jest kruche; usunięcie apostrofów rozwiązuje sprawę raz na zawsze.

**How to apply:** Pisząc jakikolwiek `component.description` w tym projekcie, od razu stosuj `„…”`. Powiązane: [[zebrani-figma-file-layout]].
