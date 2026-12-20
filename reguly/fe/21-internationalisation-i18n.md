## FE · Internationalisation (i18n)

- Every user-facing string MUST go through `ngx-translate` — visible text, button labels, placeholders, tooltips, `aria-label`, `aria-describedby`, toast text. Never hardcode strings.
  - Template: `{{ 'KEY' | translate }}`, `[attr.aria-label]="'KEY' | translate"`.
  - Component: `translate.instant('KEY')` or `translate.stream('KEY')`.
- Keys are written in **English**, dot-notation scoped to the feature: `FEATURE.COMPONENT.KEY`.
- **ALWAYS create/update every locale file declared by the project** (in `src/assets/i18n/<lang>.json`): every new key MUST be added to **all** active locale files before committing; never ship a key missing from any locale. New locales must also be wired into the SSR translate loader and `addLangs`. PrimeNG strings (where the project uses PrimeNG) via `PrimeNG.setTranslation` / PrimeLocale.
