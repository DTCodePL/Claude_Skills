---
name: przelewy24-recurring-api
description: P24 recurring payments API facts (card + BLIK PAYID) distilled from developers.przelewy24.pl extended docs
metadata: 
  node_type: memory
  type: reference
  originSessionId: a5346ca5-0e26-4851-9a6d-6368c22b776f
---

P24 REST docs (SPA, scrape with Playwright): https://developers.przelewy24.pl/extended/index.php?pl — sections "Rekurencja", "Karty API", "Przypadki użycia BLIK".

**Base signs (sha384 of JSON + crc):** register = `{sessionId, merchantId, amount, currency, crc}`; verify = `{sessionId, orderId, amount, currency, crc}`. Amounts in grosze (int). Auth = Basic (posId : apiKey).

**Two recurring mechanisms — both need P24 to ENABLE the service per account (incl. sandbox):**

1) **Card recurring (no PCI — charge by reference):** first card payment → `GET /api/v1/card/info/{orderId}` returns `{refId, bin, mask, cardType, cardDate, hash}` (refId = charge-without-CVV reference). Renewal: `transaction/register` with `methodRefId=refId` (+card method) → get `token` → `POST /api/v1/card/charge {token}` (silent, returns `{orderId}`, notification on success) OR `POST /api/v1/card/chargeWith3ds {token}` (201 + `redirectUrl` when 3DS needed). NOTE: `card/info` is partly flagged "w przygotowaniu" — confirm sandbox availability with P24. There is also a JS iframe tokenization (`Przelewy24CardTokenization`, `cardTokenizationIframe.min.js`) for one-click.
   - PCI variant (avoid): `transaction/register` with `cardData{means.card.pan/expYear/expMonth/securityCode}, transactionType:"recurring", traceID` → `POST /api/v1/transaction/doPayment {requestId(UUIDv4), token}`. Requires PCI-DSS.

2) **BLIK PAYID recurring (fully documented, BLIK-only):** register transaction (with `referenceRegister=true`) → `POST /api/v1/paymentMethod/blik/chargeByCode {token, blikCode, aliasValue, aliasLabel, recurring{...}}` creates alias/invitation. Renewal: `POST /api/v1/paymentMethod/blik/chargeByAlias {token, type:"alias", aliasValue, recurring}` (alias passed as `methodRefId` on register). `recurring` (RecurringParamsIn) = `{type:"M"|"A"|"O", expirationDate, frequency, totalLimitAmount, limitAmount, totalLimitCount, minimumTime, availableBanks}`. frequency = length+unit(D/W/M/Q/Y)+dayType(A/N/P/W)+firstDayOffset. Get alias via extra notification (recommended) or `getAliasesByEmail/{email}` (≤60s delay); aliases have status REGISTERED/UNREGISTERED/EXPIRED via Alias Update Notification.

Docs explicit "nie jest domyślnie włączona → Dział Obsługi Technicznej" for BLIK recurring; PayPo/PayPal similarly per-account. So enabling is an ORG step, not code. Recommendation for TachoPing subscriptions: **card recurring as primary** (silent auto-renew), BLIK PAYID as optional. Renewal abstracted behind our own payment-instrument ref + method type. See [[przelewy24-integration]].

**⚠️ CRITICAL (researched 2026-06-11, Playwright on developers.przelewy24.pl) — BLIK UID vs PAYID:** the hosted page + `referenceRegister=true` registers a **UID = 1-click** alias (skip-T6 only, customer-initiated) — **NOT** recurring. True merchant-initiated recurring needs a **PAYID** alias, obtainable ONLY via API `paymentMethod/blik/chargeByCode` with a **`recurring` object (RecurringParamsIn)** — which requires collecting the **BLIK code on our own page** (hosted redirect never returns the code). Alias-notification `type` field: "UID dla 1-click, PAYID dla płatności cyklicznych". So a recurring-BLIK product CANNOT use the hosted redirect for the first BLIK payment.

**`channel` param on transaction/register** (bitmask, NOT in sign) restricts hosted methods: `4096`=cards, `8192`=blik, `1`=cards+ApplePay+GooglePay, `2`=transfers, `16`=all, `256`=wallets, `16384`=all-except-blik; sum to combine. We use **`channel=4096`** (cards only) to force a recurring-capable hosted card payment (excludes one-off transfers). Card renewal register needs only `methodRefId` (refId), no `method`.

**RecurringParamsIn (chargeByCode):** `{type:"M", expirationDate:"yyyy-MM-dd", frequency, totalLimitAmount, limitAmount, totalLimitCount, availableBanks:true}` (all amounts grosze). Exact `type` enum + `frequency` encoding still to confirm in sandbox → kept configurable in `RecurringOptions` (Blik*).

**⚠️ GOTCHA — transaction/register `additional.PSU` exact schema (caused checkout 500, fixed 2026-06-09):** per P24 PL YAML (pl_documentation_1.0.yaml, schema AdditionalProperties.PSU) PSU has EXACTLY two fields: **`IP`** (UPPERCASE, IPv4/IPv6) and **`userAgent`** (≤255). NO `email` field. Sending `PSU:{email,ip}` → 400 `Invalid additional IP`; fixing key → 400 `Invalid additional userAgent`. Both `IP` + `userAgent` are required when PSU present. P24 also rejects loopback/private IP → must be PUBLIC. Fix in `Przelewy24Client`: `additional.PSU = { IP: <public ip>, userAgent }`; `Przelewy24RegisterParams.Ip`/`UserAgent` plumbed from controllers (RemoteIp + Request.Headers.UserAgent); `NormalizeIp` falls back to `Przelewy24Options.PsuFallbackIp` (dev=1.1.1.1, prod="") when IP is loopback/private. Prod: configure ForwardedHeaders so RemoteIpAddress = real client public IP (else Cloudflare IP used — works but bad for SCA).
