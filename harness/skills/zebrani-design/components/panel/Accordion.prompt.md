PrimeNG `p-accordion`; the FAQ section of the landing page is a confirmed navigation target, and this is the control for it.

```html
<p-accordion value="0">
  <p-accordion-panel value="0">
    <p-accordion-header>Czy potrzebuję terminala?</p-accordion-header>
    <p-accordion-content>
      <p>Nie.</p>
    </p-accordion-content>
  </p-accordion-panel>
</p-accordion>
```

Each panel carries its own `value`, and the accordion's `value` says which one is open. The header is a real `<button>` with `aria-expanded`, so it works by keyboard and without hover — required on mobile. FAQ copy itself is MISSING SPEC (KO-KOMUNIKACJA-MARKETINGOWA); never ship invented answers as approved.
