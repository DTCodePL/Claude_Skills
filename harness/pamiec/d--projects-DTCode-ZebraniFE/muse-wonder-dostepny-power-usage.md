---
name: muse-wonder-dostepny-power-usage
description: "Linia Muse od 2026-10-25: Wonder BARDZO drogi (bez trybu contributor) — Full tylko high-stakes, limit 3/dzień i 10/tydz. (wrapper); Wonder 1.0 bez archetypu; reszta Spark 1.3 contributor (tani); tydzień ≈ 21 Full ≈ 190 Spark"
metadata:
  node_type: memory
  type: project
  originSessionId: 3cd09daa-7aab-4c61-8886-de89a6c1006b
  modified: 2026-12-20T17:43:50.362Z
---

**Od 2026-10-25 linia Muse ma dwa szczeble kosztu, bez pośredniego** (reguła 8 globalnego `CLAUDE.md`): Spark 1.3 contributor ~0,5 % tygodnia na przebieg, Wonder ~5 %. Wonder Full `max` tylko wyjątek CZERWONEGO i recenzja fali plików niezmiennika high-stakes, w limicie **3 przebiegi Wondera na dzień i 10 na tydzień** (egzekwuje wrapper; do 2026-11-01 było 2/6; Full i 1.0 razem, z przerwanymi); po limicie recenzja → Sol `high` albo następny dzień. Wonder 1.0 bez archetypu (liczony jak Full). Spark 1.3 `max` — cała reszta, także QA Sphere w funkcji high-stakes i recenzja średniej stawki; Spark `high` — `pwcli`, PRE, ADO.

**Cennik (zrzut Damiana 2026-10-25, za 1M cache/wejście/wyjście):** Wonder 1.0 tylko standard 0,20/4,00/20,00 $ — tryb contributor „Not available”, choć katalog i `model_completed.model` podają `-contributor`; Spark 1.3 contributor 0,002/0,10/0,20 $ (standard 0,15/1,25/4,25 $). Wondera Full w cenniku brak.

**Kalibracja puli (`token-report.py`, dwa wyczerpania):** tydzień 12.10 = 110 Spark `max` (734 mln tok.) + 5 Full (44 mln); tydzień 19.10 = 21 Full (100 mln; 16 udanych + 5 przerwanych) → token Full ≈ 13× Sparka, tydzień ≈ 21 Full ≈ 190 Spark `max`. Wg cennika byłoby ~60× — pula liczy łagodniej albo Full tańszy od Wondera 1.0 (nie rozstrzygnięte). „21 przebiegów” z wypowiedzi Damiana to Wonder **Full**, nie Wonder 1.0 (ten miał tylko sondę).

**KOREKTA 2026-11-01 (pomiar sesji Muse w WSL, `model_completed.usage`, wycena po cenniku wyżej):** pula padła przy 40,3 $ (tydz. 19.10, sam Wonder) i 45,5 $ (tydz. 26.10: Wonder 39,5 $ z 17 przebiegów + Spark 6,0 $ ze 188) → tydzień ≈ 40–46 $, okno 5 h ≈ 13–14,5 $. **Wonder Full ≈ 2,3 $ na przebieg (≈ 5 % tygodnia), Spark `max` ≈ 0,03 $ (≈ 0,07 %), czyli ~70× taniej, nie 10×.** Kalibracja „tydzień ≈ 190 Spark” pochodzi z 12.10 — dnia zmiany planu (pula padła wtedy przy ~22 $) — i zawyża Sparka ~7×. Muse umiera od Wondera; limit z reguły 8 nie był egzekwowany (21 i 17 przebiegów/tydz., 29.10 dziesięć jednego dnia po CZERWONYM Claude'a). n = 2 tygodnie; reguła 8 w CLAUDE.md jeszcze NIE poprawiona (czeka na decyzję Damiana). Odczyt zapasu: `muse usage --json` (Muse 1.4.14). Zob. [[pule-silnikow-pomiar-2026-11-01]].

**Why:** Damian 2026-10-25: „muse-wonder-1.0 jest BARDZO drogim modelem, możemy go używać, ale musimy robić to racjonalnie, bo 21 przebiegów zabiło nasz tygodniowy limit. A za to Spark 1.3 contributor jest bardzo tanim modelem”. Wcześniej (2026-10-20) „wypłaszczyć… używać rozumowania tylko tam, gdzie trzeba”. Full zarabia tylko w recenzjach plików niezmiennika (potwierdzone P1); jako autor dawał to samo co Spark `max` za ~10× puli.

**How to apply:** przed parą Wonder sprawdź liczniki wrappera (polecenie w skillu `external-workers`) wobec limitu 10/3; kalibrację kosztu (3 % / ~70 Sparków) czytaj z reguły 8; brief Wondera tylko z diffem plików niezmiennika i specyfikacją (przebieg Full 4,8–8,8 mln tokenów); Spark zawsze z `-contributor`. Rejestr: „Przegląd 3 linii Muse — 2026-10-25”. Zob. [[workerzy-indeks]].
