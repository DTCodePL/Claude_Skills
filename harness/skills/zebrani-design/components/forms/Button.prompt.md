PrimeNG buttons — the one primary Wasabi CTA per view, Jade secondary for supporting actions. **The `p-button` component is deprecated in PrimeNG 22**: use the `[pButton]` directive on a native `<button>`, and put the label text and the icon element directly in the host content (`ButtonLabel` / `ButtonIcon` are deprecated too).

```html
<button type="button" pButton>Zacznij teraz</button>
<button type="button" pButton severity="secondary" [text]="true">Anuluj</button>
<button type="button" pButton severity="secondary" [outlined]="true" aria-label="Pokaż kod QR">
  <i class="pi pi-qrcode"></i>
</button>
```

Rules: exactly one `severity="primary"` action per view — Wasabi is an accent, not a fill. `primary` always renders Ink text on Wasabi (`--p-primary-contrast-color`); white on Wasabi is forbidden (1.49:1). `severity="secondary"` is a filled Jade button (Cream label in light, Ink in dark), and Jade never means "success" — use `severity="success"` for that. The filled functional severities are mode-dependent: a dark fill with a Cream label in light, a light fill with an Ink label in dark. The `outlined` and `text` primary variants do NOT use `--p-primary-color` as their ink — Wasabi 400 as text is 1.11:1 on the worst light surface (the chrome band, Cream 300) and still only 1.42:1 on the content surface; they use `--p-zebrani-readable-primary-color`. Icon-only buttons need an `aria-label`. No arrow icons in buttons or links. An icon next to a label stays only when it means something: a lock on every button that takes money and on a blocked action, a QR code on "Pokaż kod", a pencil on edit, a bin on delete. "Utwórz nowy program" has no plus icon. On mobile pass `[fluid]="true"` — width is an input, not something you set with CSS on the host. Variants are boolean inputs (`[text]="true"`, `[outlined]="true"`, `[rounded]="true"`), not a `variant` string. The `[loading]` input is deprecated: use `disabled` plus your own `<i class="pi pi-spin pi-spinner">` in the content.

Shape and size come from the preset and the product tokens: 12px corners, a 600 label, never text below 14px (`size="small"` included). Widths are `--zeb-button-width-search` (80px), `-value` (120px), `-default` (144px) and `-main` (200px). A button with only an icon takes the class `zeb-icon-button` (at least 48×48px) and a tooltip with its name — see `Tooltip.prompt.md`.
