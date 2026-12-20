---
name: no-waiting-on-limits
description: "Przy limicie silnika nie czekać na reset — od razu inny dostępny silnik, także bramka końcowa; gdy żadna inna rodzina nie jest dostępna, Claude może recenzować Claude"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 87789856-ade2-47b3-8998-3087d7854a83
  modified: 2026-10-28T20:23:41.745Z
---

Gdy linia (Codex, Gemini, Muse, Claude) trafia na limit, nie czekam na reset — od razu przenoszę brief na inny dostępny silnik i jadę dalej po kolei. Dotyczy też bramki końcowej (Sol `max`): przy zablokowanym Codexie bramkę robi dostępna rodzina inna niż autor (np. Gemini `high` dla kodu Sparka, Spark `max` dla kodu Gemini).

**Why:** właściciel 2026-10-28 (mini-CRM): „Nie czekaj do 22, leć po kolei. Jak coś ma limity to zmieniaj silniki i tyle” — po tym, jak Codex wyczerpał limit w trakcie bramki FE i planowałem czekać na reset.

Od 2026-12-15 (właściciel: „jak wszystko nie ma juz limitow to claude moze recenzowac claude”): gdy wszystkie inne rodziny (Codex, Gemini A i B, Muse) mają limit, recenzję robi agent Claude'a tylko do odczytu, zamiast czekać — najlepiej inny model niż autor (kod Opusa → `wykonawca` Sonnet, kod Sonneta → Opus), świeży kontekst. Gdy choć jedna inna rodzina jest dostępna, recenzuje ona.

**How to apply:** po komunikacie limitu: odbierz stan artefaktów, wybierz najlepszą dostępną parę spełniającą twarde bramki (inna rodzina niż autor, high-stakes nadal tylko `wykonawca-opus`/wyjątek CZERWONEGO), zamelduj zmianę jednym zdaniem i kontynuuj. Zapisz w rejestrze routingu, że bramka albo recenzja poszła zastępczo decyzją właściciela (także recenzja Claude → Claude). Powiązane: [[reviewer-trial-log]].
