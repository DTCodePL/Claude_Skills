---
name: pbi-1099-figma-delete-dialog-frame
description: PBI #1099 delete-warning dialog — DONE in Figma (page 62-263, card node 333-501)
metadata:
  node_type: memory
  type: project
  originSessionId: 728d1743-05a0-452e-bee5-442c33cf5d97
---

Dla PBI #1099 (usuwanie aktu prawnego) **dialog ostrzegawczy trwałego usunięcia** został dodany w Figmie jako nowy frame na stronie **62-263** ("Logged/JournalList", plik UstawoŻerca: https://www.figma.com/design/NF2sMo5czLt2RCVpVHDDnb/Ustawo%C5%BBerca?node-id=62-263). Karta modala = node **333-501**, z labelem "Modal · Usunięcie aktu (trwałe)", umieszczona obok frame'u "Akcje — warianty" (108-239), ~x=1100/y=800.

Zawartość: nagłówek "Trwałe usunięcie aktu" + close, czerwona ikona ostrzeżenia, tekst o nieodwracalności, lista (skan i trafienia / pomysły / notatki), pogrubione pytanie, przyciski Anuluj (Secondary/Outline) + „Usuń trwale" (Danger/Filled — instancje z biblioteki „Primeng Design system"). Font Inter, paleta slate (#1e293b / #64748b / #b91c1c / #e2e8f0) zgodna z resztą pliku.

**Why:** nowy element UI poza node 108-239; realizacja reguły [[ux-changes-update-figma]] (patrz też [[figma-reuse-layout-component]]).

**How to apply:** GOTOWE. Dalsze zmiany dialogu w kodzie mirroruj do node 333-501. Koordynacja z Piotrem (zadanie Figma #1111).
