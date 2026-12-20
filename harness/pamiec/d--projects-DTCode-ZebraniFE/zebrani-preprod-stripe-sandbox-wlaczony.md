---
name: zebrani-preprod-stripe-sandbox-wlaczony
description: "Od 2026-10-12 pre-prod płaci prawdziwym Stripe w trybie testowym (Zebrani sandbox), webhook we_1UDeuj… → pre.zebrani.pl; ten sam sandbox co lokalnie — siatka #2705 zwraca cudze zakupy między środowiskami"
metadata:
  node_type: memory
  type: project
  originSessionId: 5bce482d-ca3a-444c-92d4-01cebac7c937
  modified: 2026-10-19T09:53:35.762Z
---

Od 2026-10-12 (zgoda Damiana: „to jest sandbox zebranych, więc możesz użyć go na pre”) pre-prod działa na **prawdziwym Stripe w trybie testowym**, konto `acct_1UDUejFm99VR2IMy` („Zebrani sandbox”), a nie na atrapie `StripeGatewayStub`. Środowisko GitHuba `PreProd` w ZebraniBE ma `STRIPE_ENABLED=true` i `STRIPE_PUBLISHABLE_KEY`, a sekrety `STRIPE_SECRET_KEY` i `STRIPE_WEBHOOK_SECRET` należą do tego konta (zweryfikowane fragmentem identyfikatora konta w kluczu, bez drukowania). Webhook `we_1UDeujFm99VR2IMy0RTGqCjX` („zebrani-pre-prod”) wskazuje `https://pre.zebrani.pl/api/payments/webhook` i słucha 4 zdarzeń: `checkout.session.completed|expired|async_payment_failed` i `invoice.paid`. Do 2026-10-12 wskazywał `https://zebrani.pl/…` (prod nie istnieje), stąd 404 i mail Stripe o wyłączeniu endpointu.

Skutki: `/kup` na PRE tworzy konto po płatności kartą `4242…`, a Payment Element (zakup z konta, zmiana metody płatności, zaległości) się wczytuje. Przypadki QA Sphere i komentarze testerskie pisane pod atrapę na PRE są nieaktualne.

W trybie testowym Stripe.js dokleja do `body` pływającą ramkę „Ramka narzędzi programisty Stripe” z napisem `stripe ›`: `position:fixed`, prawy dolny róg, `z-index:99999`, nad arkuszem menu na telefonie; `keyMode=test`, nie da się jej zamknąć. Nie jest defektem aplikacji. Przypadki QA Sphere #2705 to opisują. Pole karty w `browser-check` matrix (zrzut `fullPage`) wychodzi puste, jeśli ramka leży poza pierwszym widokiem. To artefakt zrzutu, nie błąd: dowodem jest zrzut po przewinięciu do pola albo `find 'Numer karty'` w ramce. Zablokowanie skryptu operatora w Playwright CLI: `route "https://js.stripe.com/**" --status=404` przed wejściem na stronę.

**Subskrypcje z czasów atrapy (2026-10-19).** 50 subskrypcji założonych na PRE przez atrapę (`SubscriptionId` 5–54, konta `@example.com`, 25.09–03.10) miało sztuczne `sub_stub_…`. Cykl uzgadniający #2473 pytałby o nie Stripe co 15 minut, a po dobie podniósłby alarm. Za zgodą Damiana dostały `ProviderSubscriptionId = NULL`, jak 4 konta demo. Cykle lustra, zaległości i odnowień pomijają NULL, a konta i programy działają dalej. `ProviderCustomerId` dalej ma `cus_stub…`. Ponowny zakup z takiego konta przez Stripe może się na tym wyłożyć — to nie defekt kodu.

**Why:** lokalny BE używa tego samego sandboxa. Siatka bezpieczeństwa zakupu z konta (#2705, `AccountProgramPurchaseInvoicePaidEventProcessor.RunSafetyNetAsync`) anuluje subskrypcję i zwraca płatność, gdy `invoice.paid` z `kind=account-program-purchase` nie ma próby ani subskrypcji w jej bazie. Lokalny zakup trafia więc webhookiem na PRE i PRE go zwraca. Lokalny `stripe listen --events invoice.paid` dostaje też zdarzenia PRE i lokalny BE zwraca zakupy z PRE.

**How to apply:** zanim zrobisz lokalny zakup #2705 albo puścisz `stripe listen`, pamiętaj o tym skutku ubocznym. **Decyzja Damiana 2026-10-12: zostaje jak jest** — bez osobnego sandboxa i bez znacznika środowiska w kodzie. Nie proponuj tego ponownie bez nowego powodu. Lokalny dowód zakupu z konta: licz się ze zwrotem przez PRE (subskrypcja w Stripe anulowana, lokalna baza nadal ją ma). Sekretu webhooka nie wymieniamy, mimo że był wklejony na czacie (sandbox). Zakup testowy na PRE robisz świeżym kontem (SMS `111111`), nigdy kontem demo. Zob. [[zebrani-stripe-konto-testowe]], [[zebrani-konta-demo-w-skryptach-seed]].
