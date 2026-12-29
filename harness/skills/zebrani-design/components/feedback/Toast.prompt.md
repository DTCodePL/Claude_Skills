PrimeNG `p-toast`, wired once in the layout shell and driven only through the `Notification` facade (`ZebraniFE/src/app/core/notifications/`); confirms an action that has already happened — a stamp added, a reward released.

```html
<!-- jedno wystąpienie na aplikację, w powłoce layoutu -->
<p-toast />
```

```ts
// Komponenty nie wołają MessageService — wszystko idzie przez fasadę.
private readonly notification = inject(Notification);

this.notification.success('Pieczątka dodana — 7 z 10');
```

Toasts are for transient feedback. Anything the user must act on — an existing-account error on the purchase screen, a PIN lockout — belongs in an inline `Message`, not here. The container is a polite live region; `error` messages also carry `role="alert"`. Pass a **translated string**, never a translation key. A toast is opaque: the preset removes the blur and fills it with a solid colour, so the page under it never mixes with its text. Its detail line is 14px.
