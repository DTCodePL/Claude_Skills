---
name: spark-max-domyslny-ocena
description: Spark domyślnie na max od 2026-10-12 (decyzja Damiana) — punkt odniesienia i ocena po 10–15 briefach Sparka na max
metadata:
  node_type: memory
  type: project
  originSessionId: b5072f54-2e03-46e8-b7bd-44a50294d808
  modified: 2026-10-14T21:40:22.394Z
---

Od 2026-10-12 `max` jest domyślnym effortem Sparka we wszystkich rolach
(reguła 8 globalnego `CLAUDE.md`, wrapper `-Effort max`). Niższy effort tylko
z uzasadnieniem w briefie. Pliki niezmiennika high-stakes zostają przy
`wykonawca-opus`; Spark `max` pisze je tylko w wyjątku CZERWONEGO.

**Why:** Damian: „w ogóle nie dobijamy do limitów Sparka, więc jest miejsce
na poprawę jakości”. Sprawdzone: 649 przebiegów z 09-21…10-11 bez komunikatu
limitu (dwa 402 „Billing verification failed” to przejściowa weryfikacja
płatności). AA: TB4 `max` 0,333 wobec `xhigh` 0,167, II 48,1 wobec 45,1,
~17 % więcej tokenów, ale ~2× wolniej (110 wobec 224 tok/s).

**How to apply:** po 10–15 briefach Sparka na `max` policz w rejestrze rundy
korekty z wykonania (bez rund z winy specyfikacji) i czas do akceptacji.
Porównaj z przeglądem 1: `xhigh` 0,58, `high` 0,35 rundy z wykonania na brief.
Mediana przebiegu z zapisem: `high` 4 min, `xhigh` 9 min. Wynik zgłoś Damianowi.
Pierwszy komunikat limitu Sparka oznacza ponowną kwalifikację wg reguły 2,
a nie automatyczny powrót do `xhigh`.

**Pierwszy limit — już tego samego dnia (2026-10-12, ok. 12:25Z).** Po
~kilkunastu przebiegach `max` w PBI #2705 (wykonawcy F1a/F1b/F4, recenzje B1a/B1b,
audyt SCSS) wrapper dostał 429 „quota exhausted” z resetem 14:27Z (~2 h okna).
Ponowna kwalifikacja: brief zapisu → `wykonawca` Sonnet `high`, recenzje high-stakes
czekały na reset (jedyna kwalifikująca się linia). Wniosek do przeglądu: na `max`
pula Sparka JEST ograniczeniem przy dniu z wieloma przebiegami — liczba 649 bez
limitu dotyczyła `xhigh`/`high`. Zgłoś Damianowi przy bramie #2705 (reguła 8 mówi
„pula nie ogranicza”).

**Zamknięta przed progiem 2026-10-14:** domyślnym modelem linii (teraz „Muse”) został
Wonder Full `max` — zob. [[muse-wonder-dostepny-power-usage]]. Briefy Sparka `max`
z 2026-10-12…14 zostają punktem odniesienia dla oceny Wondera Full. Po zmianie planu
na Power Usage do 2026-10-14 było 114 przebiegów Sparka bez limitu; jedyny 429 był
przed zmianą planu.

Powiązane: [[proba-testera-haiku]] (stały recenzent też Spark `max`).
