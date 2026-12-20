---
name: ci-fe-wierne-odtworzenie-docker
description: Zapasowy runner GitHuba CI FE (CI_RUNNER=github, ubuntu-latest) ma 2 vCPU → JEDEN worker Vitesta ze stertą ~2,1 GB; wierne odtworzenie = docker node:26 z --cpuset-cpus na 2 rdzenie i --memory 8g. Domyślny runner to WSL tego PC (local)
metadata:
  type: reference
---

Job „Lint · Format · Testy · Build” w ZebraniFE wybiera runnera wg zmiennej repozytorium `CI_RUNNER` (`ci.yml`, linie 38–45). Stan 2026-12-20: `CI_RUNNER=local`, więc **domyślnie** biegnie na self-hosted runnerze WSL tego PC (od 2026-11-16, [[ci-self-hosted-runner-wsl]]); jego liczby (rdzenie, workery, sterta) nie są tu zmierzone. Poniższe liczby i receptura dotyczą **tylko zapasowego runnera GitHuba** (`CI_RUNNER=github`; na GitHubie biegną też PR z forków) — `ubuntu-latest` prywatnego repo: 2 vCPU, ~8 GB → Vitest `availableParallelism-1` = **1 worker**, domyślny limit sterty V8 2144 MB, timeout joba 20 min (zielony 2026-10-23: testy 7 min, job ~10 min). Dowód 1 workera: suma czasów plików ≈ czas ścienny.

Wierne odtworzenie (2026-11-02): `tar` z `git archive`, potem `MSYS_NO_PATHCONV=1 docker run --rm --cpuset-cpus 4-5 --memory 8g --memory-swap 8g -v <katalog>:/in node:26.13.0 bash /in/skrypt.sh`, w skrypcie `npm ci`, skopiowany `src/environments/build-metadata.generated.ts`, `CI=true GITHUB_ACTIONS=true npx ng test --no-watch`. Sonda sterty: plik setup z `afterAll` → `gc()` + `process.memoryUsage().heapUsed` do pliku, `--runner-config` z `execArgv: ['--expose-gc']` (i `maxWorkers: 1` lokalnie). Równoległe przebiegi na rozłącznych `--cpuset-cpus`.

**Why:** Windows z 24 rdzeniami (23 workery, większa sterta) nie odtwarza ani OOM, ani kolejności plików z CI na `ubuntu-latest`. `isolate: true` naprawia wycieki, ale jest 4,2× wolniejsze — przy 1 workerze przekroczyłoby 20 min.
**How to apply:** czerwone CI FE, którego lokalnie nie ma → najpierw ustal, na którym runnerze biegło (`CI_RUNNER`); dla runnera GitHuba stosuj ten przepis. Kontenery `local-runner-*` (TachoPingFE ops) to nie CI FE. Powiązane: [[vitest-isolate-false-wycieki-miedzy-plikami]].
