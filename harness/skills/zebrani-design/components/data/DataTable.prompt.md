PrimeNG `p-table` (the Angular selector is `p-table`, not `p-datatable`); the sellers list and the admin users list.

```html
<div class="zeb-table-scroll">
  <p-table [value]="sellers()" [tableStyle]="{ 'min-width': '32rem' }">
    <ng-template #header>
      <tr>
        <th scope="col">Imię</th>
        <th scope="col">Dostęp</th>
      </tr>
    </ng-template>
    <ng-template #body let-seller>
      <tr>
        <td>{{ seller.name }}</td>
        <td><p-tag [severity]="seller.severity" [value]="seller.state" icon="pi pi-check" /></td>
      </tr>
    </ng-template>
  </p-table>
</div>
```

Sorting, filtering, selection and pagination are deliberately not mirrored — those are PrimeNG features to switch on in the app, not looks to invent here. On mobile the table scrolls horizontally inside its own container, which keeps the page itself free of horizontal scroll. PrimeNG 22 has no `emptymessage` template — render the empty state in the host, around the table.
