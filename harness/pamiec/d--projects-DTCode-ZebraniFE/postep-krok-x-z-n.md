---
name: postep-krok-x-z-n
description: "Damian chce przed startem długiego zadania listy kroków 1…N, a potem w każdej wiadomości „Krok X/N” i ile zostało"
metadata:
  node_type: memory
  type: feedback
  originSessionId: e416cd1a-1f61-4d3b-ace3-1c5e10d1931a
  modified: 2026-10-12T17:32:04.451Z
---

Przed rozpoczęciem wieloetapowej pracy (implementacja feature'a, naprawa, seria briefów) publikuj numerowaną listę
**wszystkich** kroków 1…N do domknięcia, a potem każdą wiadomość zaczynaj od linii
`**[Krok X/N]** <krok> — <stan> · zostało: <N−X> (dalej: <następny>)`. Zmianę liczby kroków ogłaszaj jawnie
(`Lista kroków: N → M — powód`); „ile do końca” to liczba kroków i to, co czeka na właściciela — bez szacowania minut.

**Why:** 2026-10-12, Damian o skillu implementacji: „absolutnie nie wiem, w którym momencie implementacji jest i jak
daleko do końca”.

**How to apply:** w `implement-ado-feature-zebrani` od v5.24 (sekcja „Lista kroków i postęp”, plik
`~/.claude/worker-status/tasks/<numer>-kroki.md`). Poza skillem stosuj ten sam format przy każdym zadaniu, które
ma kilka etapów albo czeka na workerów w tle. Powiązane: [[dokumentacja-zrodlem-prawdy-nigdy-pomijana]].
