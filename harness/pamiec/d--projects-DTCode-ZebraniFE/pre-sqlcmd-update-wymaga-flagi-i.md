---
name: pre-sqlcmd-update-wymaga-flagi-i
description: UPDATE przez sqlcmd w kontenerze projectx-mssql na PRE pada Msg 1934 (QUOTED_IDENTIFIER) bez flagi -I — tabele mają indeksy filtrowane
metadata:
  node_type: memory
  type: reference
  originSessionId: c0dc536e-9241-4687-843d-3e6f9a9f5e86
  modified: 2026-10-15T08:36:11.653Z
---

Zapis do bazy PRE (`mcp__mikrus__exec`, srv `jan211`, `docker exec projectx-mssql … /opt/mssql-tools/bin/sqlcmd …`) wymaga flagi **`-I`** (QUOTED_IDENTIFIER ON). Bez niej `UPDATE` na `Programs` / `Subscriptions` kończy się `Msg 1934 … SET options have incorrect settings: 'QUOTED_IDENTIFIER'`, bo tabele mają indeksy filtrowane. `SELECT` przechodzi i bez niej, więc pułapka wychodzi dopiero przy zapisie. Zmierzone 2026-10-15 przy PBI #2694, w transakcji, która się wycofała.

**Why:** sqlcmd domyślnie ustawia QUOTED_IDENTIFIER OFF, a SQL Server wymaga ON przy modyfikacji tabeli z indeksem filtrowanym.

**How to apply:** do każdego polecenia sqlcmd na PRE dodawaj `-I` (razem z `-b`, żeby błąd dał niezerowy kod wyjścia). Po nieudanym zapisie sprawdź `@@TRANCOUNT`/`sys.dm_tran_active_transactions` i ponownie odczytaj wartości, zanim spróbujesz jeszcze raz. Hasło SA tylko przez zmienną kontenera (`${MSSQL_SA_PASSWORD:-$SA_PASSWORD}`), nigdy wypisane.
