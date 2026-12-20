## FE · Finishing Every Implementation

> **Parallel waves:** an implementer working in a parallel wave does **not** run the repo-wide steps below — `lint:fix`, `format` and `build` rewrite files owned by other implementers in the same working tree. It checks only its own files (see **Working Mode — Executor Contract › Own files, quiet checks** and **FE · Executor Checks**). The architect runs the full list once per wave.

After completing any frontend task, you MUST always:

1. Run `npm run lint:fix` and fix any remaining lint errors manually.
2. Run `npm run format`.
3. Re-run `npm run lint` until it reports **zero** errors.
4. Run `npm test` — AXE specs are part of it, but it does **not** prove `color-contrast` in jsdom (see FE · Accessibility).
5. Verify: all i18n keys exist in every locale file; no hardcoded colors; no `@deprecated` usage.
