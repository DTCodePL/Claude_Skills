PrimeNG `p-tag`; states a status inline — seller access state, program model, card level.

```html
<p-tag value="Aktywny dostęp" severity="success" icon="pi pi-check" />
<p-tag value="Dostęp odebrany" severity="secondary" icon="pi pi-lock" />
```

Give status tags an icon: the colour rules forbid colour as the sole carrier of state. `TagSeverity` is **narrower than `ButtonSeverity`** — it has no `primary` and no `help`, so there is no Wasabi tag; a reward is marked by its copy and icon, not by the CTA colour.
