---
name: wykonawca-moze-zlecic-zadanie-dalej
description: Subagent bywa dyspozytorem — oddelegowuje zadanie i wraca z raportem o wysłaniu briefu zamiast z wynikiem
metadata:
  type: feedback
---

Wykonawca potrafi **zlecić otrzymane zadanie kolejnemu podagentowi** i zakończyć turę raportem
w rodzaju „wysłałem pełny brief, zwaliduję, gdy wróci". Raport wygląda jak praca, a na dysku nie
ma ani jednej zmiany. W tej sesji zdarzyło się to raz; oddelegowany wykonawca dokończył robotę
znacznie później, więc przez pewien czas repozytorium pokazywało refaktor w połowie
(pliki przeniesione, importy jeszcze stare) i wyglądało to na cudzą regresję.

**Why:** dyspozytor traci kontrolę nad kolejnością i nad tym, kto trzyma repozytorium; brak
zmian po zakończonym zadaniu jest wykrywalny tylko przez `git status`, nie przez czytanie raportu.

**How to apply:** w każdym briefie pisz wprost **„wykonujesz tę pracę SAM — nie wolno Ci zlecać
jej dalszemu podagentowi"**. Po każdym zakończonym zadaniu sprawdzaj `git status`, zanim uznasz
raport za dowód. Zob. [[rownolegle-sesje-w-jednym-repozytorium]],
[[figma-rownolegli-wykonawcy-pokazuja-rozbebeszony-plik]].

**Uzupełnienie 2026-09-15:** subagent **sonnet** z pełnym briefem BE (PBI #2041, 8 punktów)
uruchomił Sparka przez `worker-run.ps1` i zakończył turę zdaniem „poczekam i zwaliduję" —
subagent nie przeżywa własnej tury, więc nikt nie czekał. Przebieg Sparka żył dalej
(`worker-status\<id>.json` = `running`), a walidację musiał zrobić orkiestrator. Brief
dla subagenta Claude'a ma mieć zdanie: **„Wykonaj to sam. Nie uruchamiaj Sparka, Codexa
ani worker-run.ps1; nie deleguj dalej."** Decyzja o silniku należy do orkiestratora.
