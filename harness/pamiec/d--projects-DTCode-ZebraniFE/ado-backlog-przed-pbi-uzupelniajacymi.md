---
name: ado-backlog-przed-pbi-uzupelniajacymi
description: "Przed założeniem PBI „poza zakresem / osobne PBI” przeszukaj backlog Zebrani — 2 z 4 takich PBI z #2694 dublowały istniejące (#1632, #1548)"
metadata:
  node_type: memory
  type: feedback
  originSessionId: c0dc536e-9241-4687-843d-3e6f9a9f5e86
  modified: 2026-10-15T09:14:32.513Z
---

PBI #2694 (2026-10-15): w planie wydzieliłem 4 tematy „poza zakresem, osobne PBI” (decyzja W3) bez przeszukania backlogu. Po założeniu okazało się, że 2 z nich już mają PBI w stanie New:

- pasmo uwagi pulpitu z sygnałami zaległości → #1632 (katalog sygnałów zawiera „Nieudana płatność”, „Program wstrzymany”, „Zostało N dni”);
- oznaczenie karty w Wallet przy zamknięciu → #1548 (pkt 6–7).

Duplikaty zamknąłem (Removed, link „Duplicate Of”). Retencja kart (#2760) okazała się nowa, bo #2501 obejmuje inne tabele.

**Why:** właściciel zatwierdza listę osobnych PBI na podstawie planu; duplikat w backlogu rozdwaja zakres i myli priorytety.

**How to apply:** zanim zaproponuję w planie „osobne PBI” (i zanim brief ADO je założy): WIQL po słowach kluczowych tytułu (`CONTAINS`) + odczyt opisów kandydatów (Feature'y obszaru, np. 1631 Pulpit, 1544 Programy klienta, 1755 Ustawienia). Istniejący PBI → komentarz z nowym kontekstem i link `related` zamiast nowego PBI. W briefie ADO każ sprawdzić duplikaty, nie tylko wybrać Feature.

Powiązane: [[gemini-ado-zmysla-nazwy-kodu]], [[ado-zadanie-musi-byc-samowystarczalne]].
