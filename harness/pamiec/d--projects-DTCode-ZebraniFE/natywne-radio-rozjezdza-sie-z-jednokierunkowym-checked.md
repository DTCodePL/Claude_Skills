---
name: natywne-radio-rozjezdza-sie-z-jednokierunkowym-checked
description: "Przy `[checked]` bez zapisu do modelu przeglądarka odznacza RODZEŃSTWO, a Angular tego nie odtwarza"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1abf6737-45f6-46ea-a8e1-513dc86ab556
  modified: 2026-09-10T00:41:41.360Z
---

Grupa natywnych `<input type="radio">` o wspólnym `name`, wiązana jednokierunkowo
(`[checked]="selected()"`), rozjeżdża się z modelem, gdy rodzic **nie przyjmuje** wyboru —
np. czeka na potwierdzenie w dialogu i użytkownik je anuluje.

Mechanizm: property binding porównuje z własną ostatnio zapisaną wartością WYRAŻENIA, nie ze
stanem DOM. Skoro `selected()` się nie zmieniło, Angular nie zapisuje nic z powrotem.

**Pułapka jest w rodzeństwie, nie w klikniętym elemencie.** Kliknięty input można cofnąć
w jego własnym `(change)` (`event.target.checked = selected()`). Ale przeglądarka przy okazji
odznaczyła input WCZEŚNIEJ zaznaczony, a ten nie dostaje żadnego zdarzenia i jego `selected()`
też się nie zmienia. Efekt: po anulowaniu **żaden** kafel nie jest zaznaczony, mimo że model
trzyma poprawną wartość. Zmierzone: obie własności `checked` fałszywe przy niezmienionym
szkicu.

**Rozwiązanie:** resynchronizacja na poziomie GRUPY — to jedyne miejsce widzące oba `<input>`.
Kafel wystawia publiczne `syncCheckedFromModel()` (przez `viewChild` na inpucie), grupa woła je
na WSZYSTKICH dzieciach zaraz po emisji wyboru. Synchronicznie, bo sygnał modelu rodzic zdążył
już zaktualizować, jeśli w ogóle zamierzał.

Naprawa cofnięcia samego siebie w kafelku **nie wystarcza** i wygląda na kompletną — pierwszy
wykonawca zatrzymał się dokładnie tam i udokumentował to jako zamknięte.
