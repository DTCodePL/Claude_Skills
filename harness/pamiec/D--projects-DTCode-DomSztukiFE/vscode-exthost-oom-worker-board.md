---
name: vscode-exthost-oom-worker-board
description: Komunikat „Claude Code stopped responding in this tab” w VS Code Insiders = OOM hosta rozszerzeń; winny Worker Board ≤0.9.0 czytający całe transkrypty; jak to potwierdzić
metadata:
  node_type: memory
  type: reference
  originSessionId: 9dcd9bcb-6ed0-4dce-8d33-6acfe2eabe03
  modified: 2026-09-25T10:05:27.066Z
---

„Claude Code stopped responding in this tab, usually because the editor restarted its extensions”
(2026-09-24…25, 8 razy) to **crash hosta rozszerzeń z braku pamięci V8**, nie błąd Claude Code ani
routingu. Dowody zbiera się tak:

- `%APPDATA%\Code - Insiders\logs\<sesja>\window1\renderer.log` — `Extension host … terminated
  unexpectedly … Automatically restarting` (kod wyjścia 0 mimo crasha).
- `%APPDATA%\Code - Insiders\Crashpad\reports\*.dmp` w tej samej sekundzie; w zrzucie (ASCII)
  adnotacje `electron.v8-oom.is_heap_oom`, `…lo_space.used`, `Allocation failed - JavaScript heap
  out of memory`. Duże `lo_space` = gigantyczne stringi/tablice.
- Kanał Output „Worker Board”: `Pelne skanowanie trwalo N ms` rosnące przed crashem.

Przyczyna: Worker Board 0.9.0 (`D:\projects\DTCode\WorkerBoard`, nasza wtyczka) — `fs.watch`
rekursywny na `~/.claude/projects` + polling bez blokady równoległych skanów, a każdy skan robi
`readFile` całych transkryptów (sesja architekta urosła do 165 MB). Jeden zimny skan ~942 MB sterty,
limit hosta ~4,2 GB wspólny z Claude Code. Poprawka: 0.9.1 (skan pojedynczy, przyrostowy odczyt,
brak skanów przed pokazaniem panelu).

Instalacja nowego VSIX restartuje host rozszerzeń → przerywa wszystkie rozmowy i fale workerów;
instalować tylko między falami, `install.ps1 -SkipDeploy` (bez flagi instalator nadpisuje
spersonalizowany `external-workers` i `worker-run.ps1` w `~/.claude`).
Doraźnie do czasu instalacji: otworzyć i schować panel Worker Board (dopiero zmiana widoczności
wstrzymuje skany w 0.9.0).
