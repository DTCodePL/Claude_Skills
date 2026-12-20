PrimeNG `p-select`; the single-choice dropdown — billing period, buyer type, language. For multi-choice use the same component with `[multiple]="true"` — **`MultiSelect` is deprecated in PrimeNG 22**.

```html
<label class="zeb-label" for="period">Okres rozliczeniowy</label>
<!-- TODO(primeng-signal-forms): `$any()` jest TYMCZASOWE — obejście błędu typów PrimeNG
     zalecane przez dostawcę. Zdejmij, gdy wyjdzie PrimeNG > 22.0.0. -->
<p-select
  inputId="period"
  [fluid]="true"
  [options]="periods"
  optionLabel="label"
  optionValue="value"
  placeholder="Wybierz okres"
  [formField]="$any(form.period)"
/>
```

The selected option uses `--p-highlight-*` (soft Wasabi) plus a check icon, so selection is never signalled by colour alone. Closes on outside click and `Escape`. Width comes from `[fluid]`, not from CSS on the host. `Select` extends `BaseInput`, so `[formField]` needs the temporary `$any()` cast with a `TODO(primeng-signal-forms)` marker. For 2–3 short mutually exclusive choices prefer `p-radiobutton` — no hover needed on mobile.
