PrimeNG `pInputText` — a directive on a native `<input>`, not a component. The default text field for e-mail, name, company, NIP, address and phone inputs.

```html
<label class="zeb-label" for="email">Adres e-mail</label>
<input id="email" pInputText placeholder="jan@firma.pl" [fluid]="true" [formField]="form.email" />

<input id="nip" pInputText [invalid]="true" [fluid]="true" [formField]="form.nip" />
<p-message severity="error" size="small">Numer NIP jest nieprawidłowy.</p-message>
```

Always give it a `<label>` (or wrap in `p-floatlabel`); a stacked label is 14/20 at weight 600, and the field has 12px corners. `[invalid]` must be accompanied by a `<p-message severity="error">` — the colour system forbids colour as the only error signal. Hover and focus borders both turn Jade, with a 3px Jade focus ring — the ring needs 3:1 against the surface and Wasabi does not clear it. The resting border is Cream 600 (light) / Ink 400 (dark), the lightest step in each family that passes the same 3:1 threshold.
