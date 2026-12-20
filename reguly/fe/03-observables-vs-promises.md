## FE · Observables vs Promises

- **Always prefer `Observable` over `Promise`.** Never use `async`/`await` or `Promise` in Angular services or components — use RxJS.
- Convert Promise-based APIs to Observable via `from()`. Use `forkJoin()` over `Promise.all()`, `switchMap()` over `.then()`, `finalize()` over `.finally()`.
- Only acceptable Promise uses: `bootstrapApplication().catch()` in `main.ts`; `import(...).then(m => m.X)` in lazy routes; SSR handler code in `server.ts`; `firstValueFrom()` / `lastValueFrom()` when a framework API needs a single scalar (e.g. `provideAppInitializer`). A callback passed to a Signal Forms API that requires a `Promise` (e.g. `submit()` or `submission.action`) may return a `Promise`; outside that boundary, `Observable` remains mandatory.
