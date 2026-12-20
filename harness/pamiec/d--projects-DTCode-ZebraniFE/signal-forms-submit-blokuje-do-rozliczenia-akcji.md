---
name: signal-forms-submit-blokuje-do-rozliczenia-akcji
description: "submit() Signal Forms ignoruje kolejne wywołania, dopóki promis akcji się nie rozliczy; reset() tego nie zdejmuje — akcja z firstValueFrom blokuje formularz na czas żądania"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 300ad30e-8b73-48a1-83f6-5ded534cc43c
  modified: 2026-09-30T16:48:45.847Z
---

`submit(form, action)` z `@angular/forms/signals` (22.1.x) zwraca `false` bez wołania akcji, gdy `submitState.submitting()` jest prawdą; `selfSubmitting` gaśnie dopiero w `finally` po rozliczeniu promisa akcji. `FieldTree.reset()` go NIE zdejmuje, a publiczne API ma tylko readonly `submitting`. Akcja w kształcie `firstValueFrom(http$)` trzyma więc formularz zablokowany przez całe żądanie — po zmianie konta w karcie (Bug #2498, 2026-09-30) przycisk konta B był aktywny (własna flaga zgaszona), a klik po cichu nic nie robił.

**Why:** zmierzone przez Sparka w źródle frameworka i testem (L3 → 2 testy czerwone mimo zgaszonej flagi `savingName`); wzorca nie widać w kodzie komponentu.

**How to apply:** akcja `submit()` ma tylko URUCHOMIĆ żądanie (`subscribe({ next, error })` + `return Promise.resolve(undefined)`) — wzorzec `PasswordChange.performChange` / `PhoneChange`; zaporą podwójnej wysyłki jest własna flaga „w toku” z tokenem próby (`attempt === this.saveAttempt` w `finalize`), którą reset (np. `onAccountSwitch`) może zgasić. Powiązane: [[signal-forms-submit-z-uchwytu-input-nie-dziala]], [[signal-forms-invalid-maluje-primeng-od-razu]].
