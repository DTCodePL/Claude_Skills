---
name: angular22-pulapki-kody-qr
description: "Cztery pułapki Angular 22 / PrimeNG 22 odkryte przy stronie Kody QR — httpResource.value() rzuca w błędzie, input.required w host binding daje NG0950 pod SSR, closeOnEscape czytane raz, FieldTree szerszego modelu nie pasuje do węższego"
metadata: 
  node_type: memory
  type: project
  originSessionId: 79a8c33f-8273-443c-ac26-bbe05f57a0ab
  modified: 2026-09-14T22:24:56.529Z
---

Odkryte 2026-09-14 (Feature #1522, strona Kody QR), każde kosztowało osobny przebieg:

1. **`httpResource.value()` RZUCA w stanie błędu** (Angular 22) — naiwne `value() ?? []` wysypuje
   całe renderowanie strony w stanie Error. Zawsze `hasValue()` przed `value()`.
2. **`input.required` czytane w wiązaniu hosta (`host: { '[style.--x]': 'tone()' }`) daje NG0950**
   („required but no value is available yet”) przy hydratacji SSR — testy jednostkowe tego nie łapią,
   bo ustawiają wejścia przed detekcją. Wejście czytane w `host` ma mieć wartość domyślną.
3. **PrimeNG `p-dialog` czyta `closeOnEscape` RAZ, przy pokazaniu** (`bindGlobalListeners()`), więc
   `[closeOnEscape]="!isDirty()"` nie działa dla formularza pobrudzonego po otwarciu. Stałe `false`
   + własny `(document:keydown.escape)`.
4. **`FieldTree<Większy>` nie jest przypisywalny do `FieldTree<Węższy>`** mimo identycznych pól —
   typ jest iterowalny po WSZYSTKICH wartościach modelu (`[Symbol.iterator]`). Komponent pola
   współdzielony między dwoma formularzami bierze osobne, liściowe `FieldTree` per pole.
5. `p-select [multiple]` nie ma `display="chip"` — to API przestarzałego `MultiSelect`.
6. Playwright `fill()` na `p-inputnumber` ustawia `value`, ale NIE aktualizuje modelu — wpisuj
   `pressSequentially` (to samo, co [[primeng-maxlength-blokuje-pole-z-maska]]).

**How to apply:** przy nowym widoku z `httpResource`, wymaganymi wejściami w `host` albo dialogiem
z potwierdzeniem odrzucenia — sprawdź te cztery punkty w briefie, zanim wykonawca je odkryje.
Powiązane: [[ng-serve-hmr-stary-styl-w-browser-check]], [[zebrani-kreator-blokuje-nawigacje-playwrighta]].
