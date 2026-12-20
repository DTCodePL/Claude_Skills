---
name: zdania-klamiace-o-statusie
description: "Proza dokumentu twierdzi o statusie coś przeciwnego niż jego front matter; agenty tego nie widzą, skrypt porównujący jedno z drugim znajduje dziewięć przypadków"
metadata:
  type: feedback
---

**Dokument potrafi twierdzić o sobie albo o innym dokumencie status niezgodny ze stanem
faktycznym.** Wykryte 2026-08-28 w `Dokumentacja/Zebrani`: dziewięć realnych przypadków,
z których żadnego nie zgłosił ani jeden z dwunastu agentów czytających te pliki.

**Dlaczego to groźne, a nie kosmetyczne.** Najgorszy przypadek: `DEC-ROZSTRZYGNIECIA-IMPLEMENTACYJNE-REJESTRACJI`
twierdziła o sobie „ma status `proponowana` i żaden z jej pięciu punktów nie jest jeszcze
wymaganiem" — a to ona ustanawia **dwa osobne adresy** potwierdzenia i usunięcia konta,
bo pomyłka w jednym polu zamieniłaby jedno w drugie. Kto by ją przeczytał, miałby prawo
uznać to zabezpieczenie za niewiążące.

**Wzorce, które to produkują:**

- dokument dojrzewa (`do-weryfikacji` → `zatwierdzony`), a zdanie „ten dokument pozostaje
  `do-weryfikacji`" zostaje w prozie;
- decyzja opisuje status **innego** dokumentu w chwili jej podjęcia, a tamten status się zmienia;
- kwestia otwarta niesie sekcję „częściowo rozstrzygnięte, kwestia pozostaje `otwarta`",
  a potem zostaje domknięta.

**Trzeci wzorzec to legalna historia, nie defekt** — sekcja opisuje stan w swojej dacie.
Odróżnia je to, czy **po** tym zdaniu stoi nagłówek sekcji prostującej.

**Skrypt: `scratchpad/klamstwa-o-statusie.py`.** Czyta prawdziwe statusy z front matter do map
`id → status` i `ścieżka → status`, potem szuka w prozie wzorców „dokument/decyzja/kwestia …
pozostaje/ma status `X`" oraz „[ID](link) … pozostaje/jest `X`" i porównuje. **Pomija linię,
po której stoi nagłówek zawierający Rozstrzygni/Sprostowanie/Rewizja/Weryfikacja/Domkni.**

**Nadal daje fałszywe trafienia** — zdanie prostujące w tym samym akapicie (nie pod własnym
nagłówkiem) łapie się samo. Przy trzynastu trafieniach pięć było realnych; przy dziesięciu
wszystkie były fałszywe. **Czytaj każde, nie ufaj liczbie.**

**Sposób naprawy: oryginalne słowa zostają**, dopisywany jest datowany sprostownik w tym samym
zdaniu albo akapicie. Historii się nie przepisuje.

Powiązane: [[skrypt-przed-audytem-agentowym]], [[zebrani-znacznik-rewizji-nie-zastepuje-tresci]]
