PrimeNG `p-message`; the required companion to any invalid field and the way inline success/info is stated.

```html
<p-message severity="error" size="small">Konto z tym adresem e-mail już istnieje.</p-message>
<p-message severity="info">Roczny abonament jest korzystniejszy niż 12 płatności miesięcznych.</p-message>
```

The text is projected content, not a `text` input. Severities keep Aura's functional colours — brand Jade is NOT success and Wasabi is NOT info. Mind the family: `Message` and `Toast` are painted from **green/blue/yellow/red**, not the green/sky/orange/red that `Tag` and `Button` use, so `info` is blue here and `warn` is yellow. The preset only overrides the foreground (text, close-button focus ring) and keeps the vendor's ramp step — 800 in light, 300 in dark. Note `MessageSeverity` uses **`error`**, not `danger` — the unions differ per component. `error` renders `role="alert"`. Never show an invalid field without one of these.
