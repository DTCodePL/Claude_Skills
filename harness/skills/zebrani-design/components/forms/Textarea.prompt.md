PrimeNG `pTextarea` — a directive on a native `<textarea>`, not a component. For free text such as a reward description.

```html
<label class="zeb-label" for="reward">Opis nagrody</label>
<textarea
  id="reward"
  pTextarea
  rows="4"
  placeholder="Opis nagrody"
  [fluid]="true"
  [formField]="form.description"
></textarea>
```

Same states as `pInputText`, and it binds to `[formField]` without `$any()`. Vertical resize only; `[autoResize]="true"` if the box should grow with the text.
