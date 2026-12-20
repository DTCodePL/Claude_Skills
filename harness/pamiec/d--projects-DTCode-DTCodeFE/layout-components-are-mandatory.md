---
name: layout-components-are-mandatory
description: Każda strona w Figmie MUSI stać na komponentach Layout/*/Public jako żywa instancja — nigdy nie odtwarzać layoutu ani nie odczepiać instancji
metadata: 
  node_type: memory
  type: feedback
  originSessionId: dc044ce7-e19e-4202-a783-68097aefa3bf
  modified: 2026-07-20T07:07:29.774Z
---

**Zasada bezwzględna: każda makieta strony w pliku DTCode opiera się na komponentach layoutu — `Layout/Desktop/Public` (`27:750`) i `Layout/Mobile/Public` (`80:2`). Nigdy nie budować navbara ani stopki od zera na stronie i nigdy nie zostawiać makiety jako odczepionej kopii.**

**Why:** odczepiona (`detachInstance()`) albo ręcznie odtworzona makieta jest sierotą — jakakolwiek późniejsza zmiana w nawigacji czy stopce **nie spłynie** do takiej strony i system się rozjeżdża. User zwracał na to uwagę **trzykrotnie**, ostatnio wprost: *„czemu nie użyłeś jako podstawy naszych komponentów? Teraz jakakolwiek zmiana na layout nie będzie propagowana na stronę kontakt"*. Wcześniej: *„musisz go użyć, a nie odtwarzać"*.

**How to apply — zależnie od platformy (różnią się budową, patrz [[dtcode-figma-file]]):**
- **Desktop:** wariant ma `Body (slot)`. Dla nowej strony **dodaj nowy wariant do zestawu** (np. `Strona=Kontakt v2, Motyw=Light/Dark`) — klonuj istniejący wariant, przemianuj wg schematu `Strona=…, Motyw=…`, `set.appendChild(variant)`, wypełnij slot. Strona trzyma **instancje** tego wariantu.
- **Mobile:** komponent **nie ma slotu na body**. Wzorzec pliku: frame-wrapper zawierający **instancję layoutu** + `Body (slot)` jako **jej siostrę** na `y=60`. Stopka jest zakotwiczona do dołu, więc `inst.resize(360, 60+bodyH+footerH)` ustawia ją sama.
- **Dodawanie wariantów jest bezpieczne** — nie rusza istniejących wariantów ani ich instancji. To właściwy sposób na „nową wersję strony bez psucia starej".
- Jeśli wymaganie „nie edytuj istniejących makiet" zderza się z „użyj komponentu" — **rozwiązaniem jest NOWY WARIANT**, nigdy detach.

**Weryfikacja przed oddaniem roboty:** sprawdź, że każdy top-level węzeł makiety ma `type === 'INSTANCE'` (desktop) albo zawiera instancję layoutu (mobile), i wypisz `mainComponent.name`. Jeśli gdziekolwiek widzisz `FRAME` tam, gdzie powinna być instancja — layout jest odczepiony i trzeba to naprawić przed pokazaniem wyniku.

Powiązane: [[dtcode-figma-file]], [[dtcode-design-preferences]].
