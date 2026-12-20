## FE · State Management

- Use signals for state and `computed()` for derived state; keep transformations pure.
- Change signals with `set` / `update` — **never `mutate`**.
- Remote data via `resource` / `httpResource` / `rxResource`. RxJS only for event streams and interop (`toSignal` / `toObservable`).
- No NgRx (optional `@ngrx/signals` SignalStore for large shared state).
- Browser storage via **ngx-webstorage** (`LocalStorageService` / `SessionStorageService`), always behind `isPlatformBrowser` (no storage on the SSR server).
