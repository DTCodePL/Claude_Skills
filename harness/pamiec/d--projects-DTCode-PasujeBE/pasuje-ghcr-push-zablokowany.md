---
name: pasuje-ghcr-push-zablokowany
description: GHCR odrzuca push obrazów pasu.je (od 26.11); deploy.yml BE i FE domyślnie przesyła obraz z lokalnego runnera przez SSH (transport ssh)
metadata:
  node_type: memory
  type: project
  originSessionId: 27e5b39e-4b22-45f6-8b41-cfab487b27ac
  modified: 2026-11-26T08:28:57.422Z
---

2026-11-26 wypychanie obrazów do GHCR padało w obu repo (BE `denied: permission_denied: read_package`, FE 403
z `ghcr.io/token`) — najpewniej limit pakietów organizacji Free przy problemie z płatnością
([[pasuje-ci-lokalny-runner]]). Na prośbę właściciela („użyj lokalnego workera”) `deploy.yml` w obu repo dostał
wejście `transport` (domyślnie `ssh`): obraz z lokalnego runnera idzie `docker save | gzip | ssh | docker load`
z weryfikacją przypiętego odcisku ECDSA hosta; `ghcr` zostaje jako opcja. Pierwsze wdrożenie tą drogą
(PreProd+Prod, Tricount) przeszło 26.11 ok. 09:20.

**Why:** bez rejestru nie ma limitu miejsca pakietów; serwery trzymają obrazy lokalnie.

**How to apply:** wdrażaj jak dotąd `gh workflow run deploy.yml -f environment=PreProd+Prod -f runner=local`
(transport domyślny). Od 26.11 skrypt wdrożenia po udanym starcie usuwa poprzednie obrazy swojej aplikacji
(`docker image prune` ich nie ruszał — mają skróty z GHCR); norbert157 wyczyszczony ręcznie (62 obrazy, 21 → 9 GB).
jan211 (87 %): największe są nieużywane obrazy Qodana (dotnet 8,7 GB, js 2,9 GB) i runnery TachoPing w /opt (aktywne).
