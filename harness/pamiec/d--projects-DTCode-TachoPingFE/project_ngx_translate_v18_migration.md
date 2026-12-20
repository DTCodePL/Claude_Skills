---
name: project_ngx_translate_v18_migration
description: "ngx-translate 17→18 upgrade — TranslateModule removed (use TranslatePipe), and provideTranslateLoader/Compiler/Parser with a custom class breaks under SSR minification"
metadata: 
  node_type: memory
  type: project
  originSessionId: e08dfb71-3033-424e-9247-ffcdedb0315f
---

Upgraded @ngx-translate/core + http-loader 17.0.0 → 18.0.0 (alongside Angular 22.0.0→22.0.1, @types/node, eslint 10.5.0) on 2026-06-15.

**Breaking change 1 — `TranslateModule` removed in v18.** It only ever enabled the `| translate` pipe here (zero directive usage: no `translate=`/`[translate]`/`translateParams`). Migration = global token replace `TranslateModule` → `TranslatePipe` across 121 standalone components (in both the import and the `imports: []` array). Two files (driver-pin, tp-confirm-dialog) had a dead `TranslateModule` import → after the swap Angular flagged `TranslatePipe` as unused (NG8113) → removed it there. v17-era API (`provideTranslateService`, `fallbackLang`, `currentLang()` signal) was already in use, so app.config needed no change.

**Breaking change 2 (GOTCHA) — `provideTranslateLoader(MyClass)` crashes SSR/prerender.** v18's `provideTranslateLoader`/`provideTranslateCompiler`/`provideTranslateParser`/`provideMissingTranslationHandler` route a bare function through `toProvider()` which uses `isClass(fn) = /^class\s/.test(Function.prototype.toString.call(fn))` to choose useClass vs useFactory. esbuild minifies our plain single-use `TranslateServerLoader` into an anonymous `class{...}` expression (no space after `class`) → `isClass` returns false → registered as `useFactory` → Angular calls the class WITHOUT `new` → `TypeError: Class constructor fa cannot be invoked without 'new'` during `ng build` route extraction ("Prerendered 0 static routes", build fails → would break Docker/CI deploy). Browser build is unaffected (uses `provideTranslateHttpLoader`); library default compiler/parser/handler are unaffected (decorated @Injectable, keep their names). **Fix:** pass an explicit provider object that bypasses isClass — `loader: { provide: TranslateLoader, useClass: TranslateServerLoader }` in app.config.server.ts. Apply the same pattern if a custom Compiler/Parser/Handler class is ever added. Related: [[project_ssr_prerender_backend]], [[project_tacho_ping]].
