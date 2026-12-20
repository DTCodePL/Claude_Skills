---
name: muse-windows-pusty-raport-konsoli
description: Muse na hoście windows bywa zakończony „done” z pustym raportem w konsoli wrappera — raport jest w session.jsonl
metadata:
  node_type: memory
  type: reference
  originSessionId: aa079694-0d47-4cb0-b61e-85677ce7b465
  modified: 2026-11-12T22:05:48.596Z
---

Muse (`-MuseHost windows`, Spark 1.3) potrafi skończyć przebieg `status=done`, exit 0, a wrapper pokazuje tylko `--- raport workera (strumien, 2 linii) ---` bez treści. Zdarzyło się 2× pod rząd 2026-11-12 (PBI #2368, D1-K2): raz po zatrzymaniu klauzulą STOP (0 zmian), raz po normalnej pracy (2 pliki zmienione). Log `worker-status\logs\<id>.log` też jest pusty.

**Jak odzyskać raport:** `C:\Users\Damian\.local\share\muse\sessions\RRRR\MM\DD\<workerSessionId>\session.jsonl` (id z rekordu `worker-status\<id>.json` albo z linii `worker=` wrappera). Raport to OSTATNIE zdarzenie `payload.event.kind == "assistant_message_committed"` z `phase != "commentary"` — pole `text` (Python: `json.loads` linia po linii, wypis z `sys.stdout.reconfigure(encoding='utf-8')`, bo konsola cp1250 pada na „→”; skrypt pisz narzędziem Write, nie heredociem Git Bash — ten zjada `\\` w wyrażeniach regularnych). Gdy treść zbędna — sprawdź po prostu diff repo.

Powtórka 2026-11-12 wieczorem: A-SCSS-R i FE-W-K2 (oba Spark `max` write, praca wykonana, raport tylko w session.jsonl) — czyli to reguła na tym hoście, nie przypadek.

**Nie zakładaj, że pusty raport = brak pracy ani że = porażka.** Najpierw lista „zmiany w repo w trakcie przebiegu”, potem session.jsonl. Powiązane: [[workerzy-indeks]].
