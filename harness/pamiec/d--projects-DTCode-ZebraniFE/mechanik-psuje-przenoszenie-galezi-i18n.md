---
name: mechanik-psuje-przenoszenie-galezi-i18n
description: "Haiku (mechanik) przy przenoszeniu gałęzi kluczy między poziomami pl.json/en.json (~2200 linii) psuje strukturę JSON — takie zmiany robić skryptem (json load/dump), nie ręczną edycją"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-28T11:49:24.940Z
---

2026-09-28, etap 6 Feature 1755: `mechanik` (Haiku, `low`) miał przenieść gałąź `LOGGED.ONBOARDING.CROPPER` do `LOGGED.CROPPER` w `pl.json` i `en.json`. Edytując tekstem, zamknął obiekt `LOGGED` przed wstawioną gałęzią (trafiła na poziom korzenia) i zostawił nadmiarowe `},` — oba pliki przestały się parsować; testy nie ruszyły. Sam zgłosił porażkę („struktura JSON uszkodzona”) zamiast udawać sukces. Naprawa: skrypt Pythona na wzorcu treści + porównanie zbioru ścieżek kluczy z `HEAD` (nic nie zniknęło, przeniesione są, pl = en).

**Why:** przeniesienie gałęzi między poziomami w pliku ~2200 linii to operacja strukturalna, nie „mechaniczna edycja tekstu”; Haiku gubi poziomy wcięć/nawiasów.

**How to apply:** przenoszenie/zmianę nazw gałęzi w plikach i18n zlecaj ze wskazaniem „zrób to skryptem: `json.load` → przenieś → `json.dump(indent=2, ensure_ascii=False)` + `prettier --write` na tym pliku”, albo Sparkowi; po każdej takiej zmianie sprawdź: parsowanie, `set(ścieżek) == HEAD ± oczekiwane`, pl ≡ en. Pojedynczy klucz w obu locale — `mechanik` dalej się nadaje. Pokrewne: [[bash-heredoc-zjada-odwrotne-ukosniki]].
