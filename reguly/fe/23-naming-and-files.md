## FE · Naming & Files

- **Suffixless** files and classes: `user-profile.ts` → `UserProfile`. Exceptions keeping a suffix: **Pipe**, **NgModule**, **functional cross-cutting artifacts** (`.guard.ts` / `.interceptor.ts` / `.resolver.ts`, e.g. `auth.guard.ts`, `http-error.interceptor.ts`), and **DTO** (`.request.ts` / `.response.ts`).
- Files: kebab-case; types/classes: PascalCase (describe role, not mechanism); functional artifacts (guard/interceptor/resolver): camelCase. Component selectors: app prefix + kebab-case; directive selectors: camelCase.
- **Enums over union types** for closed value sets — plain `enum` (not `const enum`), one per file in `enums/`. Localized labels/severity/icons go in a separate map file next to the enum (e.g. `account-status-labels.ts` → `Record<AccountStatus, …>`).

**Canonical naming table** (app selector prefix = `<prefix>`):

| Artifact       | File                       | Class / symbol        | Selector / name                     |
| -------------- | -------------------------- | --------------------- | ----------------------------------- |
| Component      | `user-profile.ts`          | `UserProfile`         | `<prefix>-user-profile`             |
| Layout shell   | `logged-layout.ts`         | `LoggedLayout`        | `<prefix>-logged-layout`            |
| Directive      | `highlight.ts`             | `Highlight`           | `[<prefix>Highlight]`               |
| Service        | `user-data.ts`             | `UserData`            | —                                   |
| Store          | `accounts.store.ts`        | `AccountsStore`       | —                                   |
| Guard          | `is-logged.guard.ts`       | `isLoggedGuard`       | —                                   |
| Interceptor    | `auth.interceptor.ts`      | `authInterceptor`     | —                                   |
| Resolver       | `seo.resolver.ts`          | `seoResolver`         | —                                   |
| **Pipe**       | `to-currency-pipe.ts`      | `ToCurrencyPipe`      | name string `toCurrency`            |
| Model          | `account.ts`               | `Account`             | —                                   |
| **DTO** req    | `login.request.ts`         | `LoginRequest`        | —                                   |
| **DTO** res    | `login.response.ts`        | `LoginResponse`       | —                                   |
| Enum           | `account-status.ts`        | `AccountStatus`       | members `PascalCase` / `UPPER_CASE` |
| Enum label map | `account-status-labels.ts` | `accountStatusLabels` | —                                   |
| Form schema    | `login-schema.ts`          | `loginSchema`         | —                                   |
| Server routes  | `app.routes.server.ts`     | `serverRoutes`        | —                                   |
| Test           | `user-profile.spec.ts`     | —                     | —                                   |
