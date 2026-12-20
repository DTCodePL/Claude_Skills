---
name: zebrani-selectbutton-obrys-i-kreska-to-jedna-wartosc
description: W p-selectbutton pionowa kreska miedzy opcjami to prawa krawedz lewego przycisku, wiec tokenem nie da sie miec obrysu bez kreski
metadata:
  type: project
---

`p-selectbutton` **nie rysuje osobnego separatora**. Obrys grupy sklada sie z krawedzi
poszczegolnych `p-togglebutton`: CSS ustawia im `border-width: 1px 1px 1px 0`, a pierwszemu
dokłada `border-inline-start`. Pionowa kreska miedzy opcjami to zwyczajnie **prawa krawedz
lewego przycisku**.

Konsekwencja: `togglebutton.root.borderColor` steruje obrysem grupy I kreska naraz. Albo sa
oba, albo nie ma zadnego. Wyciecie samej kreski wymagaloby regul na `.p-*`, czego
`AGENTS.md` (FE · Styling & Colors) zabrania.

**Stan na 2026-09-09:** decyzja wlasciciela — kreska ma zniknac, wiec `borderColor` i
`checkedBorderColor` sa zrownane z torem (`{content.chrome.background}`), a granice kontrolki
niesie sam krok toru wobec karty: 1,32:1 w Light, 1,47:1 w Dark. **Nie przywracaj tam
`content.borderColor` w ramach porzadkow** — wroci z nim kreska. To samo obowiazuje w Figmie:
komponent biblioteczny `Toggle-Button` (plik `ngiTFSOqqH6zqnAGKZT3pd`) ma od tej daty
`State=Default` na `Semantic/surfaces/chrome` bez obrysu i `State=Active` na
`Semantic/surfaces/raised`; wczesniej aktywny byl wypelniony Wasabi.

**How to apply:** Kolory kontrolki zmieniaj w `theme/component-tokens.ts` (sekcja
`togglebutton`), nigdy w SCSS komponentu. Uzyc w kodzie sa dwa: konfigurator `/kup` i galeria
`/design/komponenty`; w Figmie **219 instancji na 4 stronach**, wiec kazda zmiana tego
komponentu jest zmiana przekrojowa. Powiazane:
[[zebrani-fe-primeng-first-minimal-custom-css]], [[skill-tokens-are-stale]].
