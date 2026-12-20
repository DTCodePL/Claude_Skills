---
name: python-zapis-lf-windows
description: Python write_text na Windows zamienia LF na CRLF w całym pliku; przy edycji skryptem zapisuj bajty
metadata:
  node_type: memory
  type: feedback
  originSessionId: 0e7596fd-eb5d-4fca-81a8-2adbaaedcd2f
  modified: 2026-12-19T18:18:04.434Z
---

Edycja pliku skryptem Pythona przez `pathlib.read_text` + `write_text` na Windows przepisuje cały plik na CRLF (tryb tekstowy, `os.linesep`). Repozytoria DTCode i pliki w `~/.claude` mają LF; 2026-12-19 tak zmieniły się CLAUDE.md, worker-run.ps1, skill i AGENTS.md, a do tego rozmiar AGENTS.md urósł sztucznie przed sprawdzeniem limitu Sparka.

**Why:** git diff to ukrywa (normalizacja), ale pliki poza gitem i liczenie bajtów już nie.

**How to apply:** w skryptach edycji używaj `read_bytes().decode("utf-8")` i `write_bytes(t.encode("utf-8"))` albo `open(..., newline="")`; po edycji sprawdź liczbę `\r\n`.
