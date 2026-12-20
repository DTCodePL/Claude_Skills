---
name: project_ga4_server_side_purchase_1220
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: bedad020-bb13-429f-a2bc-b7bc59ce51b1
---

PBI #1220 (Feature #1215 „Faza 1 — tracking lejka"): serwerowe zdarzenie GA4 `purchase` wysyłane z webhooka Stripe przez Measurement Protocol. Zaimplementowane 2026-07-02, **zmergowane do main (FE+BE), branche usunięte**. PBI→Ready for tests (Piotr).

**Prod config (GH env Prod, repo TachoPingBE) — USTAWIONE 2026-07-02:** var `GA4_MP_ENABLED=true`, secret `GA4_MP_API_SECRET` (z property `G-D69ZTNRJY4` — potwierdzone live `GET tachoping.pl/api/config/analytics`). Workflow `deploy-mikrus.yml` przekazuje oba jako `Ga4MeasurementProtocol__*`. Kill-switch: `Enabled=false` LUB pusty `ApiSecret` → nie wysyła.
**Deploy Prod naming (ogólny wzorzec):** enabled→GH **variable** `X_ENABLED`, sekrety→GH **secret**; klucze `Section__Key`; env `PreProd`/`Prod` osobno. GA4 measurement_id na Prod = `G-D69ZTNRJY4` (appsettings, workflow NIE nadpisuje); measurement_id+api_secret MUSZĄ być z tej samej property, inaczej MP zwraca 204 i gubi zdarzenia.

**PreProd incydent (Sentry TACHOPING-25, 2026-07-03):** env `PreProd` NIE miał zmiennej `GA4_MP_ENABLED` → docker dostawał `Ga4MeasurementProtocol__Enabled=` (pusty string), który NADPISYWAŁ default `false` z appsettings → twardy binding boola rzucał `FormatException` przy pierwszym `IOptions.Value` → wywalało budowę typowanego klienta GA4 i CAŁY webhook Stripe (POST /payments/stripe/webhook → 500, 20 wystąpień). GOTCHA: pusty env-var override crashuje binding `bool`, nie tylko brakujący klucz. Fix: (a) hardening `ConfigureGa4` — ręczny `bool.TryParse` (pusta/niepoprawna → false), test `Ga4ConfigurationTests`; (b) ustawiono GH var `GA4_MP_ENABLED=false` w env PreProd (nie `true` — preprod nie może zaśmiecać realnej property GA4 fejkowymi purchase z testów regresji). OBA wchodzą dopiero po redeploy BE→PreProd. Ta sama kruchość dotyczy wszystkich `*__Enabled` (Stripe/Fakturownia/SmsPlanet/WhatsApp) — tam vary są ustawione, więc nie crashują.

**PENDING przed go-live na Prod:** (1) Script00061 (`Ga4PurchaseSentAt`) na bazie Prod; (2) ręczny deploy BE→Prod (Actions „Deploy (BE) to mikr.us").

Decyzje niebanalne:
- Atrybucja przez **Stripe Metadata** (`ga_client_id`/`ga_session_id`, stała `Ga4Metadata`), NIE przez `client_reference_id` — ten jest zajęty korelacją wewnętrzną (checkoutRef/subscriptionId). PBI mylnie sugerował reuse `client_reference_id`.
- Idempotencja **per-płatność**, nie per-event: ten sam zakup przychodzi przez `checkout.session.completed` ORAZ `invoice.paid`. Kolumna `Payments.Ga4PurchaseSentAt` (Script00061) + atomowa bramka `TryMarkGa4PurchaseSentAsync` (wzorzec #713 [[project_bug713_blik_capture_race]]).
- `value` = BRUTTO ze Stripe (`amount_total`/`invoice.Total`), `transaction_id` = `PaymentId`. Bez zgody analitycznej i tak liczymy konwersję (syntetyczny `client_id` `srv.{paymentId}`), bez atrybucji.
- BE: `Features/Analytics/Ga4/` (client MP + reporter + options w Common/Models), sekret server-only poza `AnalyticsOptions` (ta idzie do FE przez /config/analytics). FE: `AnalyticsService.getAttribution()` czyta gtag `get` client_id/session_id (timeout 800ms), wpięte w buy-form + owner purchase/upgrade.
