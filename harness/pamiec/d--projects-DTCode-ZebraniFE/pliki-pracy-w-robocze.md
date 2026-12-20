---
name: pliki-pracy-w-robocze
description: "Pliki pracy poza scratchpadem tylko w D:\\projects\\DTCode\\_robocze\\<nr>-<rodzaj>\\, nigdy nowy folder w korzeniu DTCode; sprzątanie przy domknięciu + hook 14 dni"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 951a5c23-fe71-4bca-b9d5-4ee7c868a7a9
  modified: 2026-12-20T17:46:00.835Z
---

Lokalizacja plików pracy, sprzątanie przy domknięciu i hook 14 dni z `.zachowaj` — skill `external-workers` („Gdzie kłaść pliki dla workera”). **Nigdy nowy folder w korzeniu `D:\projects\DTCode`**; pliki idą do `D:\projects\DTCode\_robocze\<numer>-<rodzaj>\`.

Dodatkowo:
- narzędzia wielokrotnego użytku (nie pliki zadania) leżą w `D:\projects\DTCode\_narzedzia\` — hook sprzątający ich nie dotyka (np. `stripe-e2e-zebrani`, [[zebrani-stripe-konto-testowe]]);
- zanim usuniesz katalog `_robocze\<numer>-*`, sprawdź, czy nie ma w nim narzędzia, którego nie ma nigdzie indziej (lekcja `verify_normalized.py` z 2026-10-19; wtedy przenieś do `_narzedzia` albo do `Claude_Skills`);
- dziennik hooka sprzątającego: `~/.claude/limity/sprzatanie-robocze.jsonl`.

**Why:** 2026-10-19 Damian: „zrobił się straszny śmietnik… masa zbędnych folderów, które nie są usuwane po pracy”; workerzy nie mogą sprzątać (`dtcode-guard` blokuje `rm -r`), więc sprzątanie to krok architekta przy domknięciu.

**How to apply:** pliki pośrednie zadania domyślnie w scratchpadzie sesji; do `_robocze\<numer>-<rodzaj>\` (np. `2715-qasphere`) tylko to, co worker ma otworzyć sam, i to, co musi przeżyć sesję; po odbiorze usuń `_robocze\<numer>-*` (przerwane sprząta hook po 14 dniach bez zmian; plik `.zachowaj` w korzeniu folderu go wyłącza). Powiązane: [[qas-verify-falszywe-roznice-po-bloku-kodu]].
