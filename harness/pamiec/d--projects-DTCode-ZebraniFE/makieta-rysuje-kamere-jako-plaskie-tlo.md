---
name: makieta-rysuje-kamere-jako-plaskie-tlo
description: Makieta Figmy rysuje podgląd aparatu jako płaskie Ink — przezroczyste wypełnienia i gołe podpisy z makiety znikają nad białym paragonem; na obrazie z kamery tylko nieprzezroczyste tła (color-mix wartości makiety z prymitywem tła)
metadata:
  node_type: memory
  type: feedback
  originSessionId: 90c23609-ad80-40fe-845a-b3e8ce48cf59
  modified: 2026-09-23T00:40:03.766Z
---

PBI #2137 (2026-09-23), nakładka „Skanuj kod”:
- Makieta `3673:467` wiąże przycisk „Wpisz kod ręcznie” jako szkło: `rgba(Cream 100, 0.1)` i obrys 55%.
- Nad płaskim tłem Ink w makiecie wygląda to jak ciemny przycisk. Wykonawca W4 odtworzył to dosłownie.
- Na żywym obrazie klient celuje w **biały paragon**, więc jasny tekst na 10% szkle znika. Tak samo znikał biały podpis „Skieruj aparat na kod z paragonu” (zrzut z atrapą białego kadru).

**Why:** makieta nie zna obrazu z kamery, więc kontrast policzony w Figmie nie przenosi się na żywy podgląd (WCAG 1.4.3). Plan R3 tego PBI i tak zakazywał szkła nad kamerą.

**How to apply:**
- **Tło:** każdy tekst i kontrolka na obrazie z kamery ma nieprzezroczyste tło. Robi się je jako `color-mix(in srgb, <kolor z makiety> <alfa>%, var(--p-zebrani-ink-950))`. Mieszanka dwóch nieprzezroczystych kolorów wygląda nad ciemnym tłem jak makieta, a kontrast nie zależy od obrazu.
- **Podpis:** idzie w pigułce w kolorze tła podglądu.
- **Kolory:** kamera jest ciemna w obu motywach, więc używaj prymitywów (`--p-zebrani-ink-950`, `--p-zebrani-cream-100`), nie `--p-surface-950`, bo to `light-dark(Cream 950, Ink 950)`.
- **Brief:** wymagaj zrzutu z atrapą **białego** kadru, nie tylko ciemnego.
- **Wypuszczenia poza kontener:** karta wystająca w makiecie poza kontener bywa zamierzona (karta programu „uniesiona” do krawędzi ScanCard w `3673:545`). Zanim nazwiesz to artefaktem, sprawdź, co traci treść bez wypuszczenia. Tu nazwa programu i linia kontekstu były ucięte.

Powiązane: [[zrzut-wykonawcy-trzeba-obejrzec]], [[angular22-pulapki-nakladki-skanuj-kod]], [[figma-render-nie-jest-dowodem]].
