PrimeNG's `pTooltip` directive; use it to name an icon-only control on desktop. Never the native HTML `title` attribute.

```html
<button
  type="button"
  pButton
  severity="secondary"
  [outlined]="true"
  pTooltip="Pokaż kod QR"
  tooltipPosition="top"
  aria-label="Pokaż kod QR"
>
  <i class="pi pi-qrcode"></i>
</button>
```

Never put information ONLY in a tooltip: the mobile rules require every basic action to work without hover, so the wrapped control still needs its own `aria-label`. Shows on focus as well as hover.
