## FE · Services & HTTP

- Single-responsibility services with **`@Service()`** (singleton root, no `providedIn`). Inject with `inject(HttpClient)`; `apiUrl = environment.apiUrl + 'x/'`.
- Reads → `httpResource(...)` / `rxResource({...})` (use SSR transfer cache to avoid double fetch). Commands/streams → `HttpClient` + `Observable`, map `response → model`.
