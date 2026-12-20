PrimeNG `p-toolbar`; the action bar above a list — search on the left, primary action on the right.

```html
<p-toolbar>
  <ng-template #start>
    <p-iconfield>
      <p-inputicon class="pi pi-search" />
      <input pInputText placeholder="Szukaj" />
    </p-iconfield>
  </ng-template>
  <ng-template #end>
    <button type="button" pButton><i class="pi pi-plus"></i>Dodaj sprzedawcę</button>
  </ng-template>
</p-toolbar>
```

The two sides are the `#start` and `#end` templates. Below 640px it becomes a single column, so put the primary action in `#end` and let it go `[fluid]="true"`.
