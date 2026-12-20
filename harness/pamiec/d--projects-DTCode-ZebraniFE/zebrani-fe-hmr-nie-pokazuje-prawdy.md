---
name: zebrani-fe-hmr-nie-pokazuje-prawdy
description: Przy weryfikacji zmian Angulara w przeglądarce restartuj dev server zamiast ufać hot-reloadowi
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 697e5418-d605-4382-b81f-a23b4e780960
  modified: 2026-09-02T09:54:23.739Z
---

Gdy weryfikujesz w przeglądarce (Playwright albo ręcznie), czy poprawka w komponencie Angular faktycznie zadziałała, **zrestartuj dev server** zamiast polegać na HMR — zwłaszcza po kilku kolejnych poprawkach tego samego pliku pod rząd.

**Why:** Podczas implementacji nagłówka publicznego (2026-09-02, PBI #1320) subagent poprawiał realny defekt (martwa pułapka zaznaczenia w szufladzie PrimeNG) trzykrotnie i za każdym razem przeglądarka pokazywała stary, niedziałający kod — HMR Angulara serwował nieaktualną wersję komponentu. Dopiero pełny restart `ng serve` ujawnił, że poprawka była właściwa od pierwszego razu. Bez restartu subagent mógłby błędnie uznać poprawną poprawkę za nieskuteczną i zacząć szukać nieistniejącego problemu gdzie indziej.

**How to apply:** Jeśli poprawka w komponencie nie daje oczekiwanego efektu w przeglądarce mimo że kod wygląda poprawnie, PIERWSZE podejrzenie to nieaktualny HMR, nie błędna logika — zrestartuj `ng serve`/dev server i sprawdź ponownie, zanim zaczniesz debugować dalej.
