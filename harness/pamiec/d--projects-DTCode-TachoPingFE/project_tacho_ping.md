---
name: project-tacho-ping
description: Context about the TachoPingFE Angular project setup and tooling
metadata: 
  node_type: memory
  type: project
  originSessionId: e016ce02-38f3-47a0-a20b-933d528db38d
---

Angular 22 (standalone components, SSR enabled) project with ESLint 10 flat config. (Upgraded from Angular 21 — see [[project-ng-bootstrap-legacy-peer-deps]] for the one remaining peer-dep caveat.)

**ESLint stack:**
- ESLint 10 + `eslint.config.mjs` (flat config, `.mjs` extension to avoid `"type":"module"` in package.json)
- `@angular-eslint/eslint-plugin` v22 + `@angular-eslint/eslint-plugin-template` v22 (track the Angular major)
- `typescript-eslint` v8 (unified package)
- `eslint-plugin-prettier` v5 + `@eslint/js`
- `parserOptions.project` points to `tsconfig.app.json` (not `tsconfig.json` which has `"files":[]`)

**Why:** ESLint 10 doesn't support `.eslintrc.json` legacy config. `tsconfig.json` uses project references with empty `files: []`, so linting requires `tsconfig.app.json`.

**How to apply:** When adding new ESLint rules or troubleshooting, use `eslint.config.mjs`. For tsconfig path issues with typescript-eslint, always point to `tsconfig.app.json`.

**Angular prefix:** `tp` (e.g. `tp-root`, `tpDirective`)
