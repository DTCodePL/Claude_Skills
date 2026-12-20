---
name: podmiana-nadmiarowa-jest-niewidoczna
description: Kontrola "zero pozostałości" po zmianie nazw z definicji nie wykrywa podmian nadmiarowych
metadata:
  type: feedback
---

Zmiana nazw regexem z granicą słowa (`\bLevels\b` → `LevelsDictionary`) w pliku projektu bazy
weszła w **literał enuma C#** w prozie: nota mówiła odtąd `2=LevelsDictionary`, czyli deklarowała
składową, której w kodzie nie ma i być nie może.

**Dlaczego kontrola tego nie złapała:** sprawdzałem „czy została jakaś stara nazwa bez sufiksu" —
kontrola skierowana w JEDNĄ stronę. Podmiana nadmiarowa daje wynik, który tej kontroli **nie
narusza**, bo stara nazwa faktycznie zniknęła. Zero pozostałości i poprawność to dwie różne rzeczy.

**Jak stosować:** po każdej masowej podmianie zrób drugą kontrolę, skierowaną odwrotnie —
wypisz **wszystkie** wystąpienia NOWEJ nazwy w kontekstach nietypowych (nie deklaracja, nie
odnośnik, nie relacja) i obejrzyj je. Tu wystarczył wzorzec `cyfra=NazwaNowa`, żeby wskazać
jedyne błędne miejsce w 93 podmianach.
