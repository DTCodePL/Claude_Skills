---
name: zebrani-adres-w-stripe-po-porzuceniu-odrzucone
description: "Właściciel odrzucił (2026-12-23) usuwanie adresu e-mail ze Stripe po porzuconym zakupie publicznym (#4090); wyniki próby Stripe Checkout"
metadata:
  type: project
---

Właściciel uznał PBI #4090 za zbędny (2026-12-23): „Ten feature jest zbędny. To nie nasz problem, że jego email został tam. Może zawsze prosic stripe o usuniecie”. PBI i taski #4091–#4096 mają stan Rejected.

**Why:** koszt przebudowy strony Kup jest nieproporcjonalny do problemu, a prostsze warianty go nie usuwają. Próba w trybie testowym Stripe (2026-12-23):
- `customer_email` zostaje w wygasłej sesji Checkout; usunięcie albo wyczyszczenie klienta tego nie zmienia (`customer_details.email`).
- Sesja bez adresu: Stripe pyta sam. Zwykła rezygnacja nic nie zostawia, ale po odrzuconej karcie adres zostaje w sesji, u klienta, w obciążeniu i w zdarzeniach. `prefilled_email` w linku sesji nie działa.
- Tylko ścieżka jak w zakupie z konta (Payment Element) nie zostawia adresu; sprawdzone wyłącznie przez API.
- Redaction Jobs: 404, konto nie ma dostępu do wersji zapoznawczej.

**How to apply:** nie proponuj tego ponownie i nie zgłaszaj w audytach prywatności jako luki do naprawy w kodzie. Prośbę o usunięcie danych obsługuje się pojedynczo. Konto testowe: [[zebrani-stripe-konto-testowe]].
