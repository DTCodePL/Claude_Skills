---
name: zebrani-telefon-polski-maska
description: Decyzja właściciela 2026-12-28 - numer telefonu w Zebranych zawsze polski, stałe +48 i maska 600 700 800
metadata:
  type: project
---

Właściciel, 2026-12-28: „numer telefonu musi być z polski, wiec zawsze prefix +48, i chcemy robić maske”. Każde pole samego numeru ma stałe `+48` widoczne od razu i maskę `600 700 800`; numer wyświetla się jako `+48 600 700 800`. Pola przyjmujące też coś innego (wyszukiwarki, „Numer telefonu lub kod karty”, logowanie e-mailem lub numerem) zostają bez maski.

**Why:** produkt działa tylko w Polsce, a pusta maska pokazuje, ile cyfr brakuje.

**How to apply:** od 2026-12-29 (PBI #4111, FE 1.38.0) działa to w całej aplikacji, a źródłem jest dokument WP-NUMER-TELEFONU i decyzja `Zebrani/decyzje/2026-12-29-pole-numeru-telefonu.md`. Nowe pole telefonu bierze wspólne pole z `src/app/shared/phone`, nie własną maskę. Właściciel, 2026-12-29: wklejony numer z `+48`, `48` albo bez, ze spacjami, bez nich i z myślnikami ma uzupełnić „tylko brakującą część”; numer Zebranych w stopce i na stronie Kontakt to `+48 530 941 291`. Zob. [[teksty-jedno-zdanie]].
