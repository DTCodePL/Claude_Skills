Direct **Chart.js 4.6.3** wrapped in a single thin project component — do **not** use PrimeNG `p-chart`, which is `@deprecated` in PrimeNG 22. On the Admin Dashboard (`UI-ADMINISTRATOR-DASHBOARD`), all charts render through `zeb-admin-chart` (`AdminChart`, see `AT-PULPIT-ADMINISTRATORA`).

```html
<zeb-admin-chart type="bar" [data]="revenueData()" [options]="revenueOptions()" height="200px" />
<p class="zeb-visually-hidden">Wykres przychodu cyklicznego netto z ostatnich 12 miesięcy. Bieżący miesiąc: 4 200 zł, poprzedni miesiąc: 3 960 zł.</p>
```

Charts come from Chart.js only. Read dataset, axis and grid colours from live CSS theme tokens in the browser (via `getComputedStyle` after render, never on the server) and recompute them on theme change so charts follow Light/Dark. During SSR, render only the fixed-height container without drawing the canvas so layout does not shift on hydration. Mark decorative canvases `aria-hidden="true"` and always provide a text alternative repeating the key numbers — a canvas is not readable content. On the Admin Dashboard (`UI-ADMINISTRATOR-DASHBOARD`, `zatwierdzony`), charts are single-series in Jade (`Jade 500` light / `Jade 300` dark — no multi-series charts and no Wasabi in charts or meters); `UI-WLASCICIEL-DASHBOARD` remains a draft (`PROPOSAL`).
