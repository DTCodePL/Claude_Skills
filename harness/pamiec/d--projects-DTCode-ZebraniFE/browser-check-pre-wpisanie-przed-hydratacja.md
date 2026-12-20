---
name: browser-check-pre-wpisanie-przed-hydratacja
description: "browser-check na PRE: `fill` zaraz po `waitFor` nagłówka gubi tekst (pole puste, lista pełna) — dodaj `wait` 3000 ms przed wpisaniem"
metadata:
  node_type: memory
  type: reference
  originSessionId: c50188d4-d844-40ad-81cf-198d62a326b3
  modified: 2026-11-16T22:24:06.369Z
---

2026-11-16, PRE po deployu #1662: krok `szukaj` (fill „Owczarek” zaraz po pojawieniu się nagłówka „Użytkownicy”) dał zrzut z pustym, aktywnym polem i pełną listą (405). Lokalnie (`localhost:4300`) ten sam scenariusz działał. Z `{"action":"wait","ms":3000}` przed `fill` na PRE — poprawny wynik 1 z 1.

Nagłówek renderuje się wcześniej, niż strona jest gotowa (hydratacja SSR albo pierwsze wczytanie listy); tekst wpisany w tym oknie przepada. Dla użytkownika to drobna wada (wpisanie w ~1–2 s od wejścia) — zgłoszona jako obserwacja przy domknięciu #1662, nie jako regresja etapu.

**How to apply:** w scenariuszach PRE z `fill` w pole zależne od stanu strony dawaj `wait` 3000 ms przed wpisaniem; pusty wynik bez tego czekania nie dowodzi defektu wyszukiwania. Powiązane: [[ng-serve-hmr-stary-styl-w-browser-check]], [[browser-check-nieudane-logowanie-wlacza-turnstile]].
