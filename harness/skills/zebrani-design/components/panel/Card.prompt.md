PrimeNG `p-card`; the default container for a block of content on a Cream page. The inputs are `header` and **`subheader`** — not `title` / `subtitle`.

```html
<p-card header="Kawiarnia Podgórna" subheader="Program pieczątkowy · 10 pieczątek">
  <p-progressbar [value]="70" />
  <p>7 z 10 pieczątek</p>
</p-card>
```

The card surface is `--p-content-background` — Cream 50 in light, Ink 900 in dark. There is no pure white anywhere in the preset; even `surface.0` is Cream 50. Border 1px `--p-content-border-color`, radius `--p-border-radius-xl` (12px), one very soft Ink-tinted shadow. Do not add a coloured left border or a gradient — neither exists in Aura.
