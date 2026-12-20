---
name: codex-exec-review-uncommitted-bez-promptu
description: codex exec review --uncommitted nie łączy się z własnym poleceniem — trzeba wybrać jedno
metadata:
  type: reference
---

`codex exec review --uncommitted` **odrzuca dodatkowy argument z treścią polecenia**:
`error: the argument '--uncommitted' cannot be used with '[PROMPT]'`.

**Why:** naturalny odruch to podać własne wytyczne przeglądu („szukaj błędów poprawności,
pomiń styl") razem z zakresem „niezacommitowane zmiany". CLI na to nie pozwala i przebieg
pada natychmiast z kodem 2 — tracisz wywołanie.

**How to apply:** albo `--uncommitted` z domyślnymi wytycznymi przeglądu, albo własne
polecenie bez tej flagi (wtedy zakres wskaż inaczej, np. `--commit <SHA>` po zacommitowaniu
na gałęzi roboczej). Przy przeglądzie przed pushem prostsze jest to pierwsze — domyślny
przegląd na `sol` z wysokim wysiłkiem daje konkretne znaleziska z plikiem i linią.
Wywołanie idzie poza wrapperem, zgodnie ze skillem [[wykonawca-moze-zlecic-zadanie-dalej]].
