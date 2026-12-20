---
name: primeng-toggleswitch-odmowa-wymaga-afternextrender
description: "Cofnięcie przełącznika (p-toggleswitch + Signal Forms [formField]) po odmowie rodzica działa tylko w afterNextRender — synchroniczny set nie przerysowuje natywnego checked"
metadata:
  node_type: memory
  type: project
  originSessionId: 85d133a3-913a-46c6-8cf1-e825f8060bad
  modified: 2026-09-29T11:42:38.602Z
---

Bug #2557 (2026-09-29, `LevelRow`): po odmowie rodzica (granica drabiny 2–5) przełącznik miał wrócić do stanu z wejścia. Założenie briefu „`activeModel.set({ value: this.active() })` zaraz po `emit`” było BŁĘDNE — test dalej czerwony.

Przyczyna (źródła Angular/PrimeNG): kliknięcie natywnego checkboxa zmienia `checked` w przeglądarce; wiązanie PrimeNG `[checked]="$checked()"` wraca do wartości sprzed kliknięcia, więc z punktu widzenia Angulara nic się nie zmieniło i DOM nie jest przepisywany. Interop Signal Forms trzyma wartość w `bindings['controlValue']` (`_validation_errors-chunk.mjs`, `controlValueSignal` + `debounceSync`).

Działa: `afterNextRender(() => this.activeModel.set({ value: this.active() }), { injector })` — cofnięcie PO renderze, który związał nową wartość. Przy przyjęciu zmiany rodzic zmienia `active()` synchronicznie, więc reset jest no-op.

**Why:** synchroniczny reset przechodzi przez sygnały, ale nie dociera do natywnego `checked` — objaw identyczny z „poprawka nie działa”.
**How to apply:** każda kontrolka CVA PrimeNG (toggle, checkbox, radio), którą rodzic może odrzucić, cofa się w `afterNextRender` z jawnym `injector`; test: rodzic odmawiający + `aria-checked` po renderze. Zob. [[natywne-radio-rozjezdza-sie-z-jednokierunkowym-checked]].
