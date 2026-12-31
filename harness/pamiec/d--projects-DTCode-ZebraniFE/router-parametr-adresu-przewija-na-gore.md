---
name: router-parametr-adresu-przewija-na-gore
description: Zmiana samego parametru adresu (np. ?konto=) przewija stronę na górę; trzeba scroll:'manual' i pomiaru w przeglądarce
metadata:
  type: project
---

W ZebraniFE router ma włączone przywracanie przewijania, więc `router.navigate` zmieniające tylko parametr adresu (otwarcie albo zamknięcie karty nad listą) przewija stronę na górę. Wykryte przy #4119 (2026-12-31): test fokusu był zielony, żaden z recenzentów tego nie zgłosił.

**Why:** kryteria „powrót w to samo miejsce” dotyczą też pozycji listy, a testy jednostkowe jej nie widzą.

**How to apply:** nakładka sterowana parametrem adresu dostaje `scroll: 'manual'` w każdym `router.navigate`; pozycję `scrollY` przed i po mierzysz w przeglądarce na telefonie i komputerze, zgodnie z [[playwright-locator-click-przewija-przyklejone]].
