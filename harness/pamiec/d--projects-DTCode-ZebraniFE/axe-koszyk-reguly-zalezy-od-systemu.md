---
name: axe-koszyk-reguly-zalezy-od-systemu
description: Ta sama reguła axe ląduje w innym koszyku na Windowsie i na Linuksie — asercja na mechanizmie daje CI czerwone tylko w CI
metadata:
  type: project
---

`color-contrast` w jsdom **nie dostaje werdyktu nigdzie**, ale KOSZYK, w którym ląduje, zależy od systemu operacyjnego. Zmierzone 2026-09-07 przebiegiem diagnostycznym, na tym samym axe i tym samym Node 26: Windows → `incomplete` (check rzuca wyjątkiem, axe zwraca komunikat „Axe encountered an error…”), Linux (CI) → `inapplicable` (axe uznaje regułę za nieprzystającą i nic dla niej nie zwraca).

**Why:** test asertujący koszyk (`incomplete`) przechodził lokalnie i padał wyłącznie w CI. Objaw wyglądał na regresję kodu, a był różnicą środowiska — kosztowało to cztery czerwone pushe do `main` (Bug #1965). Reguła asercji (skutek, nie mechanizm) jest w `AGENTS.md` (FE · Accessibility).

**How to apply:** sprawdzenie komunikatu awaryjnego („Axe encountered an error…”) rób WARUNKOWO, tam gdzie reguła faktycznie trafiła do `incomplete`. Uwaga: `aria-hidden-focus` zachowuje się tak samo na obu systemach — nie uogólniaj tej różnicy na wszystkie reguły z martwego pola. Powiązane:
[[zebrani-bramka-mierzy-nieotwarty-komponent]], [[figma-green-audit-false-positives]].
