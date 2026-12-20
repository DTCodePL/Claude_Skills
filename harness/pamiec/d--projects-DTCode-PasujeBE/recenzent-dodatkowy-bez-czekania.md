---
name: recenzent-dodatkowy-bez-czekania
description: "Gdy recenzent dodatkowy ma limit, nie czekaj godzinami — od razu daj dostępnego recenzenta innej rodziny"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 27e5b39e-4b22-45f6-8b41-cfab487b27ac
  modified: 2026-11-26T14:29:56.745Z
---

Gdy recenzent dodatkowy (od 2026-12-20 Gemini Helium `xhigh` na koncie B, a przy blokadzie B Neon `high` na A; wcześniej Carbon) dostaje 429, nie planuj przebiegu po resecie, który jest za kilka godzin. Od razu daj tę recenzję innemu dostępnemu recenzentowi z innej rodziny niż autorzy, np. drugiemu kontu Gemini albo Solowi `high` przy zapasie Codexa, i nie wstrzymuj bramki.

**Why:** 2026-11-26, Tricount koszty wysyłki: Carbon wyczerpał okno 5 h konta A na pełnym diffie z testami. Zaplanowałem go na reset po 2 h, a właściciel napisał: „użyj czegoś innego niż Carbona zamiast czekać 2h”.

**How to apply:** odstępstwo od kolejności z reguły 13 (zastępca biegnie równolegle z bramką Sol) zapisz w rejestrze routingu. Recenzentowi dodatkowemu dawaj diff samego kodu produkcyjnego (bez testów) i zakaz subagentów, żeby nie zjadł puli konta. Zob. [[pasuje-wdrozenie-pre-i-prod]].
