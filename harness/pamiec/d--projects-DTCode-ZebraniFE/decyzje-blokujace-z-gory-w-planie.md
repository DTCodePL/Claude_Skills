---
name: decyzje-blokujace-z-gory-w-planie
description: "Damian chce w fazie planu rozstrzygnąć z góry wszystkie decyzje, które zatrzymałyby pracę później (brama, push, deploy PRE, rewizje dokumentów, limit bramki)"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 3534532d-1ef1-4a0d-9cd0-bb80af2a7051
  modified: 2026-10-12T21:57:23.125Z
---

Przed pytaniem o akceptację planu zbierz **wszystkie** punkty, w których praca czekałaby na właściciela aż do
domknięcia — brama potwierdzenia, zgoda na commit/push i wdrożenie PRE, zatwierdzenie datowanych rewizji
dokumentów `zatwierdzony`, skutki uboczne wdrożenia (np. zaległa kolejka), zachowanie przy limicie bramki
końcowej — i zadaj je w jednym `AskUserQuestion` z rekomendacją. Decyzje wpisz do planu jako numerowane
decyzje właściciela, a krok bramy zamień na sprawdzenie warunków bez czekania.

**Why:** 2026-10-12 (PBI #2715), po pytaniu o dziennik rozbieżności: „chcę podjąć zawczasu tę decyzję, żeby
już nic cię nie blokowało do samego końca”. Zgodził się z góry na rewizje w granicach decyzji, push + deploy
PRE po zielonej bramce i bramkę Spark `max` przy tygodniowym limicie Codexa.

**How to apply:** w `implement-ado-feature-zebrani` w Fazie 1, przed pytaniem o akceptację planu. Zgoda dotyczy
konkretnego zadania, nie przenosi się na następne — w kolejnym planie zapytaj znowu, ale od razu.
Gdy w trakcie wyjdzie nowa decyzja produktowa spoza zgód — pytaj osobno. Powiązane: [[postep-krok-x-z-n]],
[[dokumentacja-zrodlem-prawdy-nigdy-pomijana]].
