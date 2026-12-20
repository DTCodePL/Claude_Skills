---
name: dwa-dev-servery-z-jednego-katalogu
description: "Drugi równoległy `ng serve` z tego samego katalogu serwuje bundle z nieprzetłumaczonymi kluczami — jeden serwer na katalog"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: c01fa578-d950-457c-a959-44963cf2d45b
  modified: 2026-09-22T17:36:32.994Z
---

Dwa `ng serve` uruchomione **równolegle z tego samego katalogu** (`npm start` na 4200
i drugi na 4321) dają na drugim porcie bundle, w którym **część kluczy i18n renderuje
się surowo** — stopka po polsku, a ekran rejestracji pokazuje
`PUBLIC.AUTH.REGISTRATION.FORM.SUBMIT`. `assets/i18n/pl.json` wraca przy tym z HTTP 200,
więc objaw nie wygląda na problem z ładowaniem. Zmierzone 2026-09-22: ten sam commit,
4200 poprawnie, 4321 wadliwie, powtarzalnie po przeładowaniu.

**Why:** wygląda to jak regresja w kodzie i prowokuje szukanie defektu tam, gdzie go nie
ma — a przy dowodzie z przeglądarki unieważnia asercje na treści komunikatów, bo
porównujesz klucz z tekstem. Przyczyny NIE potwierdziłem; najprawdopodobniej oba serwery
dzielą `.angular/cache`. Nie awansuj tej hipotezy na fakt bez pomiaru.

**How to apply:** trzymaj **jeden dev server na katalog roboczy**. Gdy potrzebujesz
frontu wskazującego inny backend, zatrzymaj istniejący i podnieś go ponownie z
`API_TARGET`, zamiast stawiać drugi obok. Pamiętaj, że `TaskStop` ubija opakowanie `npm`,
a `node` z `ng serve` przeżywa — sprawdź port i zatrzymaj proces po PID, po wcześniejszym
potwierdzeniu, że to Twój (czas startu), bo na tych portach potrafią stać cudze sesje.
Powiązane: [[ng-test-pada-przez-pozostawiony-dev-server]], [[ng-serve-hmr-stary-styl-w-browser-check]].
