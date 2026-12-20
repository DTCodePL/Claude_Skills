---
name: disabled-przycisk-oddaje-fokus-do-body
description: "Przycisk `disabled` w trakcie ładowania oddaje fokus do body; brief o „fokus nie ginie” musi wymienić każdą gałąź wyniku (sukces, koniec, błąd, pusta porcja)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 211c79fa-fdf6-4589-baa1-8ce22723d46f
  modified: 2026-09-25T20:36:09.345Z
---

Przycisk, który na czas żądania dostaje `disabled`, **traci fokus do `body`** — a gdy po żądaniu szablon podmienia go na inny element (błąd → „Spróbuj ponownie”), przywrócenie fokusu na „ten sam przycisk” nie ma na co wrócić. Brief PBI #2195 (2026-09-21) opisał fokus tylko dla sukcesu (przycisk / pierwszy nowy wiersz); recenzja Sol znalazła dwie gałęzie bez fokusu: błąd doładowania (`olderLoads` nie rośnie → efekt milczy) i pustą ostatnią porcję (`entries.length - 0` = poza tablicą).

**Why:** efekt fokusu oparty na jednym liczniku sukcesów z definicji nie widzi ścieżek, które licznika nie zmieniają; testy pisane z tego samego briefu też ich nie pokryły — defekt przeszedł przez wykonawcę i testera, złapał go dopiero recenzent.

**Wiążąca decyzja właściciela (2026-09-15) dla pobierania PDF kodów QR:** przyciski „Pobierz PDF" (2026-09-25: `zeb-pdf-download-button` na `p-splitbutton`, PBI #2318) **nie dostają `disabled` przy `busy`** — bramką jest strażnik w logice + `aria-busy` + region `aria-live`. Plan PBI #2318 (2026-09-25) kazał „przy busy obie części wyłączone" i przeszło to przez dwóch wykonawców i recenzenta; wyłapał dopiero wykonawca fali 2, czytając komentarz klasy `GenerateBatchDialog`. Przy każdym Review Focus / kryterium o stanie „w trakcie" najpierw grep tej notatki i komentarzy `onDownloadClick`.

**How to apply:** w briefie o zarządzaniu fokusem po asynchronicznej akcji wypisz **tabelę wynik → cel fokusu** dla każdej gałęzi stanu (sukces z dalszymi, sukces końcowy, sukces pusty, błąd, ponowienie) i każ testerowi mieć test na każdy wiersz. Alternatywa projektowa do rozważenia: `aria-disabled` + ignorowanie kliknięć zamiast `disabled`, żeby fokus w ogóle nie opuszczał przycisku. Powiązane: [[zebrani-pierscien-fokusu-przykleja-sie]], [[zebrani-focus-visible-niekonsekwentny-po-roving-tabindex]].
