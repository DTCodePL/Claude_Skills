---
name: signal-forms-submit-z-uchwytu-input-nie-dziala
description: submit() Signal Forms wywołane z uchwytu (input) cicho nie uruchamia akcji — markAsTouched() zapala walidator na jeszcze niezapisanej wartości
metadata: 
  node_type: memory
  type: reference
  originSessionId: 4f9ad3b0-d13d-48e2-bf15-d00d36214339
  modified: 2026-09-04T13:35:53.405Z
---

`submit(form)` z `@angular/forms/signals` wywołane wewnątrz uchwytu `(input)` z szablonu
**nie uruchamia `submission.action`** i nie zostawia po sobie żadnego śladu: brak żądania,
brak komunikatu, brak wyjątku, zero błędów w konsoli.

**Mechanizm** (zmierzony w Angular 22.1.6, `_validation_errors-chunk.mjs:1834`):

1. Uchwyt `(input)` z szablonu wykonuje się **przed** tym, jak `[formField]` zapisze nową
   wartość do sygnału modelu. W chwili wywołania model niesie jeszcze **poprzednią** wartość.
2. `submit()` robi `node.markAsTouched()` **przed** `shouldRunAction(node,...)`.
3. Jeśli walidator schematu jest bramkowany `ctx.state.touched()` — a jest, bo inaczej puste
   pole świeciłoby na czerwono od startu — to `markAsTouched()` **właśnie go zapala**. Walidator
   widzi wartość sprzed zapisu, uznaje ją za niepoprawną, `invalid` staje się `true`,
   `shouldRunAction` zwraca `false`, `submit()` kończy się `return false`.
4. Milisekundę później `[formField]` dopisuje brakujący znak, błąd znika i po zdarzeniu
   **nie zostaje żaden ślad**.

**Rozwiązanie:** reaguj na **zmianę wartości modelu** (`effect()` czytający sygnał), nie na
zdarzenie `input`. W chwili przebiegu efektu wartość jest już zapisana, więc kolejność
nasłuchów przestaje mieć znaczenie, a wszystkie drogi wprowadzenia (klawiatura, wklejenie,
autouzupełnianie) obsługuje jeden kod. Pamiętaj o znaczniku blokującym pętlę.

**Czego NIE robić:** odczytu wartości z pola DOM zamiast z modelu. Bramka jest wyżej,
w samym `submit()` — akcja nigdy nie rusza, więc „naprawa" na jej wejściu nic nie zmieni.

**Pułapka pomiarowa:** odczyt stanu po zakończeniu propagacji zdarzenia pokazuje już wartość
kompletną i wygląda na obalenie tej diagnozy. Mierz **w chwili wywołania** `submit()` i licz
wywołania akcji, nie emisje outputu — output dochodzi poprawnie i myli trop.

Wykryte przy kroku 2 rejestracji (PBI #1358): auto-zatwierdzanie kodu SMS po ostatniej cyfrze.
Zestaw 96 testów przechodził mimo niedziałającej głównej interakcji ekranu, bo testy sprawdzały
emisję outputu, a nie żądanie HTTP — [zielony-audyt-nie-dowodzi-niczego] w wersji frontendowej.
Test regresyjny musi asertować `HttpTestingController`.
