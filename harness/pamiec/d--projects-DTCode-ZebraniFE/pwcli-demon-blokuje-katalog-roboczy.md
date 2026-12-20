---
name: pwcli-demon-blokuje-katalog-roboczy
description: "Sesja Playwright CLI (pwcli -s=<nazwa>) zostawia demona z katalogiem roboczym w _robocze — Remove-Item kończy się „used by another process”, dopóki nie wykonasz pwcli -s=<nazwa> close"
metadata:
  type: reference
---

Zmierzone 2026-12-20 przy domknięciu pakietu 2427: pusty `_robocze\2427-przegladarka` nie dał się usunąć („The process cannot access the file … because it is being used by another process”), choć żaden proces nie miał tej ścieżki w wierszu poleceń. Trzymał go demon `playwright-core\lib\entry\cliDaemon.js arch-p` (node.exe + headless Chrome) z sesji architekta sprzed kilku godzin. Demon żyje do `close` i ma katalog roboczy tam, skąd uruchomiono pierwsze `pwcli`.

**Jak rozpoznać:** `Get-CimInstance Win32_Process` → `node.exe` z `cliDaemon.js <nazwa sesji>` w wierszu poleceń.

**Jak zamknąć:** z dowolnego katalogu `pwcli -s=<nazwa> close` (komunikat „Browser '<nazwa>' closed”; exit 1 przy tym jest normalny). Potem `Remove-Item` działa. Nie zabijaj procesu, jeśli sesja jest cudza (inny worker może jej jeszcze używać).

**Na przyszłość:** każdy scenariusz i brief z `pwcli` kończy się `close` — także sesja architekta po dowodzie BEFORE/AFTER; przed sprzątaniem `_robocze` sprawdź demony `cliDaemon.js`.

Powiązane: [[pwcli-ciasteczka-i-restart-przegladarki]], [[playwright-cli-pomiar]], [[pliki-pracy-w-robocze]].
