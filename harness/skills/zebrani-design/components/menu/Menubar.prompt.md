PrimeNG `p-menubar`; the public navbar's horizontal navigation.

```html
<p-menubar [model]="navItems()">
  <ng-template #start>
    <zeb-brand-logo [height]="28" />
  </ng-template>
  <ng-template #end>
    <button type="button" pButton size="small">Zacznij teraz</button>
  </ng-template>
</p-menubar>
```

"Zaloguj" is a plain link — there is one shared sign-in for every participant, so it must NOT be a dropdown of account types. Under 640px the list collapses behind the hamburger, so every item stays reachable without hover. This renders the navigation only — a public screen sits in the `PublicLayout` shell. The collapse width is the `breakpoint` input; keep it aligned with the Bootstrap grid breakpoints the product uses.
