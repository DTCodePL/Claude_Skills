---
name: airulesversions-ui-save-drift
description: AiRulesVersions numer dryfuje przez zapisy z UI Ustawień; MAX(VersionNo) bywa wyższy niż sekwencja committed migracji
metadata: 
  node_type: memory
  type: project
  originSessionId: 48a0e440-5979-44ec-b04c-b2335903641f
---

Zapis reguł z **UI Ustawień** (`SaveAiClassificationPrompts`) wstawia nowy wiersz do `AiRulesVersions` (pełny RulesSnapshot JSON) — **poza** sekwencją migracji `Script000NN`. Dlatego live `MAX(VersionNo)` może przewyższać liczbę committed-migracji reguł, a docs (mapujące skrypt→wersja) się rozjeżdżają.

Zaobserwowane 2026-07-12: PROD i lokalny dev miały `MAX(VersionNo)=9`, gdzie **v9 = zapis z UI z 2026-07-12** (pełny snapshot), mimo że committed skrypty sięgają tylko v8 (`Script00036`). N2 przy tym niezmienione (= tekst Script00036).

**Jak to wpływa na migracje reguł:** bump używa `ISNULL(MAX(VersionNo),0)+1`, więc na bazie z UI-save'em nowa migracja ląduje o 1 wyżej niż sugeruje docs (`Script00041` = v10 na prod/dev, ale v9 na czystej bazie migrate-only). Renderer (`LevelRulesRenderer.cs:32`) bierze `MAX(VersionNo)` → atrybut `wersja`.

**Why:** żeby nie zakładać ślepo „kolejny numer po ostatnim skrypcie" — trzeba sprawdzić realny `MAX(VersionNo)` w docelowej bazie i wyjaśnić ewentualne UI-save'y w docs.
**How to apply:** przed migracją reguł: `SELECT MAX(VersionNo), (SELECT LEFT(SnapshotJson,60) FROM AiRulesVersions WHERE VersionNo=MAX...)` na PROD (`uz_readonly`) — patrz [[mikrus-prod-db-access]]. Nie klobruj UI-save'a: migracja tyka tylko swoją bramkę. Powiąż z [[ustawozerca-ai-pipeline-progress]] i regułami [[eurlex-implementation-plan-pbi1261]].
