---
name: spec-tez-jedna-deklaracja-na-plik
description: "Reguła „jedna deklaracja na plik” w ZebraniFE obejmuje też speci — pomocnicze funkcje, let i interfejsy wewnątrz describe; „praktyka repo” nie jest powodem do odrzucenia"
metadata:
  node_type: memory
  type: feedback
  originSessionId: ef2a9659-15a9-4e83-9745-f3ab0ef8ce6d
  modified: 2026-11-03T12:00:00.000Z
---

Bramka końcowa Sol `max` (Bug #2445, 2026-10-26) zgłosiła P2: nowe speci miały na poziomie modułu funkcje
pomocnicze, `let` i interfejs. To samo znalezisko odrzuciłem wcześniej w recenzji fali „praktyką repo”
(setki speców z lokalnymi helperami, wzorzec skopiowany z sąsiedniego pliku) — i musiałem to odwrócić
refaktorem po fakcie.

**Why:** reguła FE w `.claude/CLAUDE.md` nie wyłącza speców i wprost ostrzega, że łamie się ją kopiowaniem
sąsiedniego pliku; nieeksportowana funkcja na poziomie modułu to nadal naruszenie. Lint (`max-classes-per-file`)
łapie tylko klasy, więc zielony lint niczego nie dowodzi.

**How to apply:** brief testera FE każe trzymać stałe, `let`, funkcje pomocnicze i typy WEWNĄTRZ najwyższego
`describe` (wzorzec: `src/app/core/auth/account-logout.spec.ts`); na poziomie modułu tylko importy i `describe`.
Znaleziska tej reguły w specach przyjmuj, nie odrzucaj praktyką repo.

**Gdy helpery nie mieszczą się w `describe`** (Bug #2331, 2026-11-03): `sonarjs/max-lines-per-function` (200)
liczy CAŁY zakres funkcji razem z zagnieżdżonymi (`eslint-plugin-sonarjs/cjs/S138/rule.js`), więc helpery + kilka
testów w jednym `describe` łatwo przekracza próg, a worker sam wyciąga je wtedy na poziom modułu. Rozwiązanie:
jedna klasa harness w `<feature>/testing/<nazwa>-harness.ts` (wzorzec `ProgramPurchaseFlowHarness`, statyczna
fabryka + `tearDown()` w `afterEach`). Plik w `testing/` poza `core/testing` wchodzi do `tsconfig.app.json` —
sprawdź `tsc -p tsconfig.app.json` / build. W briefie testów z góry: „ponad ~150 linii helperów → harness”.
Powiązane: [[angular-primeng-testy-indeks]].
