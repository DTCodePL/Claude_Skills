---
name: ds-mirror-spec-nieaktualna-kopia-dokumentacji
description: "design-system-mirror.spec.ts pada w pełnym ng test, gdy obok leży Dokumentacja na nieaktualnej cudzej gałęzi — wskaż ZEBRANI_DS_PACKAGE na worktree z origin/main"
metadata:
  type: feedback
---

`src/app/theme/design-system-mirror.spec.ts` porównuje preset i paczkę „Zebrani.pl Design System” z repozytorium Dokumentacja, które leży obok (`D:\projects\DTCode\Dokumentacja`). Gdy ten katalog jest na cudzej, nieaktualnej gałęzi, pełne `ng test` (fala-odbior `--pelny`) zgłasza 2 nieudane testy, choć diff fali nie dotyka motywu.

**Why:** Bug #2825, 2026-12-12. Commit FE 2c3873b9 zmienił preset, origin/main dokumentacji miał już kopię (c390739d), a katalog obok był na gałęzi `wizualizacja/elektryk-beczkowski`. Wynik: fałszywy werdykt BŁĘDY.

**How to apply:** przy porażce tego speca uruchom go ponownie z `ZEBRANI_DS_PACKAGE=<worktree dokumentacji z origin/main>\Zebrani\Zebrani.pl Design System` (`ng test --include src/app/theme/design-system-mirror.spec.ts`). Zielony wynik oznacza artefakt środowiska. Czerwony to realny rozjazd do naprawy. Powiązane: [[rownolegle-sesje-w-jednym-repozytorium]].
