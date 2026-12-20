---
name: playwright-locator-click-przewija-przyklejone
description: Playwright locator.click()/hover() na przycisku w przyklejonym pasku przewija stronę do 0 przed kliknięciem — fałszywy wynik w pomiarach scrollY
metadata:
  type: reference
---

`locator.click()` i `locator.hover()` wołają najpierw `scrollIntoViewIfNeeded`; dla elementu w kontenerze `position: sticky` Chromium przewija dokument do miejsca elementu w układzie (zwykle na górę), zanim aplikacja zareaguje. Pomiar „otwarcie szuflady/nakładki zeruje scrollY” bywa przez to artefaktem. Zmierzone 2026-12-12 (paczka #3462, bugi 2433/3146/2674): przy otwarciu zerowanie było artefaktem, przy zamknięciu — prawdziwym błędem bazy (naprawionym przez przywracanie pozycji w LoggedLayout).

**Why:** jeden pomiar `locator.click()` po poprawce dał fałszywy „FAIL” i kosztował dwa przebiegi diagnozy.

**How to apply:** w briefach BEFORE/AFTER dotyczących przewijania z przyklejonymi przyciskami każ klikać `page.mouse.click(x, y)` albo klawiaturą (fokus + Enter), nigdy `locator.click()`/`.hover()`; zawsze mierz bazę (kod sprzed poprawki) tą samą metodą. Powiązane: [[angular-primeng-testy-indeks]].
