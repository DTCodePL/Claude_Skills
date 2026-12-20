---
name: angular-podzial-komponentu-gubi-regule-bazowa
description: "Podział komponentu na podkomponenty — reguła bazowa BEM (np. `__meta { margin: 0 }`) zostaje w jednym pliku i nie dosięga elementu w drugim; objaw = marginesy UA +16 px, zrzuty przed/po to jedyny detektor"
metadata: 
  node_type: memory
  type: project
  originSessionId: 7631eb59-f1c1-48de-94c2-89c41e8d26c9
  modified: 2026-09-20T08:52:51.475Z
---

Przy podziale `CardCodeDialog` na dwa ekrany (PBI #2150, 2026-09-20) bazowa reguła
`.zeb-card-code-dialog__meta { margin: 0 }` trafiła do arkusza ekranu pieczątkowego, a `<p>` w ekranie
poziomów spadł na marginesy UA (`1em` góra/dół): dialog +32 px, wycentrowany w pionie → nagłówek
„16 px wyżej”. Testy jednostkowe, lint, AXE i build były zielone; wykryło to dopiero porównanie
pikselowe zrzutów przed/po (PIL `ImageChops.difference`, próg 16/255; faza animacji folii daje
< 0,2 % różnic i jest szumem).

**Why:** enkapsulacja emulowana dokleja atrybut do KAŻDEGO członu selektora — reguła z pliku A nigdy
nie stylizuje elementu z szablonu B, także gdy klasa BEM jest identyczna; selektor dwuczłonowy
(`.rodzic.dziecko`) działa tylko, gdy oba elementy są w tym samym szablonie (projekcja = inny szablon).

**How to apply:** w briefie podziału wymagaj tabeli „reguła → szablon elementu docelowego → plik”
dla WSZYSTKICH selektorów dotykających przenoszonych elementów (także bazowych, bez modyfikatora),
a w walidacji zawsze zrzuty przed/po z `main` na tej samej bazie, z jawnie ustawionym motywem
(przełącznik zapamiętuje stan — patrz [[theme-dark-test-przez-przelacznik]]).
