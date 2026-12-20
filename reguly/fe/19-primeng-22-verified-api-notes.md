## FE · PrimeNG 22 — verified API notes

Confirmed against the installed package; these bite immediately because `@typescript-eslint/no-deprecated` is an error.

- **`p-button` is deprecated** → use the `[pButton]` directive on a native `<button>`. `ButtonLabel` / `ButtonIcon` are deprecated too — put label text and icon element directly inside the host. The `[loading]` input is deprecated — use `disabled` plus your own spinner in the content.
- **`MultiSelect` is deprecated** → `Select` with `[multiple]="true"`.
- Control width comes from the component's **`[fluid]`** input, not from CSS on the host — setting `width: 100%` on `p-select` does not stretch its inner element.
- Severity unions differ per component: `ButtonSeverity` has `primary` and `help`, `TagSeverity` does not, `MessageSeverity` uses `error` (not `danger`). Do not reuse one list everywhere.
- **Signal Forms × PrimeNG.** Since PrimeNG 22.1.0 `BaseInput` types `min`/`max` and `pattern` correctly for `[formField]`. Never bypass Signal Forms type checks with a cast; when a control reports a type error, stop and find its cause.
