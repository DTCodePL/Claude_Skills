PrimeNG's tooltip names a button that has only an icon: every such button gets one. In the app use the `zebIconTooltip` directive (`ZebraniFE/src/app/shared/icon-tooltip/`), which shows it on hover and on keyboard focus. Never the native HTML `title` attribute.

```html
<button
  type="button"
  pButton
  severity="secondary"
  [outlined]="true"
  class="zeb-icon-button"
  zebIconTooltip="Pokaż kod QR"
  tooltipPosition="top"
  aria-label="Pokaż kod QR"
>
  <i class="pi pi-qrcode"></i>
</button>
```

Never put information ONLY in a tooltip: the mobile rules require every basic action to work without hover, so the wrapped control still needs its own `aria-label`. The preset gives it 14px text, 6px × 10px padding and 6px corners.
