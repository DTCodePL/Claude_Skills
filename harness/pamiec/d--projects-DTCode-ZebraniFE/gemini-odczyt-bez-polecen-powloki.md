---
name: gemini-odczyt-bez-polecen-powloki
description: Gemini (agy) z -Access read kończy przebieg pustą odpowiedzią przy pierwszym poleceniu powłoki — brief recenzji nie może zapraszać do git show; diff podaj plikiem
metadata:
  node_type: memory
  type: feedback
  originSessionId: 2613a16e-3eac-4dcd-84a1-f2d5e40605fa
  modified: 2026-12-21T13:57:44.492Z
---

Gemini przez `worker-run.ps1 -Engine gemini -Access read` w trybie headless automatycznie odrzuca każde polecenie powłoki (`run_command`), także tylko do odczytu, jak `git show <sha>`. Po odrzuceniu kończy turę **pustą odpowiedzią**: wrapper zwraca `status=failed`, exit 3, `jetski: no output produced`. Zdarzyło się 2026-12-21 przy recenzji QA Sphere Buga #3878 (przebieg trwał 21 s), bo brief podawał „poprawka to commit `6fdd64d5`”.

**Why:** odrzucenie nie jest limitem ani awarią silnika. To mój brief zaprosił do polecenia, a powtórka z tym samym briefem kończy się tak samo.

**How to apply:** w briefie recenzenta Gemini w trybie odczytu wpisz wprost „nie uruchamiaj żadnych poleceń powłoki (także `git`)”, a diff podaj jako gotowy plik `.patch` w `D:\projects\DTCode\_robocze\<numer>-recenzja\`, nigdy jako numer commita. Po takim błędzie popraw brief i uruchom ponownie tę samą linię, bez ponownej kwalifikacji. Powiązane: [[workerzy-indeks]].

**Drugi raz tego samego dnia (PBI #3623, recenzja QA Sphere, Neon `high` na A, 35 s):** przepisując szablon recenzenta, osłabiłem jego „nie uruchamiaj poleceń” do „nie uruchamiaj poleceń zmieniających stan” i podałem numery commitów. Zdania zakazu z szablonu nie skracaj; pliki `.patch` przygotuj przed pierwszym startem, nie po porażce.
