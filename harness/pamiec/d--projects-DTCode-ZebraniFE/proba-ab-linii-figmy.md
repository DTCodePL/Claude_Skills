---
name: proba-ab-linii-figmy
description: "Próba A/B linii Figmy: Sonnet 5.5 high wobec Opusa 5.5 medium, po 3 briefy — ZAMKNIĘTA 2026-10-12 decyzją Damiana wg kryterium: zostaje Sonnet"
metadata:
  node_type: memory
  type: project
  originSessionId: 7757e87a-dfbe-43e3-8702-677c9aaa98b2
  modified: 2026-10-12T08:24:17.006Z
---

Zaakceptowana przez Damiana 2026-09-30 po pełnej macierzy kosztu zadania AA
(Opus `medium` II 51,2 za 1,34 $ wobec Sonneta `high` 46,7 za 1,08 $; w naszym
profilu, gdzie dominuje ponowne czytanie kontekstu, Opus ~1,3× drożej).
Start po resecie tygodnia **2026-10-04 05:00**, nigdy na poziomie CZERWONYM.

Przebieg: briefy linii Figmy i kontekstu sesji naprzemiennie `wykonawca`
/ `wykonawca-opus-medium`, po 3 na ramię; ramię wybierane przed napisaniem
briefu. Na brief: koszt przebiegów wykonawcy w cenach API z transkryptu
(z korektami), rundy korekty po walidacji fali, realne defekty z recenzji
Sparka.

Doprecyzowanie 2026-10-04 (routing per brief): Spark `xhigh` jest stałym
recenzentem obu ramion — jawny wyjątek kontrolny od wyboru recenzenta per
brief; brief, którego Spark nie zrecenzuje, wypada z pomiaru. Próba obejmuje
tylko briefy Figmy skierowane do linii Claude'a — brief Figmy dla Codexa
nie wchodzi do próby i jej nie przerywa.

Kryterium: Opus `medium` przejmuje linię, jeśli ma mniej rund korekty
i realnych defektów na brief, a koszt na brief (z korektami) ≤ 1,3× Sonneta;
inaczej zostaje Sonnet. Po wyniku: reguła 14 w globalnym `CLAUDE.md`, rejestr
`Claude_Skills/docs/model-routing-evaluation.md`, usunięcie albo przemianowanie agenta `wykonawca-opus-medium`.

**Why:** Sonnet miał 7 rund korekty na 5 briefów (ocena fal 09-26), a każda
korekta kosztuje sesję architekta na Opusie `xhigh` — tańszy wykonawca może
wyjść drożej łącznie.

**How to apply:** przy planowaniu etapu z briefami Figmy sprawdź, ile briefów
każde ramię już ma (dziennik poniżej), i przypisz następne ramię.

Dziennik (brief · ramię · koszt $ · rundy korekty · defekty), PBI #1603/#2369,
koszt w cenach API z transkryptów subagentów (z przebiegami korekty):
- FE-2 kroki liczby miejsc i okresu · A · 4,54 · 2 · 5×P3
- FE-4 bloki warunkowe i wynik · A · 3,90 · 1 · 1×P3
- FE-7a wejścia zakładki Konto · A · 5,68 (4,15+0,65+0,88) · 2 · 5 z recenzji
  (P2→P3 + 4×P3; 1×P3 odrzucone) + 1 z walidacji fali (budżet stylów)
- FE-3 podsumowanie i wiersz faktury · B · 7,95 · 1 · 2×P3
- FE-6 kontener nakładki · B · 6,41 · 1 · 3×P3 (+1 poprawka briefu przez
  architekta — błąd briefu, nie wykonawcy)
- FE-7b wejście zakładki Program · B · 4,91 (3,74+1,17) · 1 · P1+P2+P3
- poza projektem: K-1 (kreator a wynik) · B · 2,19 · 0 · 1×P3 (przyjęte bez
  zmiany) — wysłany jako 4. brief ramienia B wbrew naprzemienności (odstępstwo)

Wynik 3 na 3 (2026-10-05): A — 4,71 $/brief, 1,67 rundy, 4,0 defektu;
B — 6,42 $/brief, 1,0 rundy, 2,67 defektu (ale jedyne P1 w B). Koszt B = 1,36×
A > progu 1,3× → wg kryterium **zostaje Sonnet**, mimo że B wygrał rundami
i liczbą defektów. Z K-1 (4 briefy B): 5,37 $/brief = 1,14×, 0,75 rundy,
2,25 defektu — kryterium spełnione; wynik zależy od K-1, a briefy ramion
nie były dobrane rozmiarem (FE-3 i FE-6 największe). Zapis w rejestrze
`Claude_Skills/docs/model-routing-evaluation.md` (wpisy 1603-FE-2…K-1).
**Zamknięta 2026-10-12** — Damian wybrał rozstrzygnięcie wg kryterium
ustalonego przed próbą: zostaje Sonnet. Agent `wykonawca-opus-medium`
przeniesiony do `~/.claude/agents-archiwum/`; reguła 14 globalnego
`CLAUDE.md`, wspólna sekcja projektów i skill `implement-ado-feature-zebrani`
v5.19 zaktualizowane. Nowe dane AA z tego dnia: koszt Opus `medium` / Sonnet
`high` 1,51× (Sonnet przemierzony taniej), TB4 0,525 wobec 0,439. Następna
próba: [[proba-testera-haiku]].

Powiązane: [[aa-api-coding-index-nowych-modeli-opoznia-sie]],
[[proba-fal-rownoleglych-dane]].
