---
name: project_sonarcloud_triage
description: SonarCloud (org dtcodepl) — dostęp przez REST API + decyzje triage false-positive dla FE/BE
metadata: 
  node_type: memory
  type: project
  originSessionId: 5528372a-0aa0-40bd-8e00-8c61df5adc52
---

SonarCloud org `dtcodepl`, projekty `DTCodePL_TachoPingFE` / `DTCodePL_TachoPingBE`.
Config skanu: FE `sonar-project.properties`, BE inline w `.github/workflows/sonarcloud.yml`
(`dotnet sonarscanner begin /d:...`). **Oba skanują tylko push na `master`** → zmiany w configu
działają dopiero po re-scanie na master, nie na branchu release/*.

Dostęp bez MCP (brak serwera MCP od Sonara): REST API z Basic auth (user token jako login, puste hasło).
- Raport: `GET /api/issues/search?componentKeys=<key>&statuses=OPEN,CONFIRMED,REOPENED&facets=rules,severities,types&additionalFields=rules`
- Oznaczanie FP: `POST /api/issues/bulk_change` (`issues=<keys,>`, `do_transition=falsepositive`, `comment=...`) — token musi mieć **Administer Issues** (mieliśmy).

Triage 2026-06-15 (raport 479: FE 334 + BE 145):
- **BE ≈100% FP** → wykluczone `sonar.exclusions=**/EmailTemplates/**,**/Scripts/**`:
  `Web:S1827`/`S5257`/`S6819` w `EmailTemplates/*.html` (tabele-do-layoutu i atrybuty prezentacyjne
  są WYMAGANE w HTML e-mail / Outlook), `plsql:S1192` (13 critical) w `Scripts/*.sql`
  (migracje niemodyfikowalne, seedy dev).
- **FE — oznaczone FP (50) + reguła wyłączona (16):**
  `tssecurity:S5144`/`S5146` (proxy host stały z env, Location z zaufanego BE),
  `Web:MouseEventWithoutKeyboardEquivalentCheck`×25 (aria-hidden dekoracyjne backdropy sheetów),
  `css:S4666`×21 (celowe sekcje „Animation assignments"), `typescript:S3735`×2 (`void this.router.navigate(...)` fire-and-forget);
  `typescript:S7764` window→globalThis ignorowane w configu (idiomatyczne w Angular+SSR, np. SSR-guard `typeof window === 'undefined'`).
- **REALNE do naprawy później (NIE FP):** `tssecurity:S6109` (hardening: filtr nagłówków odpowiedzi w `src/server.ts`, zamyka też S5146),
  `typescript:S2871`×6 (sort stringów → `localeCompare(b,'pl')`), `S3923`, `S5850`, `Web:InputWithoutLabelCheck`×3 (aria-label na ukrytym inpucie datepickera),
  `typescript:S7773`×72 (`Number.parseInt/parseFloat`; UWAGA `isNaN`→`Number.isNaN` zmienia semantykę) + drobne quality,
  `Web:S6819`×94 (role="main"→`<main>` itd. — duży churn, ryzyko selektorów CSS).

WYKONANE (2026-06-15, branch release/day-0-patch, pushed): BE eacab9c (exclusions); FE 8ae8db7..67587f9 =
S6109 hardening server.ts (nagłówki pojedynczo nie cały obiekt) + S2871 sort→localeCompare('pl') + S3923 +
S5850 + S7773 ×72 (Number.parseInt/isNaN, perl sweep z negative-lookbehind) + S7926 viewport + S6353 ×15 (`\d`) +
S7723 ×3 (new Array) + S3863 ×14 (merge imports) + S7759/S7781/S7762; 55 FP oznaczonych. Weryfikacja `tsc --noEmit -p tsconfig.app.json`
(pełny `ng build` PADA w tym env na inline'owaniu Google Fonts — błąd cert, NIE kodowy → używaj tsc / dev build).

GOTCHA S6819 (prefer tag over ARIA, ×94) — PORZUCONE świadomie, NIE rób hurtem: role są niejednorodne i część konwersji
psuje appkę — `role="dialog"` na własnych sheetach/modalach → `<dialog>` ma inne API (showModal) = regresja; `role="status"`→`<output>`
zmienia display na inline (layout); `role="list"` z dziećmi-`<button>` wymaga `<li>`. Bezpieczne tylko blokowe: role="main"→<main>, region→<section>.
GOTCHA S4325 (×8) — też ma FP: w driver-pin `companyGUID!`/`vehicleGUID!` (string|null) BYŁY potrzebne (tsc), oznaczone FP. Sprawdzaj tsc przed usuwaniem `!`.

Artefakt `sonarcloud-report.md` (untracked, generowany z API) — do usunięcia po zakończeniu napraw.
