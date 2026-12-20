---
name: project_p24_site_verification
description: Przelewy24 website-verification requirements and where each is implemented in TachoPingFE
metadata: 
  node_type: memory
  type: project
  originSessionId: 1527eb0f-619f-44fa-a28a-2a7db6720256
---

Przelewy24 weryfikuje stronę www przed uruchomieniem płatności (panel → „Przekaż do weryfikacji"). Oficjalna checklista: https://www.przelewy24.pl/centrum-pomocy/sprzedaje-z-przelewy24/weryfikacja-sklepu-internetowego/jakie-warunki-musze-spelnic-sklep-byl-zweryfikowany-pozytywnie

Wymagania i gdzie spełnione w kodzie (wszystko i18n w pl/en/uk/ru):
- **NIP 10 cyfr w stopce** + **telefon** — `PUBLIC.FOOTER.NIP` / `PUBLIC.FOOTER.PHONE` (Tel.: +48 509 367 237, klikalny `tel:`), public-footer.html. Telefon zawsze renderowany (Cloudflare obfuskuje tylko maile — patrz [[project_cloudflare_email_obfuscation_hydration]]).
- **Termin reklamacji** — Regulamin §7 (`PUBLIC.TERMS.S6_TEXT`): rozpatrujemy do **30 dni**, kanał e-mail + telefon.
- **Prawo odstąpienia + wzór oświadczenia** — Regulamin §6 (`PUBLIC.TERMS.WITHDRAWAL_*`): 14 dni, wzór formularza. Sekcje Regulaminu renumerowane na §1–§8 (withdrawal=§6, reklamacje=§7, końcowe=§8).
- **Klauzula operatora PayPro SA** — doklejona do Regulaminu §4 (`PUBLIC.TERMS.S4_TEXT`): „Operatorem kart płatniczych jest PayPro SA Agent Rozliczeniowy, ul. Pastelowa 8, 60-198 Poznań, … KRS 0000347935, NIP 7792369887, REGON 301345068."
- **Flagi metod płatności w stopce (każda podstrona, Visa+Mastercard obowiązkowe przy kartach)** — `public/images/payment-methods-przelewy24.png` (Apple Pay/Google Pay/BLIK/Visa/Mastercard) w slim białej „pigułce" `.footer-payments__pill` + caption `PUBLIC.FOOTER.PAYMENTS_CAPTION`. Asset = WYCIĘTY pierwszy rząd logo z oficjalnego `flagi.zip` (P24 „Do pobrania" → Materiały graficzne, `flagi_bez_tla/..._1`), 720px. UWAGA: pełny grid 28 banków w dużej białej karcie wyglądał źle — kompaktowy pasek kluczowych marek jest właściwym UI.
- Checkbox akceptacji Regulamin+Polityka w koszyku — już był: buy-form.html (`termsAccepted`).

Maile od P24 z „komentarzem pracownika" wskazują konkretne braki — adresować punktowo, potem „Przekaż do weryfikacji". Regulamin nadal ma `DRAFT_NOTICE` (do potwierdzenia przez prawnika). Patrz też [[project_przelewy24_integration]].
