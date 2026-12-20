PrimeNG `p-badge`; a count or presence dot next to a menu item, avatar or button.

```html
<p-badge value="3" severity="secondary" />

<!-- bez `value` badge renderuje się jako sama kropka -->
<p-badge severity="danger" />
```

A bare dot conveys nothing to a screen reader — add text nearby or an `aria-label` on the host. Counts of stamps belong in a Tag or the progress readout, not a Badge.
