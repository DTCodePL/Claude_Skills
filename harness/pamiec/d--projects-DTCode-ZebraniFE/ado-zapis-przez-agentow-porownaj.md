---
name: ado-zapis-przez-agentow-porownaj
description: Agent zapisujący długie opisy do ADO przepisuje tekst ręcznie i robi literówki; po zapisie zawsze porównaj odczyt ze źródłem słowo po słowie
metadata:
  type: reference
---

2026-12-29 czterech agentów `mechanik` zapisało 40 pól w Azure DevOps. Jeden wpisał „minÄłł” zamiast „minął”, drugi „Ośniadania” zamiast „Śniadania”. Wszystkie zapisy zwróciły kod 200.

**How to apply:** po zapisie pobierz pola przez `get_batch` i porównaj słowa ze źródłem. ADO dokłada spacje przed znacznikami zamykającymi, więc trzeba je pominąć. Każde zadanie daj tylko jednemu agentowi, inaczej zapisy pól wejdą sobie w drogę. Wzór skryptu: `D:\projects\DTCode\_robocze\zebrani-audyt-nowe-zasady\ado\porownaj2.py`.
