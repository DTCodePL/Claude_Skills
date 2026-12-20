PrimeNG `p-chip`; represents an entity a user added — a linked device, a filter, a location.

```html
<p-chip label="iPhone kasa 1" icon="pi pi-mobile" [removable]="true" (onRemove)="detach()" />
```

Chip is neutral by design — it is not a status. For status use `Tag`. The remove button carries its own `aria-label`. Note `icon` takes the full class pair (`pi pi-mobile`), not the bare glyph name.
