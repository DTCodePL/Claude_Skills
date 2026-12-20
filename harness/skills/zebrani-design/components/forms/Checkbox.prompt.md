PrimeNG `p-checkbox`; for consents on the purchase screen and cookie categories.

```html
<div class="zeb-choice">
  <p-checkbox inputId="terms" [binary]="true" [formField]="form.terms" />
  <label for="terms">Akceptuję regulamin</label>
</div>
```

Always pair with a clickable label. The check glyph carries the state alongside the Wasabi fill, so state survives without colour.
