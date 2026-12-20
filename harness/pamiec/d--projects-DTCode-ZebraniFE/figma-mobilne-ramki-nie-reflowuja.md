---
name: figma-mobilne-ramki-nie-reflowuja
description: Odczepione ekrany mobilne w Ustawieniach mają layoutMode NONE i stałą wysokość - każda zmiana treści wylewa ją poza ramkę bez żadnego błędu
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 068bd087-010a-464a-8ac4-5494d00e34ea
  modified: 2026-08-13T22:55:28.654Z
---

Mobilne ekrany `Screen/Settings/Mobile/Konto/*` i `Konto-Klient/*` to **odczepione `FRAME`, nie instancje layoutu**, a ich wrapper `Zawartość` ma `layoutMode: NONE` i stałą wysokość. Nie rosną i nie kurczą się razem z treścią.

Skutek: **dowolna zmiana treści cicho wylewa ją poza dolną krawędź ramki.** Nic nie rzuca błędem, audyt przepełnień liczony względem *rodzica* też tego nie złapie, jeśli wrapper nie przycina — treść po prostu leży na płótnie pod ekranem i na miniaturze wygląda poprawnie. Przy jednej edycji zapas wynosił 20 px, a treść urosła o 40 px.

Odróżnij od ekranów `Mobile/Program/*`, które **są** instancjami layoutu i zachowują się inaczej — nie zakładaj jednego modelu dla całej kolumny mobilnej.

**Why:** wykonawca dorzucił dwie linijki tekstu i musiał sam wykryć, że ramkę trzeba przeliczyć z ręki. Bez tego makieta byłaby „poprawna" w każdym pomiarze i zepsuta na ekranie.

**How to apply:** po każdej zmianie treści na ekranie mobilnym zmierz faktyczną wysokość treści i przelicz wysokość ramki, zachowując pierwotny odstęp na dole. Sprawdź `layoutMode` rodzica, zanim założysz, że cokolwiek się przeliczy samo. Powiązane: [[figma-pusta-ramka-hug-ma-widmowa-wysokosc]], [[figma-hidden-frames-dont-reflow]], [[figma-resize-nie-ustawia-fixed]].
