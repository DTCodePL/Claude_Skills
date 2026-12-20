## FE · Forms

- **Signal Forms** (`@angular/forms/signals`) are the standard. Model = `signal<T>(...)`; `form(model, schemaFn)`; bind `[formField]="form.field"`; read field state via `form.field().valid()/.touched()/.errors()`; submit via `void submit(form, { action: () => … })`, `void submit(form, () => …)` or `submission.action` in `form()`, each returning a `Promise` (e.g. `firstValueFrom(…)` or `Promise.resolve(undefined)`) without `async`/`await` (see FE · Observables vs Promises).
- Schemas live one-per-file in `schemas/`; compose with `schema<T>()` + `apply`/`applyWhen`/`applyEach`. A validator returns `undefined` (not `null`) when valid.
- Do not mix `@angular/forms` with `@angular/forms/signals`.
