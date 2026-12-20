---
name: proba-testera-haiku
description: "Próba testera: Sonnet 5.5 medium (tester) wobec Haiku 5.5 xhigh (tester-haiku), po 3 briefy, od 2026-10-12 — kryterium i dziennik"
metadata:
  node_type: memory
  type: project
  originSessionId: b5072f54-2e03-46e8-b7bd-44a50294d808
  modified: 2026-10-13T17:45:01.565Z
---

Zaakceptowana przez Damiana 2026-10-12 po odczycie AA: Haiku 5.5 `xhigh`
ma II 41,2 i TB4 0,293 za 0,12 $ na zadanie, Sonnet 5.5 `medium` (tester)
II 40,8 i TB4 0,298 za 0,48 $. Nigdy na poziomie CZERWONYM.

Przebieg: briefy testów kierowane kwalifikacją do linii Claude'a idą
naprzemiennie `tester` / `tester-haiku` (agent tylko do próby,
`~/.claude/agents/tester-haiku.md` — treść jak `tester`, model
`claude-haiku-5-5`, effort `xhigh`), po 3 na ramię; ramię przed napisaniem
briefu. Stały recenzent obu ramion: Spark `max` (kontrola próby; do 2026-10-12, przed
pierwszym briefem, `xhigh` — zmiana z reguły 8 globalnego `CLAUDE.md`).

Na brief: koszt w cenach API z transkryptu subagenta, z korektami
(`~/.claude/bin/claude-okna-5h.py` liczy Haiku 5.5 z progiem 100 tys.
promptu ×5), rundy korekty po walidacji fali, realne defekty z recenzji,
dla Buga — czy test był czerwony z powodu buga za pierwszym razem.

Kryterium: Haiku przejmuje linię testera, jeśli ma nie więcej rund korekty
i realnych defektów na brief niż Sonnet, żaden jego czerwony test Buga nie
był fałszywy, a koszt na brief (z korektami) ≤ 0,75× Sonneta; inaczej
zostaje Sonnet. Po wyniku: reguła 14 globalnego `CLAUDE.md`, wspólna sekcja
(`sync-routing.py`), skill `implement-ado-feature-zebrani`, rejestr; agent
`tester-haiku` do archiwum albo przemianowanie na `tester`.

**Why:** AA mówi „ta sama jakość za 1/4 ceny”, ale Haiku `xhigh` zużywa na
zadanie ~6× więcej tokenów wejścia niż Sonnet `medium`, a powyżej 100 tys.
promptu jego cena rośnie 5× — w naszym profilu (54–81 % kosztu to ponowne
czytanie kontekstu, start agenta ~58 tys.) przewaga może zniknąć.

**How to apply:** przy planowaniu fali z briefem testów sprawdź dziennik
i przypisz następne ramię; po 3:3 policz wynik i zgłoś Damianowi.

Dziennik — tabela poniżej (próba ZAMKNIĘTA 3:3, 2026-10-13; wynik niżej). Uwaga do porównania: #4 (testy SQL z równoległością) było zakresowo cięższe od #3 (testy jednostkowe).

Poprzednia próba: [[proba-ab-linii-figmy]].

## Dziennik

| # | Ramię | Brief | Koszt API (z korektami) | Rundy korekty | Realne defekty z recenzji Sparka `max` | Bug: czerwony za 1. razem |
|---|---|---|---|---|---|---|
| 1 | A `tester` | 2705 BT-1 — testy API zakupu z konta (host + SQL + atrapa operatora), 7 scenariuszy | 1,82 $ + korekta 0,83 $ = **2,65 $** (31 + 14 wywołań) | 1 | 3 × P2 (fałszywa zieleń: drugi `GET` nie pilnował odczytu u operatora; tolerancja czasu zgody; warunki nowej próby) + 4 × P3 | n/d |
| 2 | B `tester-haiku` | 2705 BT-2 — testy SQL: wyścig wejść domknięcia, duplikat ze zwrotem, zwrot nieprzyjęty→przyjęty, siatka webhooka, cykl retencji | 1,18 $ + korekta 0,74 $ = **1,92 $** (44 wywołania korekty) | 1 | 3 × P2 (kontrola 11 min retencji bez stanu końcowego; wyścig bez dowodu, że każdy webhook doszedł do domknięcia; siatka bez stanu bazy) + 8 × P3; poza tym niezgłoszona zmiana istniejącego pliku w 1. przebiegu | n/d |
| 3 | A `tester` | 2715 T1a — testy jednostkowe Fakturowni: interpreter odpowiedzi, maskowanie `ErrorSummary`, klient HTTP, bramki konfiguracji, budowa żądania (24 scenariusze, 191 przypadków) | 2,62 $ + korekta 0,98 $ = **3,60 $** (34 + 14 wywołań, maks. prompt 256 tys.) | 1 (+ normalizacja CRLF przez architekta: raport „format czysty” był fałszywy — 3 pliki LF) | 6 × P2 (logi klienta niesprawdzane; gałąź `IOException`; treść wysyłki e-maila; 422+`oid` przy wysyłce; `AccountEmail` null; pusty typ nabywcy) + 4 × P3; bez fałszywej zieleni, 5/5 mutacji produkcyjnych wykrytych przed recenzją | n/d |
| 4 | B `tester-haiku` | 2715 T1b — testy cyklu i repozytorium na prawdziwym SQL: równoległość, dzierżawa, ponowienia, 401, korekty, e-mail, strażniki, idempotentność migracji (14 scenariuszy, 26 → 33 testy) | 0,93 $ (część 1, przekazanie przy 300 tys.) + 1,08 $ (część 2, świeży agent) + korekta 1,07 $ = **3,08 $** (47 + 52 + 41 wywołań, maks. prompt 313–332 tys.) | 1 (przekazanie kontekstu nie jest rundą) | P1 „brak testu ponownej wysyłki” OBALONY mutacją; 3 × P2 (strażniki zapisów e-mail — potwierdzony mutacją; strażnik tokenu w `Get`; limit `BatchSize`) + 8 × P3; 6/6 mutacji strażników wykrytych przed recenzją, 6/6 po korekcie; LF w części 1 i w korekcie — wykonawca sam wyłapał | n/d |
| 5 | A `tester` | 2473 T-1a — testy orkiestracji lustra subskrypcji (harness z atrapami ścisłymi, odnowienie/koniec/płatność/kroki po zatwierdzeniu, alarmy po zatwierdzeniu; 4 pliki częściowe + harness) | 3,18 $ + korekta 2,11 $ + korekta 0,70 $ = **5,99 $** (35 + 27 + 9 wywołań, maks. prompt 298 tys.) | 2 | R-T-1a ✗ 0,85: **2 × P1 fałszywej zieleni** (baza = faktura w harnessie — źródło pól płatności nierozróżnialne; testy `NotFound` bez dowodu braku kroków po zatwierdzeniu, połknięty `MockException`) + 4 × P2 (MRR zmiany; alarmy dopiero po zatwierdzeniu; pełne pola alarmu; zmiana okresu przez cennik) + 5 × P3; R-T-1a-2 ✓ 0,85: 1 × P2 (faktura = plan, mutacja sztuczna) + 2 × P3; po korektach 6/6 mutacji czerwonych | n/d |
| 6 | B `tester-haiku` | 2473 T-1 — testy SQL lustra subskrypcji i listy cyklu uzgadniającego (warunkowe odnowienie, koniec, płatność odnowienia, zawieszenie, granica listy; 35 → 36 testów) | 0,94 $ (część 1, przekazanie przy 336 tys. bez kompilacji) + 0,65 $ (część 2, świeży agent, decyzje upraszczające architekta) + korekta 0,74 $ = **2,33 $** (34 + 47 + 40 wywołań, maks. prompt 252–336 tys., cały czas > 100 tys. → ×5) | 1 | R-T-1 ✗ 0,8: **3 × P1 fałszywej zieleni** (okres przyjętej zmiany nieodróżniony od `Scheduled*`; `GetStateAsync` bez zakończonej/bez planu; odczyt po identyfikatorze operatora tylko na identyfikatorach — wszystkie potwierdzone w SQL) + 1 × P2 + 4 × P3; R-T-1-2 ✓ 0,85: 8/8 domknięte, 1 × P3 (komentarz); po korekcie 5/5 mutacji czerwonych, każda dokładnie jeden test | n/d |

## Wynik (2026-10-13, 3:3)

| Ramię | Koszt / brief | Rundy / brief | Realne defekty / brief | P1 + P2 | Bug: fałszywy czerwony |
|---|---|---|---|---|---|
| A `tester` (Sonnet 5.5 `medium`) | 12,24 $ / 3 = **4,08 $** | 4 / 3 = **1,33** | 31 / 3 = **10,3** | 2 P1 + 14 P2 | brak briefów Buga |
| B `tester-haiku` (Haiku 5.5 `xhigh`) | 7,33 $ / 3 = **2,44 $** (**0,60×**) | 3 / 3 = **1,00** | 31 / 3 = **10,3** | 3 P1 + 7 P2 | brak briefów Buga |

Kryterium spełnione: koszt 0,60× ≤ 0,75×, rundy 1,00 ≤ 1,33, defekty równe (nie więcej). **Haiku przejmuje linię
testera** wg reguły ustalonej przed próbą. Zastrzeżenia do zgłoszenia: w próbie nie było briefu Buga (warunek
„fałszywy czerwony” niesprawdzony), Haiku ma więcej P1 (3 wobec 2 — wszystkie fałszywa zieleń w jednym briefie), mniej
P1+P2 łącznie; 2 z 3 briefów Haiku przekroczyły 300 tys. kontekstu i szły z kontynuacją (koszt wliczony); próbka 3:3.
Wdrożenie: reguła 14 globalnego `CLAUDE.md`, wspólna sekcja (`sync-routing.py`), skill `implement-ado-feature-zebrani`,
rejestr, agent `tester` → Haiku 5.5 `xhigh` (stary Sonnet do `agents-archiwum`) — przy domknięciu PBI #2473 (krok 24),
zgłoszone właścicielowi 2026-10-13.

**WDROŻONE 2026-10-13:** `~/.claude/agents/tester.md` = Haiku 5.5 `xhigh`; `tester-sonnet-medium.md` i `tester-haiku.md`
w `~/.claude/agents-archiwum/`; reguła 14 i macierz globalnego `CLAUDE.md`; wspólna sekcja (`sync-routing.py`, push w 11
repo); skill `implement-ado-feature-zebrani` v5.27. Pierwsze briefy po przejęciu: 2473 T-3a/b/c (0 rund, mutacje 7/7).
Do obserwacji: pierwszy brief Buga (warunek „fałszywy czerwony”), przekroczenia 300 tys. kontekstu.
