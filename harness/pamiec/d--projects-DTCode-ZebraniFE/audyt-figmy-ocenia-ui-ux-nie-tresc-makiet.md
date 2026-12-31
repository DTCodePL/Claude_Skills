---
name: audyt-figmy-ocenia-ui-ux-nie-tresc-makiet
description: "Audyt Figmy/makiet ocenia UI/UX i jakość tekstów interfejsu, nigdy zgodności treści makiety (ceny, kwoty, dane przykładowe) z regułami"
metadata:
  node_type: memory
  type: feedback
  originSessionId: a847848a-be4b-4abd-bf3e-252fabf6d5c8
  modified: 2026-12-21T15:22:52.110Z
---

Audyt makiet w Figmie ocenia wygląd, układ, interakcje, stany i jakość tekstów interfejsu (pauzy, płeć, nazwy akcji). Nie zgłasza rozbieżności treści makiety z regułami biznesowymi ani danymi: złej ceny, kwot, liczb, danych przykładowych („Jan Kowalski”, „MISSING SPEC”), pasków postępu niezgodnych z liczbą, filtra „przeczącego” wierszom.

**Why:** właściciel 2026-12-21 przy audycie Figmy (anty AI slop + UX): „nieaktualna cena” to „kretynizm w mockupach, przecież tam nie analizujemy treści 1:1, tylko oceniamy UI/UX”. Takie znaleziska z workerów (Gemini) wpuściłem nawet do „do zmiany na już”.

**How to apply:** w briefie audytu makiet wpisz wprost: treść makiety to wypełnienie, nie specyfikacja; nie porównuj jej z regułami biznesowymi. Przy odbiorze raportu workera odrzucaj takie znaleziska. Wyjątek: tekst interfejsu, który wprowadza w błąd co do zachowania produktu (np. „klient w aplikacji”, gdy klient jej nie instaluje), to UX writing i zostaje.

Poza zakresem audytu jest też to, czego jeszcze nie zaprojektowano (właściciel, 2026-12-21): w Zebrani strona główna z wersjami (np. Koszalin) i puste strony publiczne (dla firm, o nas, kontakt, regulamin, polityki, cookies, DPA) oraz ich skutki w aplikacji (zaślepki, martwe „FAQ” w menu). Liczby skanu licz bez nich. Powiązane: [[raport-bez-do-sprawdzenia]], [[figma-indeks]], [[wybor-wygladu-obrazy-nie-ascii]].
