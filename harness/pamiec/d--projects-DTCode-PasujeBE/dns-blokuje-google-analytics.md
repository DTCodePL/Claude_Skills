---
name: dns-blokuje-google-analytics
description: Na komputerze właściciela filtr DNS zwraca 0.0.0.0 dla googletagmanager/google-analytics — testy GA wymagają publicznego DNS
metadata:
  node_type: memory
  type: reference
  originSessionId: 6c833174-a01f-447a-9222-c61d8324a725
  modified: 2026-11-21T00:00:03.041Z
---

Na komputerze właściciela (Windows) filtr DNS rozwiązuje `www.googletagmanager.com`, `www.google-analytics.com` i `region1.google-analytics.com` na `0.0.0.0`. Przeglądarka testowa (Playwright) nie załaduje wtedy `gtag.js`, co łatwo wziąć za błąd sklepu.

**Jak sprawdzać GA4 na pasu.je:** adresy rozwiązać przez DoH (`curl -H "accept: application/dns-json" "https://1.1.1.1/dns-query?name=<host>&type=A"`) i uruchomić Chromium z `--host-resolver-rules=MAP <host> <ip>, …`. Żądania `…google-analytics.com/g/collect` przechwytywać w `page.route` i przerywać (nazwa zdarzenia w parametrze `en=`), żeby nie zaśmiecać statystyk; do pasu.je tylko GET-y. Skrypt wzorcowy: `ga-prod.cjs` (scratchpad sesji 2026-11-20, odtworzyć w razie potrzeby).

Powiązane: [[pasuje-wdrozenie-pre-i-prod]].
