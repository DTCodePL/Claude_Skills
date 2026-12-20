PrimeNG `p-dialog`; the two confirmed modals — "Ustawienia cookies" and "Umów rozmowę".

```html
<p-dialog
  header="Umów rozmowę"
  [visible]="open()"
  (visibleChange)="open.set($event)"
  [modal]="true"
  [style]="{ width: '28rem' }"
>
  <p-iconfield>
    <p-inputicon class="pi pi-phone" />
    <input pInputText placeholder="Numer telefonu" [fluid]="true" />
  </p-iconfield>

  <ng-template #footer>
    <button type="button" pButton severity="secondary" [text]="true" (click)="open.set(false)">
      Anuluj
    </button>
    <button type="button" pButton>Wyślij prośbę</button>
  </ng-template>
</p-dialog>
```

Visibility is a two-way pair (`[visible]` + `(visibleChange)`) over a signal. Closes on Escape, mask click and the close button; the layout spec also requires focus to be trapped while open and returned to the invoking control afterwards — wire that in the host. The dialog is an overlay, so any DOM work around it belongs in `afterNextRender`, never at init. The mask is Ink at 45% (light) / 72% (dark), never neutral black. Note the send/validation behaviour of "Umów rozmowę" is MISSING SPEC.
