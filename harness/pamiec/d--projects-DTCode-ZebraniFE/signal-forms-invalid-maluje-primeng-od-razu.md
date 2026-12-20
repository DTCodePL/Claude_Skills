---
name: signal-forms-invalid-maluje-primeng-od-razu
description: "[formField] przekazuje invalid() wprost do wejścia `invalid` kontrolek PrimeNG — puste wymagane pole jest czerwone od otwarcia dialogu; bramkuj walidator flagą w modelu"
metadata: 
  node_type: memory
  type: project
  originSessionId: 05c26404-402d-44f8-9005-e62ad816bc54
  modified: 2026-09-15T22:34:48.703Z
---

Signal Forms (`@angular/forms/signals`) przez `[formField]` ustawia wejście `invalid` na
kontrolce PrimeNG (`BaseEditableHolder.invalid`) z `field().invalid()` **bez względu na
`touched()`**, a Aura maluje `.p-invalid` czerwonym obrysem natychmiast. Zmierzone 2026-09-16
w `AddSellerDialog` (Feature #1493): trzy puste pola świeciły na czerwono od samego otwarcia,
choć komunikaty błędów były poprawnie schowane za `submitAttempted`.

**Why:** widoczność komunikatu i widoczność stanu `invalid` to dwa różne kanały — sterowanie
tylko `@if` w szablonie zostawia obrys. `[invalid]="…"` na hoście nie pomaga trwale, bo
`FormField` re-synchronizuje wejście co cykl (ta sama pułapka co z `[disabled]`, zgłoszona
przez wykonawcę FE-1 przy `p-toggleswitch`).

**How to apply:** bramkę wkładaj **do walidatora w schemacie**: albo `ctx.state.touched()`
(wzorzec `generate-batch-schema.ts` — czerwone po opuszczeniu pola), albo flaga w modelu
`submitAttempted: boolean` czytana `ctx.valueOf(path.submitAttempted)` (wzorzec
`add-seller-schema.ts` — czerwone dopiero po próbie zapisu). Test: `markAsTouched()` bez
flagi → `valid() === true`.

Pokrewne: [[signal-forms-submit-z-uchwytu-input-nie-dziala]], [[primeng-inputicon-bez-styleclass]]

**Powtórka 2026-11-17 (PBI #1664, okno działania administratora):** pułapka wróciła, bo brief B-FE2 jej nie przypominał, a recenzja Spark `max` i speci jej nie złapały — wyszła dopiero w browser-check. Gdy pole wymagane blokuje przycisk, bramka `touched()` w walidatorze wymaga osobnego `canSubmit` (computed na modelu) dla `[disabled]` i straży zatwierdzenia oraz `field().reset()` przy ponownym otwarciu okna. **Każdy brief FE z wymaganym polem Signal Forms cytuje tę notatkę.**
