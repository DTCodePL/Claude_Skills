---
name: figma-dzieci-instancji-ladowane-leniwie
description: Instancja raportuje pustą listę dzieci — z dwóch niezależnych powodów, i tylko jeden leczy getMainComponentAsync
metadata:
  type: project
---

Instancja komponentu zwraca `children === []`, mimo że renderuje ikonę, tekst i przyciski.
Poddrzewo ładuje się leniwie. Powody są **dwa i wymagają różnych działań**:

1. **Świeża instancja z biblioteki zewnętrznej.** Leczy `await inst.getMainComponentAsync()`;
   dopiero po tym `findAll`, `query` i podmiana treści cokolwiek widzą. Zaobserwowane
   2026-08-19 na `Message` (Severities=Error) i `Input-group` przy budowie `Seller/Login`.

2. **Instancja pod UKRYTYM przodkiem.** `getMainComponentAsync()` tu **NIE pomaga** —
   sprawdzone 2026-09-07. Poddrzewo pozostaje puste, dopóki ukryty przodek nie zostanie
   odsłonięty. Objaw jest podstępny, bo `inst.visible === true`: ukryta jest GRUPA wyżej,
   nie sama instancja.

**Dlaczego to boli:** skrypt podmieniający ikonę przez `swapComponent` przeszedł wtedy bez
błędu i zaraportował „nie znaleziono ikony" dla 8 z 16 wariantów — czyli **cichy sukces
częściowy**, wyglądający na poprawnie obsłużony przypadek brzegowy. Dokładnie ta sama
rodzina pułapek co [[figma-layoutsizing-klamie-na-ukrytych-wezlach]].

**Jak stosować:** zanim uznasz instancję za pustą albo zaczniesz rysować zamiennik —
najpierw `await inst.getMainComponentAsync()`, a gdy to nie pomoże, **przejdź w górę do
wariantu i odsłoń każdego ukrytego przodka, zapamiętując jego wartość, a po zapisie
przywróć ją dokładnie**. Przywracaj po zapamiętanej wartości, nie po założeniu — patrz
[[figma-widocznosc-propaguje-sie-miedzy-wariantami]]. Audyt bez odsłonięcia przechodzi na
zielono po pustce, jak [[figma-green-audit-false-positives]] i
[[figma-render-nie-jest-dowodem]]. Do dzieci sięgaj przez `children.find`, bo
`query('[name=Nazwa ze spacja]')` i nazwa z ukośnikiem cicho zawodzą —
[[figma-query-nie-lyka-spacji-w-nazwie]].
