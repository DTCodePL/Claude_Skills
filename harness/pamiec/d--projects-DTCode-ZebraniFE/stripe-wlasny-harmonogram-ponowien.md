---
name: stripe-wlasny-harmonogram-ponowien
description: Stripe custom retries offer only 1/3/5/7/9 days after the previous attempt; Zebrani uses 3 retries every 1 day
metadata:
  node_type: memory
  type: reference
  originSessionId: c0dc536e-9241-4687-843d-3e6f9a9f5e86
  modified: 2026-10-14T15:17:12.844Z
---

Stripe Dashboard › Revenue recovery › Retries › Card payments › Manage › „Custom retries”: każde ponowienie wybiera się z listy „Retry 1/3/5/7/9 days after the previous attempt”. Odstępu 2 dni nie ma. Harmonogramu „+1 i +3 od pierwszej porażki” nie da się ustawić dwoma ponowieniami (wyszłoby +1, +4).

Decyzja właściciela 2026-10-14 (PBI #2694): 3 ponowienia co 1 dzień (+1, +2, +3), zawieszenie programów po +3 bez zmian. Po wyczerpaniu: „mark the subscription as unpaid” + „leave the invoice past-due”.

**How to apply:** proponując harmonogram ponowień Stripe, sprawdzaj go wobec tej listy, zanim wpiszesz go do dokumentacji. Ekran Retries ma też „Subscription is active when its most recent invoice is settled” (zostawione domyślne) — wpływa na to, czy zapłata starszej faktury reaktywuje subskrypcję. Patrz [[zebrani-preprod-stripe-sandbox-wlaczony]].
