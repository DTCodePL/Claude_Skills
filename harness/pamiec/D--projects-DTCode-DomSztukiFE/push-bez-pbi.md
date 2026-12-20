---
name: push-bez-pbi
description: Damian zgodził się (2026-09-24) mergować i pushować do main bez numeru PBI we wszystkich repo DTCode — reguła „PBI w każdym commicie” nie blokuje
metadata:
  node_type: memory
  type: feedback
  originSessionId: 07aa8298-f399-440c-9ea4-4fa6c30c80de
  modified: 2026-09-24T21:09:15.078Z
---

2026-09-24 Damian napisał: „merguj i pushuj bez pbi wszędzie / pozwalam” —
po tym, jak zgłosiłem, że DTCodeFE, DTCodeBE, UstawoZercaFE i Zebrani FE/BE
wymagają numeru PBI w każdym commicie na `main`.

**Why:** zmiany reguł agentów (i scalenie przebudowy DomSztukiFE) nie mają
swojego PBI; Damian nie chce, żeby wymóg PBI blokował merge ani push.

**How to apply:** brak PBI nie jest powodem do wstrzymania merge/push do
`main` w repo DTCode; w treści commita zaznaczam „Bez numeru PBI — zgoda
właściciela”. Nie rozciągam tego na scalanie cudzych gałęzi WIP — o te
(np. lokalne `wip:` bez odpowiednika na origin) pytam osobno. Powiązane:
[[domsztuki-redesign-2026-09]].
