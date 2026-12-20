---
name: pomiar-zuzycia-claude-2026-09-28
description: "Co zjadało pulę Claude'a przy limitach okna 5 h (09-26…28) — Opus i długość kontekstu, nie effort; podstawa zmian routingu z 2026-09-28"
metadata:
  node_type: memory
  type: project
  originSessionId: ee750e37-4084-4057-a297-d24389394902
  modified: 2026-09-28T11:20:23.319Z
---

Transkrypty 09-18…28, koszt w cenach API (przybliżenie — abonament nie publikuje wag):

- 4 limity okna 5 h, wszystkie 09-26…28 (po 3,2–4,8 h), każdy w oknie z `wykonawca-opus` (67–96 $/okno); Opus (sesja + `wykonawca-opus`) = 61–74 % kosztu tych okien. Okna 295–317 $ z przewagą Sonneta (09-18, 09-21) limitu nie dobiły → **Opus waży w puli więcej, niż wynika z cen API**.
- Przebieg `wykonawca-opus` średnio 31,7 $, `wykonawca` 14,7 $; 44 % kosztu `wykonawca-opus` to ekrany FE.
- 54–81 % kosztu każdej linii = cache read (ponowne czytanie kontekstu); wyjście 9–18 %. Przebiegi do 700–970 tys. kontekstu po 40–98 $. Sesja architekta średnio ~500–580 tys. kontekstu.

**Why:** na tej podstawie użytkownik przyjął 2026-09-28: architekt `xhigh`, hook limitów [[limity-claude-hook-automatyczny]], Opus tylko pliki z niezmiennikiem, briefy tekstowe domyślnie Spark/Gemini, reguła 15 (długość kontekstu).

**How to apply:** po kilku etapach powtórz pomiar (`claude-okna-5h.py`) i porównaj koszt okna, udział Opusa i maks. kontekst przebiegów z liczbami wyżej; progi hooka koryguj danymi z `~/.claude/limity/historia.jsonl`, nie intuicją.
