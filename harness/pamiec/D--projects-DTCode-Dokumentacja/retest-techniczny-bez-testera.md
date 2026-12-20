---
name: retest-techniczny-bez-testera
description: "Bug czysto techniczny (CI/CD, testy automatyczne, infrastruktura testów) — retest robi architekt i zamyka Retest oraz Buga, bez przekazania Piotrowi"
metadata:
  node_type: memory
  type: feedback
  originSessionId: d86b5f2a-a5e4-4483-b6fc-6d7fdf39fa0e
  modified: 2026-12-07T22:54:43.726Z
---

Gdy Bug MPLRT dotyczy tylko spraw technicznych (przebiegi CI/CD, niestabilne testy automatyczne, środowisko testów, narzędzia) i nie zmienia zachowania aplikacji widocznego dla testera, retest wykonuję sam: sprawdzam kryteria akceptacji na CI (wynik, liczby testów, wymagane braki w logu), wpisuję wynik w komentarzu do taska Retest, a potem ustawiam Retest i Buga na `Done`, przypisane do Damiana. Nie ustawiam `Ready for tests` i nie przypisuję Piotra Tuńskiego.

**Why:** Damian, 07.12.2026, przy Bugu #3299: „sprawdzanie ci/cd itp to jest tech test, piotr nie bedzie tego robil, zrob to i zamknij taska”.

**How to apply:** już w planie takiego Buga krok domknięcia zapisujesz jako retest techniczny architekta i zamknięcie, zamiast przekazania testerowi. Bug ze zmianą zachowania aplikacji idzie dalej do Piotra zgodnie ze skillem. Od 2026-12-07 wyjątek jest w źródłach skilli `implement-ado-feature-mplrt` (Faza 6, pkt 2, 6 i 7) w `Claude_Skills` (commit 6989990); `fix-devops-bug-mplrt` wycofany 2026-12-20, Bugi MPLRT idą przez implement.
