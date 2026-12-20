## FE · Core Architecture

The FE standard below is **mandatory** — prefer the documented successor over anything older and never silently deviate; a project departs from it only through its documented exceptions.

- **Angular 22**, standalone, **signal-first**, **zoneless**, **OnPush**, **SSR + SEO-first** (every route is server-rendered or prerendered; full HTML for crawlers), **UI = PrimeNG 22 / PrimeUI** (styled mode, design tokens, light + dark themes).
- TypeScript 6 (`strict`). Node ≥ 26. Builder `@angular/build:application`.
- PrimeUI license comes only from `PRIMEUI_LICENSE_KEY` in the untracked `.env.local`; `npm` lifecycle scripts generate the ignored `src/environments/primeui-license.generated.ts`. Never commit or log a real license key. A missing key must not break the build.
