---
name: gemini-pula-tygodnia-przy-zablokowanym-muse
description: Gemini jako jedyny zastępca zablokowanego Muse wyczerpał limit tygodniowy AI Pro po ~110 przebiegach w 4 dni — QA Sphere nie ma wtedy trzeciej linii autora
metadata:
  node_type: memory
  type: feedback
  originSessionId: 607dbce4-70fc-424d-8b96-b08d570d25f9
  modified: 2026-12-20T17:43:32.161Z
---

**Fakt.** 2026-10-23 o 03:52Z Gemini (`gemini-3.8-flash-high`) zwrócił `429 RESOURCE_EXHAUSTED`, „Individual quota reached … Resets in 78h8m5s”. Był to limit tygodniowy AI Pro, a nie okno 5 h. Od poniedziałku 2026-10-19 Gemini miał ~110 przebiegów: 11, 24, 30, 41 i 4 dziennie. Muse był w tym czasie zablokowany tygodniowym 429 do 2026-10-26T00:00Z, więc Gemini zastępował go wszędzie: dokumentacja, audyt SCSS, poprawki FE, recenzje, autor QA Sphere. Skill QA Sphere dopuszcza jako autora tylko Muse i Gemini. Korekta K3 przypadków PBI #1806 została więc `zablokowane`, a `Ready for tests` czeka na decyzję właściciela.

**Why:** w dniu zdarzenia (2026-10-23) pula tygodniowa Gemini nie miała odczytu zapasu w wrapperze (od tamtej pory każdy 429 trafia do `gemini-konta.json` i do `[pule]`). Ostrzeżenia przed wyczerpaniem nie było, a limit przyszedł w połowie zestawu QA Sphere.

**How to apply:**
- Gdy Muse ma tygodniowy 429, oszczędzaj Gemini na role, których inne linie nie mogą przejąć. Dotyczy to przede wszystkim autora QA Sphere. Briefy, które kwalifikują się gdzie indziej (dokumentacja z `-CodexSandbox`, recenzje Sol `high`, poprawki FE w Claude), kieruj tam.
- Przed dużym briefem Gemini w takim tygodniu sprawdź linię `[pule]` hooka (segment `Gemini: A …, B …`) i plik `~/.claude/limity/gemini-konta.json`; `agy -p="/quota"` w headless nie działa (sprawdzone 2026-11-01). Wrapper odmawia startu na koncie z aktywną blokadą 429.
- Po 429 z „Resets in” liczonym w dziesiątkach godzin linia jest `zablokowany` do podanej chwili. Reset nie wypada w poniedziałek o 00:00Z jak u Muse.

Powiązane: [[gemini-dlugi-raport-przerywa-przebieg]], [[qas-skrypty-sql-nie-ruszaja-seedow]].
