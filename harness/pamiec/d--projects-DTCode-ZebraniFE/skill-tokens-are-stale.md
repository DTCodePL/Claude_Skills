---
name: skill-tokens-are-stale
description: tokens/semantic.css w skillu zebrani-design to nieaktualny zrzut — źródłem prawdy o kolorach jest src/app/theme w repozytorium
metadata: 
  node_type: memory
  type: reference
  originSessionId: b3d00754-daff-496a-9afc-2a22018d9f66
  modified: 2026-08-02T13:17:58.463Z
---

Pliki `tokens/*.css` w skillu `zebrani-design` (`C:\Users\Damian\.claude\skills\zebrani-design`) to **zrzut sprzed rozwoju repozytorium**, nie żywe źródło. Realnym źródłem prawdy o kolorach i tokenach jest `d:\projects\DTCode\ZebraniFE\src\app\theme\` — `palette.ts`, `semantic-colors.ts`, `component-tokens.ts`, `extended-tokens.ts`, `foundations.scss`.

Konkretne rozjazdy stwierdzone 2026-08-02: skill podaje `--p-form-field-focus-border-color: var(--p-primary-color)` (Wasabi, 1,46:1), a kod ma Jade 500/300 z komentarzem cytującym próg 3:1. Skill podaje `--p-form-field-border-color:#CFBFA3` (Cream 400, 1,78:1), a kod ma Cream 600 / Ink 400 z wyliczonym uzasadnieniem. Kod ma też `zebraniExtendedTokens.accentTextColor` i pełne `component-tokens.ts`, których w skillu nie ma wcale.

**Why:** Oparłem się na skillu i zaraportowałem Damianowi dwa nieistniejące naruszenia WCAG jako realne wady działającej aplikacji. Musiałem się wycofać. Skill jest dobry na reguły marki, zasady i inwentarz komponentów — ale nie na wartości tokenów.

**How to apply:** Zanim postawisz jakąkolwiek tezę o kolorach, kontraście albo tokenach w aplikacji — przeczytaj `src/app/theme/` i policz kontrast z `palette.ts`, zamiast cytować skill. Skilla używaj do reguł („Wasabi jest tłem, nie tekstem", „biel na Wasabi zakazana"), nie do liczb. Powiązane: [[zebrani-figma-file-layout]].
