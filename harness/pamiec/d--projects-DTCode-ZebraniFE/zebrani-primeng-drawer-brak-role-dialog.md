---
name: zebrani-primeng-drawer-brak-role-dialog
description: "PrimeNG 22.1.2 Drawer renderuje zawsze role=\"complementary\" i nie wystawia aria-modal, nawet z [modal]=\"true\""
metadata: 
  node_type: memory
  type: reference
  originSessionId: 697e5418-d605-4382-b81f-a23b4e780960
  modified: 2026-09-02T09:54:34.563Z
---

`p-drawer` (PrimeNG 22.1.2, `primeng-drawer.mjs`) ma w szablonie **hardkodowany** `role="complementary"` na korzeniu panelu — nie ma wejścia, które by to zmieniało, i `[modal]="true"` nie dokłada `aria-modal="true"`. Poprawna semantyka dla nakładki z pułapką zaznaczenia to `role="dialog"` + `aria-modal="true"`, ale biblioteka tego nie daje.

**Where found:** Implementacja szuflady menu w nagłówku publicznym Zebrani.pl (`public-menu-drawer`, PBI #1320, 2026-09-02). Real axe-core w przeglądarce **nie zgłosił tego jako naruszenia** (axe nie ma reguły wymuszającej `role="dialog"` na elemencie z focus-trapem), więc jest to defekt widoczny tylko przy ręcznym audycie semantyki, nie w automatycznym skanie.

**How to apply:** Jeśli potrzebna jest poprawna semantyka dialogu na `p-drawer`, sprawdź najpierw czy komponent wystawia `pt`/passthrough dla sekcji `root` (`ptm('root')` istnieje w szablonie — `[pBind]="ptm('root')"`), ale **nie zweryfikowano**, czy PT może nadpisać statyczny atrybut `role` w tym samym elemencie (możliwe, że statyczny atrybut szablonu wygrywa). Przed poleganiem na PT do tego celu, zweryfikuj to empirycznie. W przeciwnym razie traktuj jako znany, zaakceptowany defekt biblioteki — analogicznie do listy `p-select`/`p-progressbar` w `AGENTS.md` (FE · Accessibility), którą warto rozszerzyć o ten przypadek, jeśli zespół zdecyduje się go formalnie zaakceptować zamiast naprawiać.
