---
name: worker-run-repo-w-podkatalogu-falszywe-usuniety
description: worker-run z -Repo w podkatalogu korzenia git (Dokumentacja\Zebrani) wypisuje zmodyfikowane pliki jako „usuniety”
metadata:
  node_type: memory
  type: reference
  originSessionId: ec6d0433-4dc6-4af9-a4be-ace849e04aa8
  modified: 2026-11-09T14:40:40.647Z
---

`worker-run.ps1` z `-Repo D:\projects\DTCode\Dokumentacja\Zebrani` (korzeń git to `Dokumentacja`) w sekcji „zmiany w repo w trakcie przebiegu” wypisał trzy **zmodyfikowane** dokumenty jako `usuniety` (D1 #2905, 2026-11-09). `git status` pokazał `M`, a pliki istniały.

**Why:** wrapper najpewniej porównuje ścieżki względem `-Repo`, a `git status` podaje je względem korzenia repozytorium (prefiks `Zebrani/`).

**How to apply:** nie alarmuj na „usuniety” w raporcie wrappera przy repo dokumentacji. Stan sprawdzasz przez `git status --short` w `D:\projects\DTCode\Dokumentacja`. Patrz [[workerzy-indeks]].
