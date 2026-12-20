---
name: ado-komentarz-uwagi-architekta-dla-testera
description: "Komentarz domknięcia Buga w ADO może nieść uwagi architekta dla testera (metoda retestu, artefakt automatu, ryzyko resztkowe) zamiast osobnej decyzji właściciela"
metadata:
  type: feedback
---

Właściciel (2026-12-20, fala 2 pakietu Bugów): „Możesz też w komentarzu przekazywać swoje uwagi itd” — w komentarzu domknięcia Buga dla Piotra wolno pisać własne uwagi architekta, nie tylko dowód poprawki.

**Why:** Część ustaleń dotyczy sposobu testowania, nie kodu (np. automat Playwright z `locator.click()` przewija do pierwotnego miejsca przyklejonego przycisku i daje fałszywy FAIL; Bug nieodtworzony obecnym kodem; ryzyko, którego automat nie sprawdzi). Takie rzeczy rozstrzyga tester w reteście, więc nie trzeba z nimi czekać na decyzję właściciela na bramie.

**How to apply:** W komentarzu pieczętującym dopisz krótką sekcję „Uwagi do retestu”: co zmierzono i jak, czym różni się od metody ze zgłoszenia, jak sprawdzić (ręcznie / `page.mouse.click` po współrzędnych / dotyk), znane ryzyko resztkowe. Decyzje produktowe i zmiana zakresu nadal idą do właściciela. Powiązane: [[zebrani-domena-ado-platnosci-indeks]].
