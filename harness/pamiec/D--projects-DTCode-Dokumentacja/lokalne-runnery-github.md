---
name: lokalne-runnery-github
description: How DTCodePL repos run GitHub Actions on self-hosted runners in WSL instead of paid GitHub minutes (CI_RUNNER=local)
metadata:
  node_type: memory
  type: reference
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-12-09T10:09:33.003Z
---

DTCodePL runs Actions on self-hosted runners in WSL Ubuntu, because the org's GitHub minutes run out (owner, 2026-11-24: "skończyły nam się minuty w gh").

- One runner per repo in `~/actions-runners/<repo-lowercase>`, registered at repo level with name `DESKTOP-6PSR1N6-wsl` and label `local`; tarball cached in `~/actions-runners/cache/`.
- Newer runners (DTCodeFE, PasujeFE/BE, MPLRTFE/BE) are systemd **user** units `~/.config/systemd/user/actions-runner-<repo>.service` (`ExecStart=…/bin/runsvc.sh`, `Restart=always`) — no sudo needed (sudo asks for a password). ZebraniFE/BE use older system units via `svc.sh`.
- ExecStart must be `bin/runsvc.sh`, not `run.sh`: only runsvc.sh exports PATH from the runner's `.path`. Without it the job's service-container pull fails with `docker-credential-desktop.exe: executable file not found` (`~/.docker/config.json` has `credsStore: desktop.exe`). Fixed 2026-11-24 for all five user units.
- The units have `KillMode=process`, so `systemctl --user restart` leaves the old `Runner.Listener` (with its old environment) running and taking jobs. After changing a unit: stop it, `kill $(pgrep -f "actions-runners/<name>/(bin|externals)/")`, then start. From `wsl.exe … bash -lc '…'` never match runner processes with `pgrep -f` on a literal path — the pattern also matches the bash command line itself (kill kills the script, counts and `/proc/<pid>/environ` lie); use `ps -eo pid,args | grep "[/]actions-runners/<name>/bin/Runner.Listener"`.
- BE runners need `DOTNET_INSTALL_DIR=/home/damian/.dotnet-ci` in `~/actions-runners/<name>/.env` (setup-dotnet otherwise tries `/usr/share/dotnet` → `mkdir: Permission denied`); the runner applies `.env` to jobs, not to its own process env.
- WSL stays up through the Windows scheduled task "GitHub Actions runners (WSL Ubuntu)" (`wsl.exe -d Ubuntu --exec sleep infinity`).
- Workflows pick the runner by the repo variable `CI_RUNNER=local` (`runs-on` expression copied from Zebrani); forks' PRs still go to `ubuntu-latest`.
- All runners share one WSL user, so jobs of different repos share `~/.docker/config.json` and the Docker daemon. On 2026-12-09 the MPLRT FE and BE deploys started 2 s apart, the FE `docker/login-action` overwrote the BE ghcr token, and the BE push failed with `denied: permission_denied: read_package`. Fixed the same day in MPLRT `deploy-preprod.yml` (FE 0616088, BE faa410c): each job sets `DOCKER_CONFIG=$RUNNER_TEMP/docker-config` with a symlink to `~/.docker/cli-plugins`. Without that symlink `docker buildx` is missing, because `/usr/local/lib/docker/cli-plugins/docker-buildx` points into Docker Desktop's `/mnt/wsl/...`. The SSH script logs in on the server with a `mktemp -d` DOCKER_CONFIG. Concurrent FE+BE deploys then passed (10:01). Other repos (Zebrani, Pasuje, DTCode) still share the config: do not deploy them in parallel until they get the same step.
- Registration token: `gh api -X POST repos/DTCodePL/<repo>/actions/runners/registration-token --jq .token`, piped to `config.sh --unattended` on stdin, never printed.

Related: [[mplrt-projekt]]
