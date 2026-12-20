---
name: czesciowy-commit-json-sprawdz-indeks
description: "Przy commicie wybranych fragmentów pliku JSON (pl.json dzielony z inną sesją) sprawdzaj klucze na wersji z indeksu, nie z drzewa"
metadata:
  node_type: memory
  type: feedback
  originSessionId: a43dfc87-95e6-4332-b588-e2519077920c
  modified: 2026-12-08T16:26:54.477Z
---

Gdy commituję tylko własne fragmenty pliku JSON, który zmienia też inna sesja (typowo `src/assets/i18n/pl.json`), przed commitem sprawdzam wersję z indeksu: `git show :ścieżka` → parsowanie JSON i obecność każdego klucza użytego w plikach commita. Ten sam test powtarzam na `HEAD` po commicie.

**Why:** w #3340 (2026-12-08) częściowe dodanie fragmentów `pl.json` przestawiło linię `"GOOGLE_MAPS": {` za blok `COOKIES`. JSON był poprawny składniowo, więc build, lint i testy (bez prawdziwego słownika) przeszły, a odbiór w przeglądarce i test ruchu szły na drzewie roboczym, które było dobre. Defekt wykrył dopiero recenzent przypadków QA Sphere czytający commit; poprawka `178d04a`.

**How to apply:** po zbudowaniu indeksu i przed `git commit` uruchom skrypt porównujący klucze z plików commita z `git show :pl.json`. Weryfikacja w osobnym worktree z commitu nie wystarcza, jeśli nikt nie otwiera ekranu z nowymi tekstami.
