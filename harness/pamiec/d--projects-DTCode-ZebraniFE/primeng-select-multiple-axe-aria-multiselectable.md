---
name: primeng-select-multiple-axe-aria-multiselectable
description: "`p-select [multiple]=\"true\"` (PrimeNG 22.1.x) wiesza `aria-multiselectable` na `role=\"combobox\"` — AXE `aria-allowed-attr` (critical) + „needs review” `aria-input-field-name`; spec przyjmuje to jak galeria: `allowedExternalViolations` + `expectedManualReview` + sprawcy przypięci do `#inputId`"
metadata: 
  node_type: memory
  type: project
  originSessionId: b504c37d-d5ce-48e2-962a-aaca89db395c
  modified: 2026-09-21T18:14:01.363Z
---

Dialog korekty pieczątek (Feature #1573) w trybie zbiorczym renderuje `p-select [multiple]`;
AXE w jsdom zgłasza `aria-allowed-attr` („aria-multiselectable nie jest dozwolone dla combobox”)
oraz pozycję do oceny człowieka `aria-input-field-name`. To ten sam znany defekt host bindingu
PrimeNG, który `public/design/components/components-gallery/components-gallery.spec.ts` przyjmuje
dla `#gal-benefits` — nie nasz błąd, nie do naprawienia CSS-em ani atrybutem (bez `.p-*`).

**Why:** bez tego wzorca każdy nowy spec z `p-select [multiple]` będzie czerwony, a kuszące
„obejście” to usunięcie AXE z testu — czego nie wolno robić (AXE strony/dialogu jest standardem).

**How to apply:** w specu dialogu/strony z `p-select [multiple]`:
`expectNoAxeViolations(host, { allowedExternalViolations: ['aria-allowed-attr'],
expectedManualReview: ['aria-input-field-name'] })` i asercja, że lista sprawców to DOKŁADNIE
`['#<inputId selecta>']` (jak `offenders` w galerii) — wpis na liście nie może przykryć własnego
błędu gdzie indziej. Wzorzec: `logged/customers/components/customers/components/
adjust-stamps-dialog/adjust-stamps-dialog.spec.ts`. Gdy PrimeNG naprawi host binding, test
zacznie padać na pustej liście sprawców — wtedy usuń wyjątek (tak działa też galeria).
Pokrewne: [[axe-koszyk-reguly-zalezy-od-systemu]], [[zebrani-primeng-drawer-brak-role-dialog]].
