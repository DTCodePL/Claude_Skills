The approved Zebrani.pl logo. In the product it is the `BrandLogo` component (`zeb-brand-logo`, `ZebraniFE/src/app/shared/brand/`), the single gate through which the mark reaches the UI; the files themselves are in `assets/logo/` here and `public/brand/` there, listed in `brand-assets.ts`.

```html
<!-- pełny logotyp; wariant Light/Dark wybiera CSS po `.app-dark`, nie TypeScript -->
<zeb-brand-logo [height]="32" />

<!-- dekoracyjny: nazwa marki stoi już obok jako tekst -->
<zeb-brand-logo [height]="24" alt="" />
```

Hard rules from the logo package: keep the file's proportions, never re-typeset the wordmark from a font, never recolour the Wasabi dot, never add an outline, shadow, gradient or extra backdrop to a transparent variant. Minimum sizes are enforced by the component — 24px for the lock-up, 16px for the symbol; below 24px switch to the symbol. The symbol variant has **no component input yet**: read `brandAssets.symbolOnLight` / `symbolOnDark` and render it through `NgOptimizedImage`. `on-light`/`on-dark` name the target background, not the ink of the file. The public brand name is always written `Zebrani.pl`, with the `.pl`.

The zebra is not part of the logo. It stands on empty and end screens in the existing product drawings (on an empty panel page next to the drawing of that page); its style and new poses are undefined. Do not draw a zebra, zebra stripes or any mascot illustration and present it as a Zebrani asset.
