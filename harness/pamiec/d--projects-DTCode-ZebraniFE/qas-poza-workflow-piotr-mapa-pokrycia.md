---
name: qas-poza-workflow-piotr-mapa-pokrycia
description: "TWARDE od 2026-12-22: QA Sphere poza domyślnym przebiegiem we wszystkich projektach — Piotr z niego nie korzysta, ma własną mapę pokrycia; w ADO dostaje „Co sprawdzić”"
metadata:
  node_type: memory
  type: feedback
---

Właściciel zdecydował 2026-12-22: nie tworzymy, nie aktualizujemy i nie oznaczamy przypadków w QA Sphere przy PBI ani Bugach, w żadnym projekcie. Skill `qasphere-test-generator` i `qas.py` działają tylko na jego wyraźne polecenie. Istniejących ok. 2,5 tys. przypadków nie sprzątamy.

**Why:** Piotr (tester) napisał, że w ogóle nie używa QA Sphere, także w Zebranych, i trzyma się własnej mapy pokrycia. Przypadki nie miały czytelnika, a kosztowały przy każdym zadaniu generator, recenzję, korekty i osobną bramę.

**How to apply:**
- W planie i pliku kroków nie ma kroków QA Sphere. Komentarz dostępności w ADO ma sekcję „Co sprawdzić” (3–6 punktów, pisze architekt, bez workera i recenzji) — Faza 6, pkt 3.
- Gdy inny plik albo pamięć każe zrobić przypadki QAS, ta decyzja jest nowsza.
- Pułapki narzędzia zostają w [[qasphere-indeks]] na wypadek polecenia. Uwagi dla testera: [[ado-komentarz-uwagi-architekta-dla-testera]].
