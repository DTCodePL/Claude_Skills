---
name: project_db_backup_system
description: "Automatyczny szyfrowany backup bazy prod (mikr.us) na Google Drive — wdrożony, przetestowany; runbook w repo BE"
metadata: 
  node_type: memory
  type: project
  originSessionId: 761cccf7-1d3f-4c81-ab6c-0c6881c01821
---

Backup bazy `TachoPingBE` (prod na mikr.us, host `norbert157`, kontener `tachoping-mssql`, SQL Server 2022 **Developer** edition) — WDROŻONE i przetestowane 2026-06-16.

Architektura: cron na hoście → `BACKUP DATABASE` (pełny co noc 03:05 UTC + różnicowy co 30 min, tryb SIMPLE) → `docker cp` na host → szyfrowanie **age** (klucz publiczny) → `rclone` na **Google Drive** (`gdrive:TachoPingBackup/{full,diff}`, scope `drive.file`). Rotacja 30 dni pełne / 3 dni różnicowe (lokalnie i na Drive). 3. kopia = folder przypięty „offline" w kliencie Google Drive na PC usera (dysk G:).

GOTCHY (nieoczywiste):
- **Klucz prywatny age jest TYLKO w menedżerze haseł usera, NIE na serwerze** → serwer szyfruje, ale nie odszyfruje; automatyczny restore-test niemożliwy bez ręcznego podania klucza (`tp-restore-test.sh` to drill ręczny).
- Hasło SA nie jest nigdzie zapisane — skrypty czytają je w locie z env kontenera `tachopingbe-api` (`docker inspect ... ConnectionStrings`).
- `sqlcmd` jest w kontenerze bazy (`/opt/mssql-tools18/bin/sqlcmd`); obraz mssql 2022 NIE ma narzędzi do pobrania osobno (MCR rate-limit) — używamy tego z kontenera przez `docker exec`.
- Odporność na restart: `cron`+`docker` enabled, oba kontenery `restart=unless-stopped` (mssql dostał to dopiero teraz — wcześniej stawiany ręcznie mógł nie mieć).

Pliki w repo BE: `ops/backup/tp-backup.sh`, `ops/backup/tp-restore-test.sh`, `docs/Backup-Bazy-Runbook.md` (procedury DR warianty A–D) + wpis w `docs/RODO-Transfery-USA.md` (Google jako procesor backupu; konto konsumenckie bez DPA → ryzyko mitygowane szyfrowaniem klienckim). Commit `8ddde5d` na branchu `release/rodo-remediation` (pathspec, [[feedback_partial_commit_pathspec]]).

Otwarte: licencja Developer→prod ([[project_db_backup_system]] vs runbook §6), DPA Google (Workspace?), alert o nieudanym backupie. Uwaga: lokalna baza dev to inna instancja ([[project_mcp_db_is_local_not_live]]).
