## FE · Notifications (Toasts & Dialogs)

- Route everything through a single `Notification` facade (`success/error/warn/info/confirm`). Components never call the UI library directly.
- Toasts via **PrimeNG** (`MessageService` + `Toast`); dialogs/confirmations via **PrimeNG** (`DialogService` / `ConfirmationService`). Do not add a separate notification library.
- **Never** use browser `alert()` / `confirm()` or custom toasts. Pass a **translated string** to toasts, not a key.
- **Tooltips** via PrimeNG **`pTooltip`** (`Tooltip` directive from `primeng/tooltip`) with `tooltipPosition` — **never** the native HTML `title` attribute. Bind the tooltip text through the `translate` pipe (or an already-translated string).
