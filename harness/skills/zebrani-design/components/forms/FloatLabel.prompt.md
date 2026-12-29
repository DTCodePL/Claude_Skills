PrimeNG `p-floatlabel`; a compact alternative to a stacked label in dense forms such as the purchase screen.

```html
<p-floatlabel>
  <input id="email" pInputText [fluid]="true" [formField]="form.email" />
  <label for="email">Adres e-mail</label>
</p-floatlabel>
```

The Angular component projects its content, so the order inside matters: the control first, its `<label>` second — no `placeholder` trick is needed. Pick either FloatLabel or a stacked label for a whole form — do not mix within one form. The app uses stacked labels only: Aura's floated label is smaller than the 14px minimum and the preset does not raise it.
