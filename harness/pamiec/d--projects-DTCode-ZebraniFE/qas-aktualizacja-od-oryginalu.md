---
name: qas-aktualizacja-od-oryginalu
description: Aktualizacja istniejących przypadków QA Sphere — generator zaczyna od oryginału i zmienia tylko wskazane zdania; architekt porównuje difflib z context.json przed recenzją
metadata:
  type: feedback
---

Przy Bugu #3612 (2026-12-14) korekta K3 dostała polecenie „skrypty SQL wykonuje zespół deweloperski” dla 12 istniejących przypadków folderu 164. Spark przepisał przy tym kroki 7 przypadków (1544, 1549, 1550, 1553, 1555, 1561, 1563) i zgubił ich cel testu. Wyłapała to dopiero recenzja R4 jako 7× P1, co kosztowało dodatkową rundę K4 i recenzję Sola `high`.

**Why:** generator traktuje `updates[]` jak nowy przypadek i pisze go od zera, chyba że brief każe inaczej. Sam `qas.py lint` tego nie widzi, a `context.json` ma treść oryginałów, więc różnicę da się policzyć automatycznie.

**How to apply:**
- Brief aktualizacji: „Zacznij od dosłownej treści oryginału z `context.json`. Zmień wyłącznie zdania z listy X. Reszta kroków, danych i wyników zostaje bajt w bajt.”
- Przed recenzją porównaj `updates[]` z `existing[]` przez `difflib` (skrypt w scratchpadzie sesji: `qas-diff-updates.py`). Każda różnica spoza listy wraca do autora bez wysyłania do recenzenta.

Powiązane: [[qas-context-bez-tresci-przypadkow]], [[qas-zgoda-na-removed-to-nie-nakaz-retire]].
