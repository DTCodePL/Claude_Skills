---
name: zebrani-pbi-tylko-w-repozytoriach-kodu
description: "Repozytorium Dokumentacja UŻYWA (od 2026-09-04) numerów PBI w commitach — konwencja zmieniła się po 2026-08-17; zawsze sprawdzaj git log, nie pamięć"
metadata:
  node_type: memory
  type: feedback
  originSessionId: e23c833e-b730-4614-80ea-5a134835a7e0
  modified: 2026-12-20T17:43:11.078Z
---

**Stan na 2026-09-04: repozytorium `Dokumentacja` UŻYWA numerów PBI w commitach**, tak samo
jak `ZebraniFE` i `ZebraniBE`. Konwencja to `docs(zebrani): <opis> (PBI #NNNN)` — widoczna
w każdym z ostatnich commitów.

**To jest zmiana wobec poprzedniej treści tej notatki.** Do 2026-08-17 było odwrotnie:
właściciel potwierdził wtedy, że `Dokumentacja` numerów nie używa, i sprawdzenie stu
ostatnich commitów tego dowodziło. Konwencja zmieniła się później. Notatka nie była
błędna — **przestała być aktualna**, i to jest różnica warta zapamiętania.

**Why:** oparłem się na tej notatce przy domykaniu PBI #1351 i o mało nie zacommitowałem
dokumentacji bez numeru. Uratowało mnie to, że mimo wszystko zajrzałem do `git log` —
czyli rada z samej notatki, nie jej treść.

**How to apply:** **Zawsze `git log --oneline -10` w repozytorium docelowym przed
commitem**, niezależnie od tego, co pamiętasz o jego konwencji. Fakty o cudzych
repozytoriach starzeją się szybciej, niż się je zapisuje. Zob.
[[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]],
[[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]].
