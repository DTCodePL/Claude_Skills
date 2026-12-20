---
name: signal-forms-no-native-constraint-attrs
description: "Signal Forms [formField] rejects static maxlength/minlength/required/min/max attrs (NG8022) — set them via the schema validator"
metadata: 
  node_type: memory
  type: project
  originSessionId: c132fe3b-427e-4169-98e2-81e6fdf552b2
---

In this Angular app (Signal Forms, `@angular/forms/signals`), an `<input [formField]="form.x">` MUST NOT carry a static native constraint attribute like `maxlength`, `minlength`, `required`, `min`, `max`, `pattern`. The `ng build` compiler fails with **NG8022: Setting the 'maxlength' attribute is not allowed on nodes using the '[formField]' directive**.

**Why:** the `[formField]` directive owns those DOM attributes and reflects them from the schema. Declaring `maxLength(path.x, 100)` in the `schema<T>()` fn (in `schemas/`) makes the directive set the DOM `maxlength` for you.

**How to apply:** put the constraint in the schema validator only; leave the template input free of the native attr. e.g. `schema` has `maxLength(path.firstName, 100)` → template input has just `[formField]="form.firstName"` (no `maxlength="100"`).

Note: `eslint`/`stylelint` do NOT catch this — only `ng build`'s template type-check does, so run a build before claiming done. Related: [[fe-enums-over-union-types]].

Also: `FieldTree<T>` (return type of `form()`) is NOT exported from `@angular/forms/signals`, so you can't cleanly type a child `input()` as the form/field — keep `[formField]` bindings in the component that owns the inferred `form` variable (like `login.ts`), and split off only the parts that don't need the form.
