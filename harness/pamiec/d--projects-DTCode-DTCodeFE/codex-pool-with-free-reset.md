---
name: codex-pool-with-free-reset
description: "Gdy jest darmowy pełny reset Codexa, właściciel pozwala zużyć tydzień Codexa do zera — nie oszczędzać go na zwykłych briefach"
metadata:
  node_type: memory
  type: feedback
  originSessionId: ada93d55-d049-4e96-9208-3fca6849f248
  modified: 2026-11-01T18:11:00.604Z
---

2026-11-01, PBI #2863: „możesz wyjebać codex w 100%, mam reset dostępny”. Póki `[pule]` pokazuje darmowy pełny reset Codexa (ważny do 2026-11-30), nie traktuję wysokiego zużycia tygodnia (np. 79%) jako powodu do przenoszenia briefów na Sonneta.

**Why:** reset i tak odnowi pulę, a oszczędzanie Codexa przesuwało pracę do puli Claude'a. Reguła 7 globalnego CLAUDE.md rezerwuje reset dla bramki high-stakes. Właściciel zdecydował inaczej dla zwykłych briefów.

**How to apply:** kwalifikuję Codexa normalnie: implementacja porcjami ≤ 5 plików, recenzja spoza rodziny Codex. Limit puli nie jest argumentem. W funkcji high-stakes nadal pilnuję, żeby bramka Sol `max` miała zapas, a gdy limit ją zablokuje, proponuję właścicielowi reset. Powiązane: [[no-waiting-on-limits]].
