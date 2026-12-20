---
name: spark-czyta-agentsmd-jako-wlasny-tryb-pracy
description: "Spark stosuje do siebie regułę „architekt deleguje, nie implementuje\" z AGENTS.md i oddaje plan zamiast kodu — brief musi jawnie nadać mu rolę wykonawcy"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-09-28T17:01:13.219Z
---

Wysłałem Sparkowi kompletną specyfikację powłoki zalogowanej (PBI #1411) z poleceniem
implementacji. Wrócił **plan** zakończony zdaniem „czy powyższe akceptujesz? Po Twoim
»tak« deleguję implementację subagentom i wrócę do bramy potwierdzenia" — i nie napisał
ani jednej linijki kodu (`git status` czysty poza cudzą pracą).

**Why:** `--trust-workspace` ładuje `AGENTS.md`, a ten w obu repozytoriach Zebrani
otwiera się sekcją „Working Mode — Orchestrator + Subagents": *the main session is the
architect, never the implementer*. Spark czyta to jako opis **swojej** roli, nie roli
sesji głównej. Reguła jest napisana z perspektywy jednego czytelnika i milczy o tym, że
worker jest po drugiej stronie delegacji. Do tego Spark jest procesem bez rozmowy, więc
jego pytanie o zgodę nie ma adresata — przebieg kończy się bezproduktywnie, ale z
kodem wyjścia 0, więc wygląda na sukces.

**How to apply:** każdy brief dla Sparka na repozytorium Zebrani otwieram sekcją
**„TWOJA ROLA"** mówiącą wprost: jesteś wykonawcą, masz napisać kod a nie plan; tryb
architekt→delegacja z `AGENTS.md` dotyczy sesji głównej, nie Ciebie; faza projektowa jest
zamknięta, a ten dokument jest jej wynikiem; nie pytaj o akceptację, nie deleguj dalej,
nie zatrzymuj się na bramie potwierdzenia. Jedyny dozwolony powód zatrzymania to błędna
przesłanka specyfikacji. Warunek zakończenia podaję mierzalnie: „kończysz, gdy `lint`,
`test` i `build` przechodzą na kodzie, który napisałeś".

To samo ryzyko dotyczy Codexa — on też dostaje sekcje `AGENTS.md` w briefie.

**Powtórka 2026-09-28 (F0 etapu 7, PBI #1762)** — brief bez sekcji „TWOJA ROLA”. Tym
razem Spark nie stanął na planie: ogłosił się architektem, rozpisał „bilans linii”,
zlecił zwiad i implementację **własnym subagentom** (`general-purpose`), sprawdził stan
PBI w ADO przez MCP (odczyt), zwalidował i zakończył „bramą potwierdzenia”. Kod był
kompletny i poprawny, ale przebieg trwał 26 min i sam „przyjął” odstępstwa od briefu,
które należą do architekta. Brak sekcji roli = nieprzewidywalny kształt przebiegu, nie
tylko ryzyko pustego wyniku — sekcja zostaje obowiązkowa w każdym briefie Sparka.

Pokrewne: [[wykonawca-moze-zlecic-zadanie-dalej]],
[[spark-nie-zbuduje-dotnet-w-wsl]]
