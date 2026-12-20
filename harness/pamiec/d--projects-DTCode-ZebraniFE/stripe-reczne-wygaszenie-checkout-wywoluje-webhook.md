---
name: stripe-reczne-wygaszenie-checkout-wywoluje-webhook
description: "Ręczne POST /checkout/sessions/{id}/expire wysyła checkout.session.expired i nie zmienia expires_at — własne wygaszenie konkuruje z webhookiem i odczytem stanu"
metadata:
  node_type: memory
  type: project
  originSessionId: 21bb45d2-70d2-44e0-b6cf-37b739074a04
  modified: 2026-11-03T15:47:02.290Z
---

Ręczne wygaszenie sesji Stripe Checkout (`POST /v1/checkout/sessions/{id}/expire`) **wysyła webhook `checkout.session.expired`**, a `expires_at` zostaje bez zmian (sandbox, 2026-11-03, PBI #2864). Stripe nigdy nie wygasza sesji sam przed `expires_at`, więc zdarzenie z `created < expires_at` oznacza wygaszenie na nasze żądanie. Oba znaczniki pochodzą z zegara Stripe, więc nie ma problemu rozjazdu zegarów.

**Why:** plan PBI #2864 założył, że webhook i ścieżka przerwania nie kolidują. Wyścig (własne wygaszenie → webhook zamyka zlecenie jako EXPIRED przed zapisem CANCELLED) wykrył dopiero wykonawca. Recenzja R1 znalazła potem ten sam wyścig w odczycie stanu zlecenia (druga karta). Reguła siedzi teraz w `INT-PLATNOSCI-CYKLICZNE`, rewizja 2026-11-03.

**How to apply:** przy każdej zmianie, która woła `expire` (przerwanie, zastąpienie zlecenia, koniec subskrypcji), w planie wypisz wszystkie ścieżki zamykające zlecenie: handler, procesor webhooka, odczyt stanu (`Refresh…`) i cykl uzgadniania. Rozstrzygnij, która z nich zapisuje wynik. Powiązane: [[stripe-unpaid-szkic-nowego-okresu]], [[stripe-wlasny-harmonogram-ponowien]].
