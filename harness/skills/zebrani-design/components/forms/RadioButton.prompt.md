PrimeNG `p-radiobutton`; the right control for the two program models (stamps vs levels) and the two billing periods.

```html
<fieldset>
  <legend>Model programu</legend>

  <div class="zeb-choice">
    <p-radiobutton inputId="model-stamps" value="pieczatki" [formField]="form.model" />
    <label for="model-stamps">Program pieczątkowy</label>
  </div>
  <div class="zeb-choice">
    <p-radiobutton inputId="model-tiers" value="poziomy" [formField]="form.model" />
    <label for="model-tiers">Program poziomów</label>
  </div>
</fieldset>
```

Every button in the group binds the same `[formField]`; the field itself supplies the name. Prefer radios over a Select when there are 2–3 options: every choice is visible and reachable without hover, which the mobile rules require. Group them with a `<fieldset>` + `<legend>`.
