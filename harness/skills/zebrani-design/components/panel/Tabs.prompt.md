PrimeNG `p-tabs`; splits one page into sibling views.

```html
<p-tabs value="0">
  <p-tablist>
    <p-tab value="0">Pieczątki</p-tab>
    <p-tab value="1">Poziomy</p-tab>
  </p-tablist>
  <p-tabpanels>
    <p-tabpanel value="0"><p>Program pieczątkowy.</p></p-tabpanel>
    <p-tabpanel value="1"><p>Program poziomów.</p></p-tabpanel>
  </p-tabpanels>
</p-tabs>
```

PROPOSAL — no confirmed Zebrani view uses tabs yet; the left menu carries navigation. Use it only for genuine in-page siblings, never as a substitute for the menu. The tab strip scrolls horizontally on narrow screens instead of wrapping.
