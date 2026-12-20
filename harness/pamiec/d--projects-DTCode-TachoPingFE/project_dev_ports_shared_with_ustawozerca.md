---
name: project_dev_ports_shared_with_ustawozerca
description: Uruchamianie dev serwerów TachoPing gdy porty 4200/5047 zajmuje inny projekt (UstawoZerca)
metadata: 
  node_type: memory
  type: project
  originSessionId: 0458ff58-40ab-42fa-9906-9d79c5cb5d1c
---

Użytkownik równolegle uruchamia inny projekt **UstawoZerca** na portach **4200** (FE, node) i **5047** (BE, `UstawoZercaBE.exe`). Dlatego dev serwery TachoPing trzeba startować na innych portach:

- **FE:** `npm start -- --port 4300 --host 127.0.0.1` → http://127.0.0.1:4300 (4200 zajęte).
- **BE:** profil `https` w launchSettings binduje JEDNOCZEŚNIE `https://localhost:7233` **i** `http://localhost:5047` → 5047 koliduje z UstawoZercaBE. Startuj z override, tylko na 7233:
  `ASPNETCORE_ENVIRONMENT=Development ASPNETCORE_URLS=https://localhost:7233 dotnet run --no-launch-profile` (w `TachoPingBE/TachoPingBE`). Lokalna baza `localhost\SQLEXPRESS` jest dostępna, BE wstaje w ~3 s.

**Gotcha (dlaczego BE jest potrzebny nawet dla publicznych kalkulatorów):** proxy FE kieruje `/config/*` i `/version` na `https://localhost:7233`. Gdy BE nie działa, te wywołania zwracają **500**, a [server-error.interceptor.ts](../../../../d--projects-DTCode-TachoPingFE/src/app/interceptors/server-error.interceptor.ts) przekierowuje całą stronę na `/public/500`. Więc nawet client-side'owe narzędzia z `/public/narzedzia/*` (jak [[project_public_tool_calculators]]) nie wyrenderują się bez działającego BE. 502/503/504 są przepuszczane (nie redirectują).

Sprawdzenie portów: `Get-NetTCPConnection -LocalPort <p> -State Listen`. NIE zatrzymuj procesów UstawoZerca (4200/5047) — to praca użytkownika. Po zadaniu zatrzymaj własne serwery (TaskStop + osobno `Stop-Process` dziecka `node` na 4300, bo TaskStop ubija tylko wrapper `npm`). Patrz [[feedback_cleanup_artifacts_at_end]].
