---
name: ado-stan-przed-zapisem
description: Przed zmianą stanu buga albo PBI w ADO odczytać bieżący stan; Piotrek retestuje zaraz po wdrożeniu na PRE, także pozycje In Progress
metadata:
  type: feedback
---

Tuż przed ustawieniem „Ready for tests” odczytaj bieżący stan, tag QA i komentarze (`ado-wi.py`), a zapis rób z `test /rev`. Pozycję w Done albo z nowym QA-PASS zostaw bez zmiany stanu i przypisania.

**Why:** 2026-12-10 Piotrek przetestował #3431, #3433 i #3437 ok. 40 min po wdrożeniu FE 0.28.1 na PRE, gdy były jeszcze In Progress, i ustawił Done. Sześć minut później zbiorczy zapis cofnął je do Ready for tests i trzeba było je przywracać.

**How to apply:** każde domknięcie zadania MPLRT, zwłaszcza gdy między wdrożeniem a zapisem w ADO była brama QA Sphere. Zobacz też [[retest-techniczny-bez-testera]].
