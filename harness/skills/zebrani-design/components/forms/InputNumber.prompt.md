PrimeNG `p-inputnumber`; use it for counted values such as a stamp threshold or a level boundary.

```html
<label class="zeb-label" for="threshold">Pieczątek do nagrody</label>
<p-inputnumber
  inputId="threshold"
  [fluid]="true"
  [min]="1"
  [max]="50"
  [showButtons]="true"
  [formField]="form.stampsRequired"
/>
```

Numeric fields are the one case that binds to `[formField]` **without** `$any()` — the PrimeNG/Signal Forms type conflict only bites non-numeric values. Note: the purchase screen has NO quantity field — price depends only on the billing period (RB-ABONAMENT-JEDEN-ZAKRES). Do not add one.
