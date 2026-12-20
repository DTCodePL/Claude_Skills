---
name: axe-koszyk-reguly-zalezy-od-systemu
description: Ta sama reguła axe ląduje w innym koszyku na Windowsie i na Linuksie — asercja na mechanizmie daje CI czerwone tylko w CI
metadata:
  type: project
---

`color-contrast` w jsdom **nie dostaje werdyktu nigdzie**, ale KOSZYK, w którym ląduje,
zależy od systemu operacyjnego. Zmierzone 2026-09-07 przebiegiem diagnostycznym, na tym
samym axe i tym samym Node 26:

| Środowisko | incomplete | passes | violations | inapplicable |
| --- | --- | --- | --- | --- |
| Windows | **TAK** (komunikat „Axe encountered an error…") | nie | nie | nie |
| Linux (CI) | nie | nie | nie | **TAK** |

Na Windowsie check rzuca wyjątkiem, więc axe zwraca komunikat awaryjny. Na Linuksie axe
uznaje regułę za **nieprzystającą** i nie zwraca dla niej nic.

**Dlaczego to boli:** test asertujący `incomplete` przechodzi lokalnie i pada wyłącznie
w CI. Objaw wygląda na regresję kodu, a jest różnicą środowiska. Kosztowało to
**cztery kolejne czerwone pushe do `main`** (Bug #1965), zanim ktokolwiek to zdiagnozował,
bo lokalnie wszystko było zielone.

**Jak stosować:** asertuj SKUTEK, nigdy drogę dojścia — „reguła nie pojawia się ani
w `passes`, ani w `violations`”. To jest dokładnie ta teza, która ma znaczenie („zielony
AXE nie jest dowodem kontrastu”), i to ona zapali się, gdy jsdom nauczy się rasteryzować
kolory. Sprawdzenie komunikatu awaryjnego rób WARUNKOWO, tam gdzie reguła faktycznie
trafiła do `incomplete`.

Uwaga: `aria-hidden-focus` zachowuje się tak samo na obu systemach — nie uogólniaj tej
różnicy na wszystkie reguły z martwego pola. Powiązane:
[[zebrani-bramka-mierzy-nieotwarty-komponent]], [[figma-green-audit-false-positives]].
