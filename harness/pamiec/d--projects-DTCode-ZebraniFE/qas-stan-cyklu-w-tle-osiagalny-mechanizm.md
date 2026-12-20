---
name: qas-stan-cyklu-w-tle-osiagalny-mechanizm
description: Przypadek QAS ze stanem cyklu w tle (sygnał życia, „brak danych”) musi podać mechanizm osiągalny na PRE — zmienna środowiska działa dopiero po ponownym wdrożeniu
metadata:
  type: feedback
---

2026-12-13, PBI #3599 (pigułka Fakturowni): generator napisał warunki „wystawianie wstrzymane (żaden przebieg się nie kończy)” i „Fakturownia odrzuca uwierzytelnienie” — pierwszego nie da się przygotować na PRE, a drugie przy pustej kolejce nic nie daje, bo cykl bez zleceń nie woła Fakturowni i zapisuje udany przebieg. Recenzja Neona złapała to jako P1.

**Why:** cykle w tle często kończą się „sukcesem”, gdy nie mają pracy, a zmienne środowiska PRE (`FAKTUROWNIA_ENABLED`, tokeny) trafiają do kontenera przez `-e` w `deploy-preprod.yml` — sam restart kontenera ich nie przeładuje.

**How to apply:** w briefie generatora QAS dla stanów cyklu w tle podaj mechanizm wprost: co psuje zespół deweloperski (nieważny token + co najmniej jedno zlecenie w kolejce, wyłączona flaga) i że zmiana zmiennej wymaga ponownego wdrożenia BE. Powiązane: [[qas-brief-requirements-zawsze-z-work-itemem]].
