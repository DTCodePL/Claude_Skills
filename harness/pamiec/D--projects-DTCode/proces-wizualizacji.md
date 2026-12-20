---
name: proces-wizualizacji
description: Jak robimy wizualizacje stron dla klientów DTCode i gdzie są instrukcje; czytaj przed każdą makietą
metadata:
  type: feedback
---

Wizualizacje robimy według `D:\projects\DTCode\Dokumentacja\Wizualizacje\Instrukcje\Tworzenie-wizualizacji.md`. Decyzje właściciela z 2026-12-11:

- najpierw klikalny podgląd HTML z 5 różnymi kierunkami, wybór na sekcję;
- PrimeNG i PrimeIcons, licencja z ZebraniFE albo DTCodeFE;
- makieta to bardzo prosta aplikacja Angulara bez logiki, zrobiona jak najszybciej;
- każdy tekst musi przejść kontrolę ortografii i gramatyki (w szablonie `npm run build` blokuje błędy);
- każdy klient ma folder `Wizualizacje/<Klient>/`, a wynik HTML w podfolderze `wizualizacja/`.

Skill `/wizualizacja` prowadzi cały przebieg. Źródło: `Claude_Skills/wizualizacja/SKILL.md` (repo publiczne, bez danych klientów), loader w `~/.claude/skills/wizualizacja`. Właściciel podaje dane klienta i nie chce pytań przed podglądem.

**Why:** właściciel chce wybierać wizualnie, a nie po opisie, i nie chce makiet wyglądających na wygenerowane.
**How to apply:** nie pytaj o kierunek opisem stylów, tylko pokaż podgląd. Powiązane: [[dtcode-ai-slop-definicja]], [[feedback-szablon-premium-wizualizacji]].
