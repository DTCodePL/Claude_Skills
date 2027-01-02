---
name: primeng-inputnumber-zapis-dopiero-po-blur
description: PrimeNG InputNumber bez zdarzeń keydown (klawiatura Androida) oddaje wartość dopiero przy blur, więc przycisk pod polem dostaje click ze starą wartością; testy z atrapą tego nie widzą
metadata:
  type: project
---

PrimeNG `InputNumber` przy wpisywaniu bez `keydown` (klawiatura ekranowa Androida) oddaje wartość do modelu dopiero przy `blur`. Dotknięcie przycisku zaraz po wpisaniu daje `blur` i `click` bez renderu pomiędzy: kod widzi już nową liczbę, a ekran jeszcze starą kwotę.

**Why:** w Bugu #4251 (2027-01-01) karta mogła zostać obciążona kwotą, której ekran nie pokazał. Ten sam błąd był w zakupie programu i w odnowieniu abonamentu. Testy jednostkowe były zielone; znalazła to recenzja, a potwierdził pomiar prawdziwym dotknięciem.

**How to apply:** gdy przycisk działa na wartości zależnej od `InputNumber` (kwota, liczba sztuk), porównaj wartość z kliknięcia z tą, którą ekran naprawdę pokazał; przy różnicy tylko odśwież ekran. Kolejność zdarzeń sprawdzaj prawdziwym dotknięciem w przeglądarce, nie blokiem `page.evaluate` — ten nie daje czasu na render i ukrywa różnicę. Po znalezieniu takiego błędu szukaj bliźniaczego ekranu. Zobacz [[angular22-pulapki-kody-qr]].
