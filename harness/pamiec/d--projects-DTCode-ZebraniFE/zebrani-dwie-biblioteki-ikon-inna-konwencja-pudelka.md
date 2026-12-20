---
name: zebrani-dwie-biblioteki-ikon-inna-konwencja-pudelka
description: "Ikony Zebrani wcinają glif do ~0,75 pudełka, PrimeIcons Community rysują od krawędzi — prosta podmiana powiększa każdy glif o jedną trzecią"
metadata: 
  node_type: memory
  type: project
  originSessionId: f7a80cb2-e74d-49db-a0b6-a36f5bd9d009
  modified: 2026-08-23T16:06:19.070Z
---

W pliku Figma Zebrani.pl żyją **dwie biblioteki ikon o niezgodnej konwencji pudełka**. Zmierzone 2026-08-23:

| Biblioteka | Stosunek ink do pudełka |
| --- | --- |
| *Primeng Design system (Zebrani)* | **0,688–0,766** (typowo ~0,75) |
| *PrimeIcons (Community)* | **1,000** — od krawędzi do krawędzi |

Dowód rozstrzygający leży w pliku, bo `chevron-down` pochodzi z obu naraz: wersja Zebrani rysuje `9,41 × 5,33` w pudełku 20, Community `16,43 × 9,29` w tym samym pudełku — **+75%**.

**Why:** `swapComponent` „z zachowaniem rozmiaru instancji" powiększa więc każdy glif o jedną trzecią liniowo (o ~77% powierzchni) — w tabelach, przyciskach i pastylkach o stałych slotach. Rozwiązanie, które nie rusza ani jednego piksela na ekranie: **komponent opakowujący** o rozmiarze docelowym, z instancją Community w środku i więzami `constraints {SCALE, SCALE}`. Zweryfikowane na 24/20/14 — stosunek 0,7500 w każdym, rozjazd wobec glifu Zebrani maks. 0,036 px.

**0,75 NIE jest stałą.** Rozrzut 0,688–0,766 to 11%; przy glifie z dolnego krańca płaskie 18/24 daje ink o 9% za duży. Każdy glif potrzebuje własnej zmierzonej pary: ink Zebrani ÷ pudełko **oraz** ink Community ÷ pudełko.

**How to apply — cztery pułapki potwierdzone pomiarem:**

1. **Subskrypcja biblioteki nie jest bramką API.** `importComponentByKeyAsync` działa w pliku, który Community nie subskrybuje; subskrypcja jest potrzebna wyłącznie po to, żeby projektanci widzieli ikony w panelu Assets.
2. **Glify Community przychodzą z zaszytą czernią bez wiązania**, podczas gdy każda ikona Zebrani niesie `Semantic/text/default-text`. Bez związania po imporcie dostajesz czarne ikony w trybie ciemnym.
3. **Dane wektorowe są inne, nie przeszczepione.** Community to **jedna** ścieżka `fill-rule="evenodd"` (obrys zamieniony na wypełnienie), Zebrani to **dwie**. Renderują się nieodróżnialnie, ale powierzchnia kolorowania spada z 2 wektorów do 1 — **każdy skrypt masowego przekolorowania zakładający strukturę Zebrani pokoloruje połowicznie**.
4. **Nadpisanie koloru przeżywa zagnieżdżenie w opakowaniu.** Figma rejestruje je jako prawidłowe `overrides`, nie odczepienie; przeżywa osobne wywołanie i rozwiązuje się per motyw. Oba poziomy wymagają `getMainComponentAsync` — patrz [[figma-dzieci-instancji-ladowane-leniwie]].

**Nazwy w bibliotece Zebrani są zgniłe** — komponent `circle` zawiera grupę `radio-off` (297 instancji jako kropka statusu), `ellipsis-v` zawiera `ellipses-h`. **Dopasowuj glify porównaniem danych ścieżek SVG, nigdy po nazwie i nigdy zrzutem.** Powiązane: [[zebrani-biblioteka-ikon-jest-przycietym-podzbiorem]], [[figma-ikona-maluje-wlasne-tlo]], [[figma-render-nie-jest-dowodem]].
