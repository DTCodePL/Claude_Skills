PrimeNG `p-iconfield` + `p-inputicon`; use it to put a PrimeIcon inside a field — search, phone, e-mail.

```html
<p-iconfield>
  <p-inputicon class="pi pi-search" />
  <input pInputText placeholder="Szukaj klienta" [fluid]="true" />
</p-iconfield>
```

The icon is decorative (`aria-hidden`) and coloured with `--p-form-field-icon-color` (Jade). It never replaces the field label.
