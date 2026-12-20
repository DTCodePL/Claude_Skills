---
name: qa-sphere-zepsute-polskie-znaki
description: plik podglądu QA Sphere od Muse na Windows może mieć polskie znaki w złym kodowaniu, a qas.py lint tego nie zgłasza; sprawdzić przed tabelą i push
metadata:
  type: feedback
---

Przed `qas.py table` i `push` sprawdź plik podglądu na znaki `Ä`, `Ĺ`, `Ă`, `â€`. Naprawa bez strat: `tekst.encode("cp1250").decode("utf-8")` na zepsutych polach.

**Why:** 2026-12-11 (bugi P4 MPLRT) Muse zapisał przez PowerShell 103 pola jako „bĹ‚Ä™dzie”. `lint` pokazał 0 błędów, a ja wziąłem to najpierw za wadę wyświetlania w konsoli.

**How to apply:** zepsute znaki w wyjściu Pythona z `-X utf8` to zepsuty plik, nie konsola. W briefie dla Muse wymagaj zapisu Pythonem z `encoding="utf-8"` i zakazuj `Set-Content`/`Out-File`.
