---
name: zebrani-powiadomienia-puli-kodow-to-poller
description: "Maile o puli kodów QR (111/112) wysyła cykliczny poller z bazy co 60 s, nie hook w handlerze — bo ścieżka wykorzystania kodu nie istnieje, a testy przygotowują stan SQL-em"
metadata: 
  node_type: memory
  type: project
  originSessionId: f0e47b4c-5c1f-4c5b-9b00-b6a56b66ad2d
  modified: 2026-09-15T18:17:08.933Z
---

PBI #2114 (2026-09-15): wiadomości „Kończą się kody QR” (`MessageType.ReceiptCodesRunningLow = 111`)
i „Skończyły się kody QR” (`112`) wykrywa **`ReceiptCodePoolNotificationService`** — `PeriodicCycleService`
czytający `ReceiptCodeBatches` co 60 s (`ReceiptCodes:PoolNotificationIntervalSeconds`). Jednorazowość:
kolumny `RunningLowNotifiedAt` / `ExhaustedNotifiedAt` klepnięte warunkowym UPDATE-em PRZED enqueue,
cofane przy wyjątku. Heartbeat `ReceiptCodePoolNotifier`.

**Why:** w BE nie ma ścieżki „wykorzystanie kodu” (`/k/{publicId}`), a testerzy przygotowują stan
`UPDATE dbo.ReceiptCodes SET RedeemedAt` (QA Sphere 547–552) — hook w handlerze nigdy by nie zadziałał
dla ich scenariuszy. Poller działa dla każdej drogi, także przyszłego skanowania.

**How to apply:**
- Przyszła ścieżka skanowania NIE musi nic wołać — wiadomość pojawi się ≤ 60 s po zmianie stanu.
- Po pierwszym wdrożeniu poller wysyła po jednej wiadomości dla partii JUŻ poniżej progu/wyczerpanych.
- Próg 20 % to `public const` w `ReceiptCodeBatchStatusCalculator` przekazywane parametrami do SQL —
  jedno źródło; nie duplikuj liczby 5 w SQL.
- Lokalna weryfikacja: `sqlcmd` potrzebuje `-I` (QUOTED_IDENTIFIER) do UPDATE na `ReceiptCodes`
  (indeks filtrowany), inaczej Msg 1934. Wyrenderowany HTML można zdjąć z `MessageOutbox.BodyHtml`
  albo z `GET api/dev-tools/messaging/preview/{key}?lang=` — zwraca SUROWY HTML, wymaga nagłówka
  `X-DevTools-Key` i `DevTools__Enabled=true`; bez klucza 404.
- Zob. [[zebrani-adres-powrotu-po-zalogowaniu]] — działanie z maila potrzebuje `?powrot=`.
