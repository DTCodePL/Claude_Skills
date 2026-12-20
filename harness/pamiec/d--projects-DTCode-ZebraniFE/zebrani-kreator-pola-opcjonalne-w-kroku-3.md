---
name: zebrani-kreator-pola-opcjonalne-w-kroku-3
description: "W kreatorze onboardingu właściciela każde pole opcjonalne idzie do kroku 3 „Opcjonalne”, nie do „Podstaw” — decyzja właściciela produktu 2026-09-20 (adres lokalu, PBI #2170)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7631eb59-f1c1-48de-94c2-89c41e8d26c9
  modified: 2026-09-20T12:00:22.578Z
---

Nowe opcjonalne pole programu (adres lokalu, PBI #2170) zaplanowałem w kroku 1 „Podstawy” obok nazwy; użytkownik po wdrożeniu kazał je przenieść do kroku 3 „Opcjonalne” — kosztowało to dodatkowy brief, hoisting komponentu i przepisanie dokumentacji.

**Why:** krok 1 niesie tylko to, bez czego program nie działa (nazwa, znak, model); wszystko, co da się pominąć, ma jedno miejsce — krok 3 (oba modele, komponenty `step-stamps-optional` i `step-levels-optional`). Krok 3 nie ma bramki przejścia, więc błąd pola opcjonalnego blokuje wyłącznie zapis (`allComplete`) i oznacza szkic „Do poprawienia”, nie „Dalej”.

**How to apply:** projektując nowe pole kreatora, najpierw zapytaj „czy bez tego program działa?” — jeśli tak, pole idzie do kroku 3, wspólny komponent do `components/steps/components/`, klucze i18n do `LOGGED.ONBOARDING.<NAZWA>.*`, a AC mówi o blokadzie zapisu, nie nawigacji. Zob. [[parafraza-pbi-nie-zastepuje-dokumentu]].
