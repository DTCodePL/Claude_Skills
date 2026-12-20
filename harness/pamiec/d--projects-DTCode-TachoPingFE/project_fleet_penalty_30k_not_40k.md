---
name: project_fleet_penalty_30k_not_40k
description: "Kara dla floty/ITD na publicznych stronach = 30 000 PLN (NIE 40 000); 40 000 to liczba pojazdów, nie kara"
metadata: 
  node_type: memory
  type: project
  originSessionId: 6e033570-013a-4447-aa93-8353055a09bf
---

Maksymalna kara **dla floty / ITD** prezentowana na publicznych stronach TachoPing = **„do 30 000 PLN/zł"**, NIE 40 000 (decyzja testera P. Tuński, bug #1019). 40 000 to inny limit — nie używać dla floty.

Klucze i18n (×4 locale pl/en/uk/ru), wszystkie mają być 30 000:
- `PUBLIC.PENALTIES.PL_AMOUNT` — landing, sekcja „Kary", karta ITD·Polska („do 30 000 PLN")
- `PUBLIC.PENALTIES.PL_DESC` — drabina „…15 000, 20 000, 25 000, aż do 30 000 PLN"
- `PUBLIC.ABOUT.STAT3_VALUE` — strona „O nas" (`/public/o-nas`), kafelek „maksymalna kara dla floty" („do 30 000 zł")

**PUŁAPKA:** `PUBLIC.HERO/URGENCY...URGENCY_FOOTNOTE` zawiera „Blisko **40 000 pojazdów**…" — to LICZBA AUT, nie kwota kary. NIE zmieniać na 30 000.

**Why:** Bug #1019 najpierw zgłoszono odwrotnie (jakoby 30 000 jest za niskie → podnieść do 40 000); zrobiłem fix 30k→40k i pushnąłem (commit c86cf03), po czym tester przepisał buga z korektą kierunku (30 000 jest poprawne) i trzeba było cofnąć + ujednolicić „O nas". Łatwo wpaść w tę pułapkę ponownie.

**How to apply:** Jeśli ktoś prosi o „naprawę zaniżonej kary" do 40 000 — zatrzymaj się i potwierdź; domyślnie kara floty = 30 000. Reverty/re-implementacje na main robione przez izolowany `git worktree` (working tree feat/* bywa brudny WIP). Powiązane: [[feedback_partial_commit_pathspec]].
