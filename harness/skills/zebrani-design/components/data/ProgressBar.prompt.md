PrimeNG `p-progressbar`; shows progress toward a reward or level, and loading.

```html
<p-progressbar [value]="70" />
<p>7 z 10 pieczątek</p>

<p-progressbar mode="indeterminate" [showValue]="false" />
```

The filled track is Wasabi — the reward colour — which is exactly what progress toward a reward should read as. Always state the raw numbers in text too ("7 z 10 pieczątek"); the bar alone is not the value. The component takes no `ariaLabel` input — the number lives in the adjacent text, which is where it belongs anyway.
