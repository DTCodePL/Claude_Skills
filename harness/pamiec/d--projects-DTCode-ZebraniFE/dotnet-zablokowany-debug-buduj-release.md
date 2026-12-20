---
name: dotnet-zablokowany-debug-buduj-release
description: "Gdy uruchomiony ZebraniBE.exe / Visual Studio trzymają bin\\Debug (MSB3027/MSB3021), build i testy przechodzą w -c Release bez ubijania procesów"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 80308071-c7f8-47b6-ae5f-82d69245002d
  modified: 2026-09-18T10:23:41.601Z
---

`dotnet build`/`dotnet test` padają z MSB3027/MSB3021, gdy działająca instancja `ZebraniBE.exe` albo `devenv.exe` trzyma `bin\Debug\net10.0\ZebraniBE.dll`. Obejście bez ingerencji w cudze procesy: `dotnet build -c Release` + `dotnet test ZebraniBE.Tests -c Release --no-build` — inny katalog wyjściowy, pełna weryfikacja (2026-09-18, PBI #2121: 1272/1272 zielone w Release, gdy Debug był zablokowany).

**Why:** brief zakazuje workerowi ubijania procesów ([[brief-zakaz-zabijania-procesow]]), a bez dowodu z testów zadanie nie jest domknięte — Release daje dowód bez łamania zakazu.

**How to apply:** worker melduje PID i zatrzymuje się; architekt buduje i testuje w Release. Do uruchomienia BE z tego builda: `dotnet run -c Release --no-build --project ZebraniBE --launch-profile http`.
