## FE · Components

- Keep components small and single-responsibility: **smart parent composing presentational sub-components**, never god components; split before a component bloats.
- Use `input()` / `output()` / `model()` functions (not decorators) and `computed()` for derived state.
- Set `changeDetection: ChangeDetectionStrategy.OnPush` explicitly.
- Presentational sub-components take only `input`/`output`, live next to the parent (`components/<parent>/`, `components/steps/`), and inject no **domain or HTTP** (`Data`/`Store`/`HttpClient`-backed) services. **Only exception:** infrastructure services such as `TranslateService` (and the `translate` pipe).
- **ALWAYS split every component into `.ts`, `.html` and `.scss`** (`templateUrl` + `styleUrl`/`styleUrls`, paths relative to the TS file). **Never** use inline `template:` or `styles:` (or `styleUrls` with literal CSS) — no exceptions, even for tiny components.
- Use `[class.x]` / `[style.x]` bindings — **never `ngClass` / `ngStyle`**.
- Components must be **SSR-safe** (no DOM access at construction/init).
