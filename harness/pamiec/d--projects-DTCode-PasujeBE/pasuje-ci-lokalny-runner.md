---
name: pasuje-ci-lokalny-runner
description: "CI Pasuje (BE i FE) biegnie na lokalnym runnerze w WSL (label local), bo minuty GitHuba się skończyły; pushować partiami"
metadata:
  node_type: memory
  type: project
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-18T20:15:42.130Z
---

2026-11-18 właściciel: „po chuj tyle prób uruchomienia co push … uruchamiaj to na lokalnym runnerze bo nie mamy już minut”. Każdy push na `main` dawał mail „Run failed”: GitHub nie startował jobów (płatność/limit wydatków).

Stan od 2026-11-18 ~21:20: runnery `DESKTOP-6PSR1N6-wsl` (label `local`) dla `DTCodePL/PasujeBE` i `PasujeFE` w WSL Ubuntu, katalogi `~/actions-runners/pasujebe|pasujefe` (wzór: runnery Zebrani w `~/actions-runners/zebranibe|zebranife`, tarball w `~/actions-runners/cache`), uruchomione jako **usługi użytkownika systemd** (`systemctl --user … actions-runner-pasujebe.service`), bo `sudo` w WSL wymaga hasła. Zmienna repo `CI_RUNNER=local` przełącza `runs-on` w obu `ci.yml` (`gh variable set CI_RUNNER --body github` wraca na maszyny GitHuba).

**Why:** brak minut GitHub Actions; workflowy już miały `concurrency` z `cancel-in-progress` i `paths-ignore` dla dokumentacji.

**How to apply:** nie wracaj na `ubuntu-latest`; pushuj partiami (po fali, nie po każdym scaleniu), żeby nie mnożyć przebiegów. Bez `loginctl enable-linger damian` (wymaga sudo) usługi użytkownika mogą nie wstać po restarcie WSL bez sesji — wtedy `systemctl --user start actions-runner-pasujebe actions-runner-pasujefe`. Powiązane: [[pasuje-prosty-projekt]].
