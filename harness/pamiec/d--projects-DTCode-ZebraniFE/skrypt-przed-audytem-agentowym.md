---
name: skrypt-przed-audytem-agentowym
description: Sprawdziany mechaniczne pisz PRZED audytem agentowym - łapią klasę błędów, której agenty nie widzą
metadata:
  type: feedback
---

Przy projekcie bazy Zebrani pięć rund audytu agentowego (ok. 8,4 mln tokenów) **przeoczyło**
cztery martwe identyfikatory dokumentów, nieistniejącą nazwę tabeli w nocie i przekręcony
cytat z reguły. Dwudziestolinijkowy skrypt znalazł je wszystkie w kilka sekund, za zero tokenów.

**Dlaczego:** agenty są dobre w wykrywaniu **sprzeczności między zdaniami** — czytają dwa
miejsca i widzą, że nie mogą być prawdziwe naraz. Są słabe w **integralności odniesień**:
`UI-PUBLICZNE-ZARZADZANIE-ZGODAMI-COOKIES` wygląda wiarygodnie i przeżyło pięć czytań, bo
weryfikacja wymaga porównania z metryczkami 300 plików, a nie zrozumienia zdania.

**Jak stosować:** zanim wydasz choćby jednego agenta na audyt artefaktu, napisz sprawdziany
na to, co jest policzalne albo odszukiwalne: istnienie każdej nazwy w rzeczywistym inwentarzu,
unikalność, zgodność liczb w prozie z liczbą pozycji, **cytaty wobec pełnego korpusu źródeł**
(ten ostatni uderza w [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]]). Dopiero
resztę oddaj agentom. Odwrotna kolejność kosztuje wielokrotnie więcej i i tak zostawia luki.
