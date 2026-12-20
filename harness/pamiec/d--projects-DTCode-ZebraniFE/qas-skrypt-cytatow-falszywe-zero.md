---
name: qas-skrypt-cytatow-falszywe-zero
description: Skrypt porównujący cytaty „…” z pliku podglądu QA z pl.json dał fałszywe „0 niedopasowanych” — zniekształcone cudzysłowy i wzorzec z samego parametru
metadata:
  node_type: memory
  type: reference
  originSessionId: 5204365c-4c70-44e1-9001-b612e1125fd1
  modified: 2026-11-03T18:28:12.330Z
---

Porównanie cytatów z pliku podglądu QA Sphere z `pl.json`/`en.json` (zalecane PRZED recenzją krzyżową od #1606) dwa razy dało przy PBI #1632 (2026-11-03) fałszywe „0 niedopasowanych” na 214 cytatach:

- znaki `„` i `”` wpisane wprost w `python -c` albo regex w Git Bash na Windows przychodzą zniekształcone — regex nic nie znajduje. Pisz `'„'` / `'”'` w pliku `.py`, nie literały w linii poleceń;
- klucz złożony z samego parametru (`{{name}}`, `{{action}}, {{program}}`) po zamianie parametru na `.+?` pasuje do każdego tekstu — „przeszły” nawet nazwy programów. Odrzucaj wzorce bez stałego tekstu albo wymagaj ≥ kilku znaków poza parametrem.

Kontrola sensu: wypisz unikalne cytaty i sprawdź, że coś spoza i18n (nazwa programu, konto) jest NIEdopasowane. Przy ~30–40 unikalnych cytatach szybciej przejrzeć je ręcznie obok węzła `pl.json` funkcji. Wynik #1632: jedna realna rozbieżność („Generowanie” zamiast stanu partii „Generowanie kodów”), której recenzent Gemini nie wychwycił.

Powiązane: [[qas-verify-falszywe-roznice-po-bloku-kodu]], [[gemini-recenzent-zmysla-testy-i-linie]].
