---
name: graph-teams-transkrypcje-pulapki
description: "Microsoft Graph dla transkrypcji Teams (aplikacja DTCode, mostek na Mikrusie) — GUID zamiast UPN, joinMeetingId z treści zaproszenia, polityka globalna, co działa"
metadata: 
  node_type: memory
  type: project
  originSessionId: 00cbe936-b7eb-4178-9015-f89fc7b4792a
  modified: 2026-09-18T11:01:43.118Z
---

Mostek `teams-transcript-bridge` (Mikrus `jan211.mikrus.xyz`, `/opt/teams-transcript-bridge`,
port 40002 → `https://teamsnotes.tojest.dev`) czyta transkrypcje Teams przez Graph
z uprawnieniami **aplikacyjnymi** (`OnlineMeetings.Read.All`, `OnlineMeetingTranscript.Read.All`,
`Calendars.Read`), certyfikat w `secrets/` (ważny do 2028-09-17), polityka
`Grant-CsApplicationAccessPolicy -Global`. Aplikacja Entra `ccebf01d-90f8-4db6-8d79-9c1593ee3a53`,
tenant `bd513bba-9c10-4393-9616-a237c0ba7bf2`. Damian = `16d86420-7e4e-49f1-818d-76e5d2a099d0`.
Zweryfikowane 2026-09-18 na żywo.

**Why (pułapki, każda kosztowała iterację):**
- `/users/{upn}/onlineMeetings…` → `400 InvalidArgument: userId … not a valid GUID`;
  kalendarz (`calendarView`) przyjmuje UPN, spotkania i transkrypcje tylko GUID.
  `/users/{upn}` (profil) → 403 bez `User.Read.All`. GUID-y trzymaj w konfiguracji.
- Zdarzenie kalendarza ma `onlineMeeting: null` mimo `isOnlineMeeting: true` — link
  jest w `body.content`: `teams.microsoft.com/meet/<15 cyfr>` = `joinMeetingId`;
  filtr `joinMeetingIdSettings/joinMeetingId eq '…'` działa i jest najprostszy.
- Filtr OData musi być URL-encoded (`quote(expr, safe="'")`) — spacja wysadza `http.client`.
- Codex napisał w specu, że lookup po linku „nie wspiera application access policy” —
  fałsz; gwiazdka w dokumentacji dotyczy tylko `videoTeleconferenceId`. Ścieżka
  `/users/{guid}` przyjmuje organizatora **i** zaproszonego uczestnika.
- Polityka Teams rozpropagowała się w < 5 min (dokumentacja mówi do 30).
- Kalendarze Damiana i Piotra są niemal puste (1 zdarzenie / 180 dni) — szukanie
  po dacie/tytule ma sens tylko dla spotkań planowanych w M365.

**How to apply:** przy zmianach w mostku testuj na żywo skryptem w kontenerze
`python:3.12-slim` z `-v /opt/teams-transcript-bridge/secrets:/s:ro`, nie w WSL.

**Stan końcowy 2026-09-18:** kod w `DTCodePL/Claude_Skills/teams-notatki/` (skill + `bridge/`),
loader `Teams notatki loader.md`; Piotr = `28dea859-afcd-4aca-8376-6d457eb3273d`.
Konfiguracja tylko w `/opt/teams-transcript-bridge/.env` i `secrets/` na Mikrusie
(kontener jako user `bridge` → klucze muszą być 644). Token mostka celowo w publicznym
`scripts/bridge.py` (decyzja właściciela). Część IP `graph.microsoft.com` (np. `20.20.32.96`)
jest z Mikrusa nieosiągalna → transport ma failover z 5 s connect-timeoutem per adres;
bez niego losowe stalle 30–60 s przy statusie 200.
