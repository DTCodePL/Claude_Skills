---
name: primeng-tokeny-komponentu-tylko-z-komponentem
description: Zmienne `--p-<komponent>-*` (np. --p-card-shadow) istnieją tylko, gdy ten komponent PrimeNG jest na stronie — poza nim var() jest pusty
metadata:
  type: project
---

PrimeNG 22 wstrzykuje zmienne CSS komponentu (np. `--p-card-shadow`) dopiero, gdy komponent (`p-card`) wyrenderuje się na stronie. Własny styl z `var(--p-card-shadow)` działa więc tylko przypadkiem (inna karta wcześniej na trasie) i po bezpośrednim wejściu na stronę daje pusty cień. Zmierzone w #1726 (2026-12-13, recenzja R-K, potwierdzone w przeglądarce): Pulpit administratora bez `p-card` → token pusty. Poprawka: token semantyczny/globalny (`--p-overlay-select-shadow` dla stopnia nad kartą). Zastany ten sam błąd w 7 plikach (auth-screen, _purchase-layout, purchase-return, level-row, step-levels-config, step-levels-optional, logged/styles/_signal-card-surface) — zgłoszony właścicielowi jako propozycja Buga.

**Why:** lint i testy jsdom tego nie łapią; widać to tylko w przeglądarce przy wejściu prosto na stronę.
**How to apply:** w SCSS poza komponentem PrimeNG używaj tokenów semantycznych (`--p-surface-*`, `--p-overlay-*`, `--p-content-*`), nie `--p-<komponent>-*`; przy recenzji/odbiorze sprawdzaj `getComputedStyle(el).getPropertyValue('--p-…')` po bezpośrednim wejściu. Powiązane: [[zebrani-ui-tokeny-indeks]].
