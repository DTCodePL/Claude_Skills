---
name: powershell-cudzyslowy-drukarskie-lamia-polecenie
description: "PowerShell traktuje „ i ” jak cudzysłowy — polski tekst w -m, -Pattern czy argumencie rozpada polecenie; wiadomości przez pliki -F"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-27T23:50:16.551Z
---

PowerShell uznaje cudzysłowy drukarskie `„` (U+201E) i `”` (U+201D) — oraz `“` — za **ogranicznik łańcucha**, tak jak `"`. Polski tekst z nimi wpisany wprost w polecenie rozpada się:

- `git commit -m "fix: „Zamknij” …"` / `git merge -m …` — argumenty rozjeżdżają się, git dostaje ścieżki zamiast wiadomości (zmierzone 2026-09-28, merge PBI #1759);
- `Select-String -Pattern "„"` — `Invoke-Expression: W ciągu brakuje końcówki: "` (2026-09-28).

**Why:** tekst produktu i wiadomości commitów w Zebrani są po polsku z drukarskimi cudzysłowami, więc wpada to przy każdym commicie z nazwą działania w cudzysłowie.

**How to apply:** wiadomość commita/merge zawsze z pliku (`git commit -F msg.txt`, `git merge -F`, `git commit-tree -F`) zapisanego narzędziem Write; do przeszukiwania tekstu z cudzysłowami — narzędzie Grep, nie `Select-String`; w skryptach — Python z plikiem UTF-8. Uzupełnia [[powershell-git-commit-f-myslnik-bez-stdin]] (`-F -` też nie działa) i [[powershell-start-process-argumentlist-nie-cytuje]].
