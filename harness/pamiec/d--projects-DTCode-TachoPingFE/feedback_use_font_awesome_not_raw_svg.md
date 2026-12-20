---
name: feedback_use_font_awesome_not_raw_svg
description: "Ikony rób przez Font Awesome (fa-icon), nie surowe inline SVG"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b0e2a413-911e-460f-8eb7-2489ce68465f
---

W komponentach Angulara używaj ikon **Font Awesome** (`<fa-icon [icon]="faX" />` z `FaIconComponent` + `@fortawesome/free-solid-svg-icons`), a NIE surowych inline `<svg><path d="..."/></svg>`.

**Why:** user wprost poprosił („nie uzywaj czystych svg tylko uzywaj font awesome"); projekt już ma Font Awesome (FaIconComponent używany m.in. w settings-mobile-page) — spójność + czytelność zamiast zaszytych ścieżek SVG.

**How to apply:** zamiast `<svg viewBox=...><path d=.../></svg>` daj `<fa-icon [icon]="faBan" />`; w komponencie `imports: [FaIconComponent]` + `protected readonly faBan = faBan;`. Mapowania użyte realnie: checkmark→`faCheck`, x→`faXmark`, znak zakazu→`faBan`. Wyjątek: animowany spinner zostaje czystym CSS (to nie ikona). Zastosowane w `payment-result-modal` (3 ikony statusów). Powiązane: [[project_stripe_migration_e2e]].

⚠️ **SIZING — GOTCHA (zweryfikowane pomiarem):** reguła rodzica `.badge svg { width/height }` NIE łapie ikony z fa-icon — svg należy do widoku `FaIconComponent` (inny scope enkapsulacji Emulated), więc selektor `svg` z komponentu-rodzica go nie dosięga. Efekt: ikona spada do domyślnych ~20×16 px zamiast zadanej. Projekt NIE używa `::ng-deep` (0 wystąpień). Konwencja projektu = **stylować host `fa-icon` przez `font-size` w SCSS** (`fa-icon { font-size: 38px; line-height: 1; }`) — FA skaluje ikonę: 1em = wysokość glifu; szerokość svg viewport = 1.25em, ale widoczny glif jest wyśrodkowany i height-constrained, więc wizualnie = oryginał. Przykłady w repo: `topbar.scss`, `notification-bell.scss` (`fa-icon { font-size: Npx }`).
