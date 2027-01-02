---
name: podglad-html-otworz-w-chrome
description: "Podgląd w pliku HTML zawsze otwieram właścicielowi w Chrome i piszę, że jest otwarty; każdy podgląd ma przycisk „Kopiuj wybór” z tekstem do wklejenia"
metadata:
  type: feedback
---

Gdy pokazuję właścicielowi podgląd w lokalnym pliku HTML, sam otwieram go w Chrome i piszę, że jest otwarty do podglądu. Każdy podgląd ma przycisk „Kopiuj wybór”, który odczytuje zaznaczone wybory i daje tekst do wklejenia w rozmowie.

**Why:** 2026-12-31. Zintegrowana przeglądarka VS Code nie otwiera plików spoza zaufanych folderów (np. `_robocze`, scratchpad): „strasznie irytuje mnie, że muszę ten plik html znaleźć na dysku i otworzyć”. O przycisku: „każdy podgląd ma mieć opcję skopiowania moich wyborów”.

**How to apply:** pełna reguła i polecenie są w `Claude_Skills/harness/CLAUDE.md` › „Praca architekta” (obowiązuje wszystkie projekty). Obrazy wariantów nadal idą przez `SendUserFile`: [[wybor-wygladu-obrazy-nie-ascii]]; miejsce plików: [[pliki-pracy-w-robocze]].
