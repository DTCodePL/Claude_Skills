PrimeNG `p-menu`; the vertical menu used for the authenticated left menu's role groups.

```html
<p-menu [model]="menuGroups()" />
```

```ts
// MenuItem[] — grupa to pozycja z `items`; ikona to pełna para klas.
protected readonly menuGroups = computed<MenuItem[]>(() => [
  {
    label: 'Moje karty',
    items: [
      { label: 'Karty', icon: 'pi pi-id-card', routerLink: '/panel/programy' },
    ],
  },
]);
```

Only the approved group names may appear: `Moje karty`, `Mój biznes`, `Administracja`. Groups are shown per role and one account may show several at once. Item ORDER is not decided (KO-WIDOKI-APLIKACJI) — do not present an order as approved. This component renders the menu, **not** the layout: screens sit in the `LoggedLayout` shell — see [`guidelines/03-layout-contracts.html`](../../guidelines/03-layout-contracts.html).
