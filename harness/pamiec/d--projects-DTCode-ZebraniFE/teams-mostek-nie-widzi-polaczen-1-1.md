---
name: teams-mostek-nie-widzi-polaczen-1-1
description: "Połączenia 1:1 z czatu Teams (link meetingrecap, OneOnOneChat) to powierzchnia Graph adhocCalls, nie onlineMeetings — mostek obsługuje je od 2026-09-19 (skill v1.1, CallTranscripts.Read.All)"
metadata: 
  node_type: memory
  type: project
  originSessionId: a09800c7-d4f7-4914-bb3c-e1a0557c74df
  modified: 2026-09-19T11:01:11.343Z
---

Link `teams.microsoft.com/l/meetingrecap?...&callId=…&threadType=OneOnOneChat`
to ad-hoc rozmowa z czatu, nie spotkanie z kalendarza. Graph trzyma jej
transkrypcję pod `/users/{id}/adhocCalls/getAllTranscripts(userId='{id}',startDateTime=…,endDateTime=…)`
+ `…/adhocCalls/{callId}/transcripts/{tid}/content?$format=text/vtt` — wymaga
osobnego uprawnienia aplikacyjnego **`CallTranscripts.Read.All`** (nadane
w Entra 2026-09-19). `onlineMeetings` ani `calendarView` ich nie widzą;
per-call lista `…/adhocCalls/{callId}/transcripts` zwraca **501** (zmierzone).

**Why:** przed 2026-09-19 mostek znał tylko `onlineMeetings`, więc `resolve`
zwracał 0 kandydatów i notatkę trzeba było robić z `.vtt` z Downloads.

**How to apply:** od skilla `teams-notatki` v1.1 (commit `bfd96f8` w
`DTCodePL/Claude_Skills`) link recap idzie wprost do `resolve --link`, kandydat
ma `kind: adhocCall`, transkrypcję pobiera `transcript --call <callId>`;
`resolve --date` też pokazuje połączenia ad hoc. Fallback `.vtt` z Downloads
tylko gdy `graph_forbidden`/`transcript_not_found`. Sonda na żywo: kontener
obrazu mostka z `-v …/secrets:/app/secrets:ro` (katalog `/opt/teams-transcript-bridge`
jest `700 root`, więc montowanie całego katalogu daje Permission denied dla
usera `bridge`). Zob. [[graph-teams-transkrypcje-pulapki]].
