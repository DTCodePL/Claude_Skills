---
name: project_prod_ram_page_cache_and_sql_cap
description: "Prod „90% RAM\" na Mikrusie to page cache (fałszywy alarm); SQL capnięty na 2048MB; miarą jest available nie total-free"
metadata: 
  node_type: memory
  type: project
  originSessionId: 8c8e95f6-ae6b-4907-9569-9d783dc0528b
---

Prod TachoPing = VPS Mikrus **norbert157** (`norbert157.mikrus.xyz`, SSH port **10157**, kontener **LXC**, 4096 MB, **Swap: 0**). Trzy kontenery Docker: `tachoping-mssql` (mssql/server:2022), `tachopingbe-api` (.NET), `tachoPingFE` (node SSR). Porty na hoście: FE 40456→4000, BE 40457→8080.

**GOTCHA — wykres RAM „~90%" to fałszywy alarm.** Panel Mikrusa liczy zużycie jako `total − free`, wliczając **buff/cache** (zwalnialny cache dysku Linuksa). Realne zużycie stacku ~1,3 GB / 4 GB; `available` ~2,8-3,1 GB. Nic nie przecieka (kontenery stoją tygodniami ze stabilnym RSS). **Miarą zdrowia jest `MemAvailable` z `free -m`, NIE wykres w panelu.** Wykres dalej będzie pokazywał 90-99% bo Linux zawsze zapełnia wolny RAM cache'em — to normalne.

Realni konsumenci: MSSQL ~1 GB (największy, normalny), .NET BE ~160 MB, Node FE ~50 MB, dockerd/containerd ~108 MB.

**Zmiana wykonana 2026-07-08:** SQL Server nie miał limitu pamięci — na LXC widział 4 GB hosta i mógł urosnąć do ~80% (~3,2 GB) → ryzyko OOM na współdzielonym pudełku bez swap. Ustawiono `memorylimitmb = 2048` w `/var/opt/mssql/mssql.conf` (`docker exec tachoping-mssql /opt/mssql/bin/mssql-conf set memory.memorylimitmb 2048` + `docker restart tachoping-mssql`). Po restarcie Hangfire w BE sam recoveruje z Faulted state (~20 s). To zabezpieczenie przed OOM, nie zmienia wydajności przy obecnym ruchu.

Deploy: `TachoPingBE/.github/workflows/deploy-mikrus.yml`. Powiązane: [[project_dev_ports_shared_with_ustawozerca]], [[project_recurring_billing_hangfire]].
