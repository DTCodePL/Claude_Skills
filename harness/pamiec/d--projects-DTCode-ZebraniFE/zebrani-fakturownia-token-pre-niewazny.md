---
name: zebrani-fakturownia-token-pre-niewazny
description: "Fakturownia PRE = konto dtcode1 (ID 2693468), od 2026-10-19 konto sandbox bez limitów (wg właściciela trwale; wcześniej Micro → 422 „opłać plan Start”); prod = dymekk208j (ID 2693466, plan Start); jak sprawdzać token, listę i wracać faktury do kolejki"
metadata:
  node_type: memory
  type: project
  originSessionId: 3534532d-1ef1-4a0d-9cd0-bb80af2a7051
  modified: 2026-10-19T11:00:56.202Z
---

**Konta.** `dtcode1.fakturownia.pl` (ID 2693468) — testowe, wspólne dla PRE Zebrani.pl i TachoPing, KSeF w trybie DEMO (numery `DEMO/NN/MM/RRRR`, `gov_status` `demo_ok`). `dymekk208j.fakturownia.pl` (ID 2693466) — produkcyjne, plan Start, prawdziwy KSeF — **nigdy do testów**. Fakturownia nie ma sandboxa jako usługi: konto testowe zakłada się jak zwykłe, a helpdesk (kategoria „Integracje”) na prośbę oznacza je jako sandbox — jednorazowo +3 miesiące albo plan jak na koncie produkcyjnym (odpowiedź zespołu w wątku forum https://sugester.fakturownia.pl/sandbox-test, 25.05.2026). Właściciel złożył taki wniosek dla `dtcode1` ~2026-10-14…19.

**Stan od 2026-10-19:** limit planu Micro (3 dokumenty sprzedażowe/mies., 4. → **HTTP 422 „Prosimy o wcześniejsze opłacenie planu Start.”**) już nie obowiązuje — 4. faktura października przeszła 09:28 UTC, potem 47 kolejnych bez błędu (PRE: 51 × `ISSUED`, wszystkie wysłane e-mailem na `@example.com`). Właściciel 2026-10-19: Fakturownia nie powinna już mieć limitów — nie zakładaj, że status sandbox wygaśnie. Gdyby 422 „opłacenie planu” jednak wróciło w `Invoices.LastError`, to zmiana po stronie konta Fakturowni (np. nieopłacony plan), nie błąd kodu — zgłoś właścicielowi, zanim cokolwiek wrócisz do kolejki.

**Why:** 2026-10-14 cały odbiór #2715 stanął na limicie Micro; kod liczy 422 planu jako trwałą odmowę (`FakturowniaResponseInterpreter`: 4xx poza 408/429 → `Rejected`), więc każda faktura ponad limit zużywa 5 prób (~25 min) i ląduje w `RETRIES_EXHAUSTED`. Poprawka (traktować limit planu jak 401: zatrzymać przebieg bez zużywania prób + alarm) to **PBI #2781** (założone 2026-10-19, task BE #2782; rozpoznanie: 422 + `message` zawiera „wcześniejsze opłacenie”) — do czasu wdrożenia limit planu nadal wyczerpuje próby.

**How to apply:**
- Token bez wypisywania — z kontenera po stronie serwera: `T=$(docker exec zebranibe-preprod printenv Fakturownia__ApiToken); printf 'api_token=%s' "$T" | curl -s -G -o /dev/null -w '%{http_code}' --data-binary @- "https://dtcode1.fakturownia.pl/invoices.json"`.
- Lista faktur: **stronicuj `per_page=25&page=N`** — `per_page=100` zwracał niepełną i zmienną liczbę (29, potem 31 przy 51 fakturach).
- Powrót wyczerpanych faktur do kolejki (zapis na PRE — tylko po pokazaniu skryptu i „tak” właściciela): `UPDATE dbo.Invoices SET InvoiceStatusId=1, RetryCount=0, NextAttemptAt=SYSUTCDATETIME(), LastError=NULL WHERE … AND InvoiceStatusId=3 AND ClaimToken IS NULL` w transakcji z kontrolą `@@ROWCOUNT`. **`sqlcmd` musi mieć `-I`** (QUOTED_IDENTIFIER ON) — bez niego UPDATE pada na Msg 1934 przez filtrowane indeksy. Cykl bierze 25 faktur co 5 min; najpierw jedna faktura jako próba.
- Zmiana sekretu `FAKTUROWNIA_API_TOKEN` w środowisku `PreProd` wymaga ponownego „Build & Deploy (BE) — pre-prod”. Zob. [[zebrani-preprod-stripe-sandbox-wlaczony]].
- **Panel `dtcode1` dla człowieka (testera):** login i hasło są w INT-FAKTUROWNIA, rewizja 2026-10-19 „dostęp testera do panelu konta testowego Fakturowni” (decyzja właściciela 2026-10-19; repo Dokumentacja prywatne), w warunkach wstępnych przypadków QA Sphere ZEB 1651, 1654–1662, 1664–1669 i w komentarzu ADO PBI #2722. Hasła nie przepisuj do pamięci ani do publicznego repo `Claude_Skills` (rejestr routingu); przy zmianie hasła popraw dokument i te przypadki.
