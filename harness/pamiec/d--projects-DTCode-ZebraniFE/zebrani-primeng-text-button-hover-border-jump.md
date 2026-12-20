---
name: zebrani-primeng-text-button-hover-border-jump
description: "PrimeNG 22.1.2 dokłada realny 1px border na hover (.p-button:hover /.p-button-{severity}:hover) nawet dla wariantu [text], który na starcie ma border:0 — powoduje skok wysokości"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 697e5418-d605-4382-b81f-a23b4e780960
  modified: 2026-09-02T10:31:50.480Z
---

PrimeNG 22.1.2 ma bazową regułę CSS `.p-button:not(:disabled):hover { border: 1px solid var(--p-button-{severity}-hover-border-color);... }` (i analogiczną `.p-button-secondary:hover`, `.p-button-primary:hover` itd.) — **niezależną od wariantu** (`root`/`outlined`/`text`/`link`). Warianty `root`/`outlined` mają border zarezerwowany już na starcie (kolor = tło albo widoczny obrys), więc hover tylko zmienia kolor. Wariant `[text]="true"` na starcie ma `border: 0px none` (brak obrysu w ogóle) — więc to samo hover-CSS dokłada realny, wcześniej nieistniejący `1px solid` obrys, co **zmienia wysokość elementu o 2px** (1px góra + 1px dół) i widocznie „przesuwa" layout.

**Where found:** Stopka publiczna Zebrani.pl (`public-footer.scss`, PBI #1321, 2026-09-02) — linki `[pButton][text]` w kolumnach „Zebrani.pl"/„Dokumenty" zmieniały wysokość z 20px na 22px na hover. Użytkownik złapał to jako „strona skacze".

**Jak naprawić (bez `::ng-deep`/`.p-*`):** zarezerwować tę samą szerokość obrysu NA STAŁE, przezroczystą: `border: 1px solid transparent;` w regule własnej klasy (nie `border: 0`), plus nadpisać token koloru hover na `transparent` (`--p-button-primary-hover-border-color` i/lub `--p-button-{severity}-hover-border-color` w zależności od tego, czy `severity` jest ustawione). Efekt: PrimeNG nadal "dokłada" border na hover, ale ma tę samą szerokość co border już obecny na starcie i ten sam (przezroczysty) kolor — zero widocznej zmiany, zero skoku wysokości.

**How to apply:** Za każdym razem, gdy używasz `[pButton] [text]="true"` (dowolna severity, także bez severity → domyślnie primary), sprawdź realnym `getComputedStyle` w przeglądarce (nie tylko wizualnie), czy `border`/`height` różnią się między stanem spoczynkowym a `:hover` — jeśli tak, zastosuj wzorzec „`border: 1px solid transparent` + token koloru na `transparent`" zamiast `border: 0`. Dotyczy to też ewentualnego `:focus-visible`, jeśli PrimeNG analogicznie dokłada tam border.

Powiązane: [PrimeNG Drawer bez role=dialog](zebrani-primeng-drawer-brak-role-dialog.md) — inny udokumentowany przypadek, gdzie biblioteka ma zachowanie niespójne między wariantami/komponentami, którego nie da się naprawić inaczej niż lokalnym obejściem tokenowym.
