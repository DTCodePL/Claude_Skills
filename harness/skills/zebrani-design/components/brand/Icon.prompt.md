PrimeIcons is the only icon set Zebrani.pl uses. In Angular there is no icon component to import: PrimeIcons is a **font**, used directly as `<i class="pi pi-*">`.

```html
<!-- dekoracyjna -->
<i class="pi pi-check" aria-hidden="true"></i>

<!-- znacząca: własna nazwa dostępna -->
<i class="pi pi-qrcode" role="img" aria-label="Kod QR"></i>
```

Never redraw a PrimeIcon as inline SVG, never substitute an emoji, and never mix in a second icon set. Browse names at primefaces.org/primeicons. If a needed glyph does not exist in PrimeIcons, that is a LIBRARY GAP — record it in `guidelines/99-audit.html` rather than drawing one.
