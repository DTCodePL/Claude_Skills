---
name: browser-check-nieudane-logowanie-wlacza-turnstile
description: "Lokalnie po jednym nieudanym logowaniu kolejna próba dostaje „nie jesteś botem” (Turnstile) — nie ponawiaj, hasło bierz z pliku seed, nie z transkryptu"
metadata:
  node_type: memory
  type: feedback
  originSessionId: ec6d0433-4dc6-4af9-a4be-ace849e04aa8
  modified: 2026-11-10T12:21:42.251Z
---

Bug #2940 (2026-11-10): `browser-check` na lokalnym FE+BE. Pierwsza próba logowania poszła ze złą wartością hasła wyciągniętą regexem z transkryptu sesji (w transkrypcie było 5 różnych wartości `BC_PASSWORD='…'`). Druga, już z dobrym hasłem, dostała „Nie udało się potwierdzić, że nie jesteś botem” — po nieudanej próbie wchodzi Turnstile / limit prób.

**Why:** konto ma limit prób; dalsze ponawianie grozi blokadą konta demo i nic nie daje.

**How to apply:** hasło do `BC_PASSWORD` czytaj z pliku seed BE (konto, np. `onboarding3.demo@zebrani.pl`), nigdy z transkryptu i nigdy nie wpisuj go do scenariusza ani briefu. Po pierwszym LOGIN FAIL nie ponawiaj — oceń, czy dowód da się oprzeć na wcześniejszym zrzucie (np. CSS identyczny przy 16 px) albo poczekaj. Powiązane: [[zebrani-konta-demo-w-skryptach-seed]].
