---
name: primeng-appendto-body-teleportuje-korzen-dialogu
description: "p-dialog z appendTo=\"body\" przenosi realny korzeń.p-dialog do body — reguły na korzeń w SCSS komponentu i wiązania [class]/[style] na tagu <p-dialog> trafiają w niewidoczną atrapę 0×0; działa tylko styleClass/[style] (inputy) i arkusz globalny"
metadata: 
  node_type: memory
  type: project
  originSessionId: 29bc905e-f8f9-405c-9e9c-927f14daf090
  modified: 2026-09-18T22:51:10.634Z
---

Przy rancie folii na dialogu kodu (PBI #1547, 2026-09-18) wykonawca postawił `[class.--levels]`
i `[style.--zeb-card-tier]` na tagu `<p-dialog>` oraz regułę `.zeb-card-code-dialog::after`
w `card-code-dialog.scss`. `getComputedStyle` pokazywał poprawne wartości, a ekran — nic:
PrimeNG przy `appendTo="body"` tworzy WIDOCZNY panel `.p-dialog` własnym szablonem i
teleportuje go do `<body>`; tag `<p-dialog>` zostaje w miejscu jako atrapa `0×0` z tymi
klasami. Panel nie ma atrybutu enkapsulacji komponentu-konsumenta, więc reguły z jego SCSS
celujące w KORZEŃ też go nie dosięgają (treść projektowana do środka — tak).

**Why:** trzy pomiary (`getBoundingClientRect` obu węzłów, klasy, `getComputedStyle`) były
zgodne z kodem, a zrzut nie — „stylujemy korzeń dialogu" jest fałszywą pewnością dla
każdego `appendTo="body"` w repo (`p-dialog`, `p-drawer`).

**How to apply:** klasy na panel przez input `styleClass`, style przez input `[style]`
(PrimeNG kopiuje je na realny węzeł); reguły na sam korzeń trzymaj w `src/styles.scss`
(globalnie, z komentarzem dlaczego) albo stawiaj dekorację na własnym wrapperze wewnątrz
treści, gdy ma nie obejmować stopki. Dowodem jest zrzut/`getBoundingClientRect` realnego
`.p-dialog`, nie `getComputedStyle` na tagu.
Pokrewne: [[primeng-dialog-ginie-pod-wlasna-nakladka]], [[zebrani-primeng-drawer-brak-role-dialog]]
