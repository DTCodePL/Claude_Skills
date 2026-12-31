---
name: angular-let-w-tresci-rzutowanej-wywraca-ssr
description: "`@let` w treści rzutowanej do komponentu, który jej nie renderuje (zamknięty overlay-panel), daje NG0502 i stronę 500 w SSR; testy jednostkowe zielone"
metadata:
  type: reference
---

`@let` w treści rzutowanej do `zeb-overlay-panel` / `zeb-bottom-sheet` (także wewnątrz zwykłego elementu w tej treści) przerywa render serwerowy, gdy okno jest zamknięte: NG0502 albo „Cannot read properties of null (reading 'parentElement')” → HTTP 500 (30.12.2026, #4114, Angular 22). Bezpieczne tylko w widokach osadzonych (`@if`, `@for`, `ng-template`). Zamiast tego `computed` w klasie.

Wykrycie: `grep "render nie powiódł"` w logu `ng serve` i status 200 strony. Vitest tego nie łapie.

Druga cicha pułapka z tego samego zadania: klasy `gap-*`, `list-unstyled`, `visually-hidden` nie istnieją w `src/vendor/bootstrap-grid.min.css`; sprawdza je `_robocze/przeglad/klasy.py`. Zobacz [[zebrani-fe-primeng-first-minimal-custom-css]].
