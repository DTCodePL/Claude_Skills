---
name: bootstrap-utility-important-lamie-modyfikatory
description: "Zvendorowane klasy Bootstrapa (.flex-column,.d-flex…) mają !important — zastąpienie nimi właściwości, którą modyfikator stanu albo media query nadpisuje bez !important, cicho psuje ten stan"
metadata: 
  node_type: memory
  type: project
  originSessionId: 29bc905e-f8f9-405c-9e9c-927f14daf090
  modified: 2026-09-18T19:30:24.541Z
---

Audyt SCSS feature'a „Programy" (2026-09-18, PBI #1545–#1547) zalecił zamianę `display:flex; flex-direction:column`
na `.d-flex.flex-column` wszędzie, gdzie znikają ≥ 2 właściwości. Wykonawca odmówił w dwóch miejscach
i miał rację: `bootstrap-grid.min.css` deklaruje `.flex-column{flex-direction:column!important}`, a
`.zeb-wallet-section--added{flex-flow:row wrap}` (stan „karta w portfelu") oraz `card-code-dialog__level-footer`
(na wąskim ekranie `display:grid`) nadpisują tę samą właściwość zwykłą regułą — klasa z `!important`
zawsze by wygrała i stan UI przestałby działać, bez żadnego błędu lintu ani testu.

Z tego samego audytu: w zvendorowanym pliku NIE MA `.gap-*`, `.text-*`, `.w-*`, `.h-*`, `.ms-*/.me-*`;
skala `--zeb-space-*` nie pokrywa się numeracją ze skalą Bootstrapa (`space-4` = 1rem = `.px-3`).
Budżet `anyComponentStyle` mierzy zminifikowany CSS bez komentarzy; `@include` mixinu inline'uje
kod, więc deduplikacja źródła nie zmniejsza wyniku.

**Why:** reguła „responsywność na gridzie Bootstrapa" kusi, żeby przenosić utility klasami masowo;
`!important` zamienia tę zamianę w regresję tam, gdzie właściwość zależy od stanu lub breakpointu.

**How to apply:** brief substytucji Bootstrapem musi kazać sprawdzić, czy ŻADEN modyfikator (`--stan`),
`:host-context`, media query ani `[style.*]` nie nadpisuje tej właściwości — jeśli tak, właściwość
zostaje w SCSS. Weryfikuj listę klas w `bootstrap-grid.min.css` grepem, nie z pamięci Bootstrapa.
Pokrewne: [[zebrani-fe-primeng-first-minimal-custom-css]]
