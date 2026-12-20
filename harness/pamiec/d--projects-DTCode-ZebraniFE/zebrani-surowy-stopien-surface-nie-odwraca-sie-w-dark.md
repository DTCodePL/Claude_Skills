---
name: zebrani-surowy-stopien-surface-nie-odwraca-sie-w-dark
description: "`--p-surface-N` to stopień rampy (Cream N / Ink N), nie rola powierzchni — w Dark `surface-100` = Ink 100 = JASNE tło pod białym tekstem; tło elementu bierz z `--p-content-*`"
metadata: 
  node_type: memory
  type: project
  originSessionId: 9f0e248c-6bf5-46ef-84d3-82ec7f66ea22
  modified: 2026-09-20T12:07:00.563Z
---

Skala `surface.*` w `theme/semantic-colors.ts` mapuje `N` na `light-dark(Cream N, Ink N)` — obie
rampy idą 50 = najjaśniejszy → 950 = najciemniejszy i **nie odwracają się w Dark**. Komponent, który
wpisze `background-color: var(--p-surface-100)` „bo to token”, dostaje w Dark Ink 100 (jasnoszary)
pod `--p-text-color` = Cream 50 → ~1,1:1. Tak wyglądały chipy drabiny poziomów na karcie klienta
(`level-ladder.scss`, defekt 2026-09-20), a komentarz w pliku twierdził, że token „przełącza się sam”.

**Why:** rolę powierzchni niosą tokeny `content.*` (`--p-content-background` Cream 100 / Ink 900,
`--p-content-raised-background` Cream 50 / Ink 800, `--p-content-chrome-background` Cream 300 / Ink 950,
`--p-content-hover-background`, `--zeb-border`). Element „wpuszczony” na karcie = `content.background`
(o krok ciemniej od karty w obu motywach) — wzorzec ze specu karuzeli poziomów 2026-08-11.

**How to apply:** `grep "var(--p-surface-[0-9]" src/app --include=*.scss` poza `theme/` i `/design`
to lista podejrzanych; jedyne legalne użycia to skrajne `surface-0`/`surface-950` jako celowa biel/czerń
(np. nakładka kamery skanera). `card-history.scss` (kropka `surface-400`) niesie ten sam wzorzec —
widoczna, ale semantycznie to `--zeb-border`. Zrzut w Dark przez przełącznik, nie klasę:
[[theme-dark-test-przez-przelacznik]]. Patrz też [[zebrani-surface-tokens-light-inversion]].
