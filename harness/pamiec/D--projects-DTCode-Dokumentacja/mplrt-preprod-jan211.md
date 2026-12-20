---
name: mplrt-preprod-jan211
description: "MPLRT preprod stoi na jan211 (srv37), dostęp przez MCP Mikrusa (exec, docker); baza projectx-mssql też tam"
metadata:
  node_type: memory
  type: reference
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-12-12T14:16:37.824Z
---

Preprod MPLRT działa na VPS **jan211** (maszyna srv37.mikr.us, 135.181.138.249), do którego jest dostęp przez MCP Mikrusa (`mcp__mikrus__exec`, `srv: jan211`).
- Kontenery `mplrtfe-preprod` (port 40011) i `mplrtbe-preprod` (port 40012), obok inne projekty DTCode; SQL Server w kontenerze `projectx-mssql` (port 40117).
- Domeny `pre.mplrt.eu`, `api.pre.mplrt.eu` i `mplrt.eu` nie wskazują na srv37, tylko na zewnętrzne proxy; aplikację sprawdzisz z pominięciem domeny przez `http://srv37.mikr.us:40011` i `:40012`.
- FE preprodu przyjmuje tylko nagłówek `Host: pre.mplrt.eu` (angular.json `allowedHosts`); z pominięciem domeny `curl -H "Host: pre.mplrt.eu" http://srv37.mikr.us:40011/...`, publiczne API pod `/api/public/...`. Przeglądarka tak nie wejdzie.
- Baza preprodu: `MPLRT` w `projectx-mssql`, konto `mplrt_preprod`; `sqlcmd` w `/opt/mssql-tools/bin/sqlcmd` (z `-C`). Hasło bierz w tym samym poleceniu z `ConnectionStrings__DefaultConnection` kontenera `mplrtbe-preprod` do `SQLCMDPASSWORD` i przekazuj `docker exec -e SQLCMDPASSWORD`, nigdy na wyjście. Zapis tylko za zgodą Damiana.
- Tymczasowe domeny preprodu (03.12.2026, darmowe subdomeny Mikrusa z HTTPS na froncie): FE `https://mplrtpre.tojest.dev` (port 40011), BE `https://mplrtapi.tojest.dev` (40012). FE akceptuje je przez `NG_ALLOWED_HOSTS` w `deploy-preprod.yml` (z adresem IPv6 serwera, bo sonda Mikrusa wysyła go jako Host), BE przez `Cors__AllowedOrigins`. Po odblokowaniu `mplrt.eu` do usunięcia z workflowów i panelu domen.
- Wdrożenie preprodu BE (`deploy-preprod.yml`, „Build & Deploy (BE) — pre-prod”) i FE („Build & Deploy (FE) — pre-prod”, sprawdzone 12.12.2026) jest wyłącznie ręczne (`workflow_dispatch`, `gh workflow run deploy-preprod.yml --ref main -f runner=github` w danym repo): push na `main` uruchamia tylko CI, nie wdraża. W planie nie pisz „push wdraża PRE”, tylko osobny krok wdrożenia z decyzją Damiana (stan 09.12.2026, Bug #3350). Wdrożoną wersję sprawdzisz przez `docker inspect mplrtbe-preprod` (czas startu) i listę przebiegów `gh run list --workflow deploy-preprod.yml`; obraz nie ma etykiety commita.
- 03.12.2026 domena `mplrt.eu` była zawieszona przez rejestratora (serwery nazw `ns1/ns2.emailverification.info`, strona „Contact Verification Suspension Page”), bo właściciel nie potwierdził e-maila rejestranta; kontenery działały.

**Why:** Damian poprawił mnie, gdy napisałem, że nie mam dostępu do serwera preprodu („Przecież masz mcp mikrusa połączone z kontem gdzie jest ten serwer jan211”).
**How to apply:** przy awarii preprodu albo potrzebie danych na bazie preprodu najpierw sprawdź jan211 przez MCP Mikrusa; sekretów kontenerów nie wypisuj (patrz [[nazwy-zmiennych-kontenera]]).
