---
name: vitest-wielka-litera-dysku
description: "Angular ng test (Vitest) na Windows pada w całości \"Vitest failed to find the runner\", gdy cwd ma małą literę dysku (d:\\) — fala-odbior --repo podawaj z D:\\"
metadata:
  node_type: memory
  type: reference
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-12-01T13:53:06.261Z
---

`ng test` / `npm test` w repo Angular (builder `@angular/build:unit-test`, Vitest 4) na Windows kończy wszystkie pliki błędem „Vitest failed to find the runner … angular:test-bed-init”, gdy katalog roboczy procesu ma małą literę dysku (`d:\projects\…`). Z `D:\projects\…` ten sam zestaw przechodzi. Potwierdzone 01.12.2026 w MPLRT_FE (83 pliki): Popen z Pythona z `cwd=d:\…` pada, z `cwd=D:\…` przechodzi; PowerShell normalizuje `Set-Location d:\` do `D:\`, więc tam działa.

Objaw wygląda na rozmiar zestawu (małe podzbiory przechodzą), co myli przy bisekcji. Dawna uwaga w briefach „w Git Bashu ng test nie znajduje runnera” ma to samo źródło (`/d/...`).

**Jak stosować:** `fala-odbior.py --repo D:\projects\DTCode\<repo>` (wielka litera); w briefach wykonawców podawaj ścieżki repo z `D:\`. Narzędzie `fala-odbior` nie normalizuje litery dysku samo (do poprawy w Claude_Skills). Powiązane: [[lokalne-runnery-github]].
