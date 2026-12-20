---
name: muse-windows-mojibake
description: "Muse Spark na hoście Windows zapisał polskie literały jako mojibake cp1250 („odpowiedĹş”, „â€””), a jego testy przeszły, bo miały te same krzaki"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 56f4e5d2-3758-405a-a753-f3092985c4ff
  modified: 2026-11-30T17:49:02.336Z
---

2026-11-30 (PBI #3255, DTCodeBE): Spark 1.3 `max` z `-MuseHost windows` zapisał 3 nowe pliki z polskimi tekstami (sender maila, test, szablon HTML) podwójnie zakodowane (UTF-8 czytane jako Windows-1250 i zapisane znowu jako UTF-8). Build i testy były zielone, bo test porównywał te same krzaki, a `HtmlEncoder` zamienia znaki spoza ASCII na encje.

**Why:** mail do klienta lub zespołu miałby temat „Nowa odpowiedĹş na ankietÄ™”, a raport workera i zielone testy tego nie pokazują.

**How to apply:** po każdym przebiegu Muse, który dodaje polskie literały, sprawdź zmienione pliki wzorcem `Ĺ|Ä[™‡…]|â€|Ă`. Naprawa: tekst → bajty cp1250 → dekodowanie jako UTF-8 (bez U+FFFD). W briefach korekty wpisuj wymóg zapisu w UTF-8 bez BOM i samodzielnego sprawdzenia polskich znaków. Powiązane: [[reviewer-trial-log]].
