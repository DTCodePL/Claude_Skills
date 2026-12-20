---
name: node26-localstorage-pusty-w-vitest
description: Pod Node 26 goły localStorage (i window.localStorage) jest w specach Vitest undefined; ngx-webstorage po cichu działa wtedy w pamięci procesu
metadata:
  node_type: memory
  type: reference
  originSessionId: a106fe70-8987-41fb-968d-a0ae6c92d8ee
  modified: 2026-09-26T12:45:10.976Z
---

W ZebraniFE (Node 26, Vitest + jsdom przez `@angular/build:unit-test`) **`localStorage`, `window.localStorage` i `TestBed.inject(LOCAL_STORAGE)` są w specach `undefined`**. Node 26 ma własny akcesor Web Storage na `globalThis` (aktywny tylko z `--localstorage-file`, inaczej `undefined` + ExperimentalWarning), Vitest go nie nadpisuje, a w tym środowisku `window === globalThis`. Zmierzone 2026-09-26 przy Bug #2349: spec z `localStorage.clear()` padał `Cannot read properties of undefined (reading 'clear')` we wszystkich testach.

`LocalStorageService` mimo to „działa”, bo ngx-webstorage przechodzi wtedy na pamięć w procesie — więc kod czytający storage **wprost** (np. skrypt startowy motywu w `index.html`) i ngx-webstorage widzą w teście **dwie różne pamięci**.

**Why:** zielony test z `LocalStorageService` nie dowodzi, że klucz/format zgadzają się z czymś, co czyta surowy `localStorage`; a surowy `localStorage` w specu wysadza cały plik z mylącym komunikatem.

**How to apply:** w specach czyść storage wyłącznie `TestBed.inject(LocalStorageService).clear()`. Gdy test musi połączyć ngx-webstorage z surowym odczytem: atrapa `Storage` na `Map` podana naraz jako `{ provide: LOCAL_STORAGE, useValue: atrapa }` i `vi.stubGlobal('localStorage', atrapa)`, plus **`StrategyIndex.clear()` w `beforeEach`** — ngx-webstorage trzyma wybraną strategię w statycznym rejestrze i bez resetu kolejne testy piszą do atrapy z pierwszego testu. Wzór: `src/app/core/theme/theme-boot-script.spec.ts` (test-most „ngx-webstorage i skrypt widzą tę samą pamięć przeglądarki”). Powiązane: [[ngx-webstorage-obniza-klucze]], [[afternextrender-w-testbed-ignoruje-platform-id]].
