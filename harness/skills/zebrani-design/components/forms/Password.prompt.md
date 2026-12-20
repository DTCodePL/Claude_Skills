PrimeNG `p-password`; use it wherever an account password is entered — registration, purchase and login.

```html
<label class="zeb-label" for="password">Hasło</label>
<!-- TODO(primeng-signal-forms): `$any()` jest TYMCZASOWE — obejście błędu typów PrimeNG
     zalecane przez dostawcę. Zdejmij, gdy wyjdzie PrimeNG > 22.0.0. -->
<p-password
  inputId="password"
  placeholder="Hasło"
  [toggleMask]="true"
  [feedback]="false"
  [fluid]="true"
  [formField]="$any(form.password)"
/>
```

The confirmed spec says registration offers show/hide and has NO repeat-password field, so leave `toggleMask` on. Password policy (8–512 chars, lower + upper + digit + special) belongs to the form, not to this component. Whether Zebrani shows a strength meter is MISSING SPEC, so `[feedback]` stays `false` until someone decides. `Password` extends `BaseInput`, so `[formField]` needs the temporary `$any()` cast — carry the `TODO(primeng-signal-forms)` marker with every use.
