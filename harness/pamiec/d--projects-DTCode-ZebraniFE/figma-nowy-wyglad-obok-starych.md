---
name: figma-nowy-wyglad-obok-starych
description: Makiety nowego wyglądu Zebranych (Feature 4109) stoją w Figmie obok starych; stare usuwamy dopiero po implementacji. Gdzie są sekcje, zmienne i nowe komponenty.
metadata:
  type: project
---

Stan na 2026-12-29: makiety dla PBI #4110–#4119 są gotowe. Każda sekcja ma nazwę „NOWY WYGLĄD (#PBI) …” i stoi na tej samej stronie co stara makieta. Odnośniki do sekcji są w PBI i w taskach „FE” i „Figma”.

- Stare makiety zostają do końca implementacji (właściciel, 2026-12-29). Usunięcie to kryterium w #4109. Wyjątek: okna działań na koncie u administratora, których nowy wygląd nie zmienia, zostają na stałe.
- Kolory nowego wyglądu: kolekcja zmiennych „Zebrani/Redesign” (39 zmiennych, jasny i ciemny tryb).
- Nowe komponenty na stronie wzorów: `Zebrani/PoleTelefonu`, `Zebrani/Zebra`, `Zebrani/PustyEkran`, `Zebrani/EkranKoncowy`, `Zebrani/Tooltip (nowy)`; nowy pasek górny sprzedawcy przy makietach kasy.
- Wersje pliku do cofnięcia: „Nowy wygląd: przed poprawkami po recenzji” i „Nowy wygląd: komplet makiet (#4109)”.

**Why:** w czasie implementacji obie wersje istnieją naraz i łatwo wziąć starą makietę za obowiązującą.

**How to apply:** przy PBI z #4109 bierz tylko sekcje „NOWY WYGLĄD”. Starych nie usuwaj przed zakończeniem całego #4109. Decyzje: [[zebrani-nowy-wyglad-decyzje]].

**Rama ekranu panelu (od 1.50.0, sprawdzone 2026-12-31):** nowa makieta panelu dostaje „Jasną ramę” z sekcji „NOWY WYGLĄD (#4209)”, czyli `Layout/Logged/Nowy/Menu` (`4647:3300`), `Layout/Logged/Nowy/Header` (`4648:2598`) i na telefonie `Layout/Logged/Nowy/Mobile/Header` (`4649:1013`); ekran to zwykła ramka 1280 × 720 albo 360 × 720. Instancja starego `Layout/Logged/Desktop` albo `Mobile` i makiety #4110 jako wzór ramy dają nieaktualne menu i nagłówek: przy #4239 trzeba było przez to wymienić ramę w 32 ekranach. Wskaż te węzły w briefie. Wzór gotowego ekranu w tej ramie: dowolna sekcja „NOWY WYGLĄD (#4239)”; wspólny bilet pustej strony to `4659:3284`.
