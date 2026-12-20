---
name: vitest-isolate-false-wycieki-miedzy-plikami
description: Testy FE dzielą stertę i okno jsdom (isolate:false) — wycieki ngx-webstorage, mocków i StrategyIndex dawały OOM w CI i obcy język/motyw w cudzych plikach
metadata:
  type: project
---

Builder `@angular/build:unit-test` puszcza Vitesta z `isolate: false`: pliki specyfikacji jednego workera dzielą stertę, cache modułów i okno jsdom. Od 2026-11-02 (PBI #1402) sprząta to `src/app/core/testing/shared-worker-cleanup.ts` (plik setup, `afterEach`). Trzy kanały wycieku, każdy zmierzony:
- ngx-webstorage 22.0.0: `Local/SessionStorageStrategy` dodają `window.addEventListener('storage')` bez zdejmowania → każdy TestBed zostawiał cały graf (895 R3Injector po 20 plikach) → OOM w CI. Rejestr `WindowStorageListenerRegistry` zdejmuje je po teście.
- `@vitest/spy`: historia wywołań wszystkich mocków żyje cały worker; `restoreAllMocks` jej nie czyści, tylko `clearAllMocks`.
- `StrategyIndex` (statyczny, `register()` nie nadpisuje) + **`window.localStorage` jest `undefined` w testach** (Node 26 zasłania jsdom) → `LocalStorageService` = strategia InMemory PIERWSZEGO TestBedu → język/motyw zapisany w jednym pliku widać w następnych (np. Stripe `night`).

**Why:** objawy pojawiają się w CUDZYM pliku i zależą od podziału plików na workery — lokalnie (≈23 workery) inne niż w CI na `ubuntu-latest` (1 worker; stąd OOM z 2026-11-02). Domyślnym runnerem jest od 2026-11-16 WSL tego PC (`CI_RUNNER=local`, [[ci-self-hosted-runner-wsl]]) i liczba workerów na nim nie jest tu zmierzona — liczby „CI = 1 worker” dotyczą zapasowego runnera GitHuba ([[ci-fe-wierne-odtworzenie-docker]]). Tak czy owak „u mnie przechodzi” nic nie znaczy.
**How to apply:** test czerwony tylko w pełnym przebiegu z obcym językiem/motywem/stanem → szukaj stanu globalnego, nie łataj asercji; nie usuwaj `shared-worker-cleanup.ts`; szpieg na metodzie z efektem globalnym (storage, `document`) dostaje `.mockImplementation`. Kolejność-zależność sprawdzaj `sequence.shuffle` przez `--runner-config`. Powiązane: [[vitest-wyciek-timeout-rxjs-w-cudzym-pliku]], [[ci-fe-wierne-odtworzenie-docker]], [[heap-snapshot-efemerony-myla-sciezke]].

**Mock modułu zewnętrznego (2026-12-13, #1726):** `vi.mock('chart.js')` przy `isolate: false` dawał w kolejnych pełnych przebiegach czerwień w RÓŻNYCH plikach (admin-chart, sms-balance-tile) — moduł jest współdzielony przez worker, więc mock jednego pliku przecieka albo nie trafia. Rozwiązanie: fabryka wykresu wstrzykiwana przez DI (token), specy podają atrapę providerem, bez `vi.mock`.
