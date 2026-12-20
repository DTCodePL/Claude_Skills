PrimeNG `p-toggleswitch`; use it when a setting applies immediately (dark mode, a cookie category).

```html
<div class="zeb-choice">
  <p-toggleswitch inputId="dark" [formField]="form.darkMode" />
  <label for="dark">Tryb ciemny</label>
</div>
```

If the change only takes effect after Save, use `p-checkbox` instead. Needs a visible text label next to it — the track colour alone does not state what is on.
