---
name: pasuje-prosty-projekt
description: "Pasu.je (PasujeFE/PasujeBE) to prosty projekt — bez Figmy, Azure DevOps i QA Sphere; migracja sklepu PHP DTCodePL/pasu-je na Angular + .NET"
metadata:
  node_type: memory
  type: project
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-17T22:24:34.370Z
---

Pasu.je to sklep i konfigurator korków spryskiwaczy; stary kod w PHP to prywatne repo `DTCodePL/pasu-je` (gałąź `preprod`, Azure CI). Od 2026-11-17 migrujemy go do `DTCodePL/PasujeFE` (Angular 22) i `DTCodePL/PasujeBE` (.NET 10), wzorując się na architekturze Zebrani.

Decyzja właściciela (2026-11-17): „Pasuje idzie bez Figmy, ADO i QAS. To jest prosty projekt.”

**Why:** właściciel chce lekkiego procesu — bez pozycji ADO, przypadków QA Sphere i makiet Figmy.

**How to apply:** nie twórz PBI/Bugów w ADO, nie wymagaj numeru PBI w commitach ani gałęziach, nie generuj testów QA Sphere, nie szukaj makiet w Figmie (bramka Figmy nie dotyczy). Plan i briefy trzymaj proporcjonalne do prostego projektu. Szkielet startowy: same podstawowe strony, bez logowania i rejestracji.
