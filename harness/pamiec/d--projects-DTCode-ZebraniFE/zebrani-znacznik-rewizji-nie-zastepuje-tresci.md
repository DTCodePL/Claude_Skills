---
name: zebrani-znacznik-rewizji-nie-zastepuje-tresci
description: Rewizja, która kasuje zdanie z treści normatywnej i zostawia je tylko w znaczniku rewizji, tworzy dokument twierdzący, że reguła obowiązuje, choć jej nie zawiera
metadata:
  type: feedback
---

Przy rewizji dokumentu `zatwierdzony` w `Dokumentacja/Zebrani` nie wystarczy zacytować starego zdania w datowanym znaczniku. Jeżeli zdanie **nadal obowiązuje w zawężonym zakresie**, musi zostać w **treści normatywnej** — w „Wymaganiach weryfikowalnych" albo w „Kontraktach" — z dopisanym kwalifikatorem. Znacznik rewizji jest prozą historyczną i niczego nie egzekwuje.

**Why:** 2026-08-25, pakiet „Obsługa sklepu". Zakaz „Sprzedawca nie ma podglądu własnego PIN-u w swoim interfejsie" zniknął z `WP-FORMAT-PINU-PERSONELU`, a bliźniacza klauzula z kontraktu `AT-LOGOWANIE-PERSONELU`. Oba przetrwały wyłącznie w znacznikach, a **cztery** inne dokumenty twierdziły, że obowiązują dalej. Warunek, który został w treści — „wyłącznie z zalogowanego konta o tym numerze" — jest spełniony także wewnątrz powłoki sprzedawcy, bo wchodzi się do niej z sesji konta. Dokument nazwany „wymagania **weryfikowalne**" nie egzekwował reguły, której nie zawierał. Repozytorialna zasada „nie kasuj zdania bez śladu" tego nie wyłapuje — ślad *był*, tylko w niewłaściwej warstwie.

**How to apply:** Po każdej rewizji zawężającej zapytaj: czy ktoś, kto przeczyta **wyłącznie** sekcję normatywną, dowie się o ograniczeniu? Jeśli nie — zdanie wróć do treści. Sprawdź też, czy inne dokumenty nie deklarują, że reguła „obowiązuje dalej"; taka deklaracja bez pokrycia w treści jest defektem krytycznym. Patrz [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]] i [[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]].
