---
name: ci-self-hosted-runner-wsl
description: CI Zebrani (FE i BE) działa od 2026-11-16 na self-hosted runnerze w WSL Ubuntu na PC właściciela; zmienna repo CI_RUNNER przełącza maszynę
metadata:
  node_type: memory
  type: project
  originSessionId: 04044111-956a-46b7-b329-905ccf167e16
  modified: 2026-12-14T11:38:14.164Z
---

Od 2026-11-16 (PBI #2967) CI obu repozytoriów działa na runnerze `DESKTOP-6PSR1N6-wsl` (label `local`) w WSL Ubuntu na tym PC, a nie na maszynach GitHuba. Właściciel chce **wyłącznie darmowe minuty**: bez płatnego budżetu Actions i bez Azure Pipelines. Organizacja DTCodePL jest na planie Free (2 000 min/mies.).

- Wyzwalacze: push tylko na `main`, PR i ręczne uruchomienie. Push gałęzi `feature/…` nie uruchamia CI. Commity z samymi `*.md`, `docs/` i `.claude/` pomijają `ci.yml`, a kontrolę `AGENTS.md` robi osobny `reguly.yml` (od 2026-12-20; wcześniej `instrukcje.yml`).
- `CI_RUNNER=local` (zmienna repo) kieruje joby na runner. Gdy PC śpi, przebiegi czekają w kolejce. Awaryjnie: `gh variable set CI_RUNNER --body github -R DTCodePL/<repo>`.
- Runner potrzebuje: Dockera `docker.io` w Ubuntu (nie Docker Desktop), limitów inotify 8192 (`/etc/sysctl.d/60-github-runner-inotify.conf`), zadania Harmonogramu „GitHub Actions runners (WSL Ubuntu)” trzymającego WSL przy życiu oraz `DOTNET_INSTALL_DIR` w `.env` runnera BE.
- CI BE od 2026-12-14 (PBI #3625) trwa ok. 9 min (mediana 9,3, maks. 9,9 z 5 przebiegów; wcześniej 24–39 min); CI FE ok. 5 min. Mechanizm: baza-wzorzec budowana DbUp raz na proces, każda klasa dostaje kopię przez RESTORE (`SqlServerTemplateDatabase`, `SqlServerDatabaseFixture`), klasy SQL biegną równolegle. `SqlServerSerialGroup` nie istnieje; pojedynczo biegną tylko `TimingSensitiveSerialGroup` (ok. 74 klasy) oraz grupy Stripe i Sentry — razem 4–5 min. CI ma `ZEBRANI_TEST_ORDER=random` z ziarnem = `run_number` (porażkę odtwarzasz lokalnie tym ziarnem), `--blame-hang-timeout 5m` i artefakt TRX. Zapas do celu 10 min jest mały — gdy CI BE przekroczy 10 min, wróć do PBI #3644 (przegląd grupy Timing). Od 2026-12-12 (PBI #3556) każde repo ma DWA runnery: CI `DESKTOP-6PSR1N6-wsl` (etykieta `local`) i wdrożeń `DESKTOP-6PSR1N6-wsl-deploy` (tylko `local-deploy`, katalogi `~/actions-runners/<repo>-deploy`). Deploy z `runner=local` rusza od razu, równolegle z CI (nie czeka już na CI — sprawdź CI sam). Runnery wdrożeń mają własny `DOCKER_CONFIG` w `.env` i buildx z `/usr/local/libexec/docker/cli-plugins` (oficjalna binarka v0.39.0), bo wspólny `~/.docker` ma `credsStore: desktop.exe`, a systemowy buildx to martwe dowiązanie do Docker Desktop. Runnery innych projektów (DTCode, MPLRT, Pasuje) nadal dzielą `~/.docker` — stąd wyścig logowania do ghcr.io przy równoległych wdrożeniach tam. 14.12 (Bug #3612) CI BE przy ok. 14 800 testach dwa razy przekroczyło `timeout-minutes: 40` (`.github/workflows/ci*.yml`) z 0 niepowodzeniami, kiedy PC obsługiwał równolegle inne sesje — przerwanie limitem to nie czerwone CI; dowodem jest wtedy lokalny `fala-odbior --pelny`, a podniesienie limitu wymaga PBI. `ci.yml` ma `cancel-in-progress`: nowy push na main anuluje trwające CI poprzedniego commita.

**Why:** 1 827 z 2 000 minut zużyte do 16.11, ok. 40% przebiegów to duplikaty tego samego commita.
**How to apply:** CI „queued” bez postępu → sprawdź runner (`gh api repos/DTCodePL/ZebraniFE/actions/runners`) i czy WSL działa, zanim podejrzewasz workflow. Instrukcja: `Dokumentacja/Zebrani/wdrozenie/konfiguracja-reczna.md`, sekcja „GitHub — runner CI na komputerze”. Powiązane: [[be-testy-integracyjne-lokalny-sqlexpress]].
