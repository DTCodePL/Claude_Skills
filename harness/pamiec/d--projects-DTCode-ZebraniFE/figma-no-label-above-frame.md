---
name: figma-no-label-above-frame
description: Nie twórz w Figmie tekstu nad ramką powtarzającego jej nazwę — Figma i tak ją renderuje
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 36f98e25-e7ad-46c6-9056-4e3ebfa6dcc6
  modified: 2026-08-03T09:23:26.535Z
---

Nie dodawaj węzła TEXT nad frame'em, component setem ani sekcją tylko po to, żeby podpisać go jego własną nazwą. Figma renderuje nazwę warstwy nad ramką na canvasie, więc taki podpis to ta sama informacja drugi raz.

**Why:** duplikat rozjeżdża się przy pierwszej zmianie nazwy komponentu — podpis zostaje stary i zaczyna kłamać. Zajmuje też miejsce na canvasie i zaśmieca listę warstw węzłami, które nic nie znaczą.

**How to apply:** dodatkowy kontekst (czego dotyczy stan, co jest PROPOZYCJĄ, co jest MISSING SPEC, jaki jest rytm pionowy) wpisz w `component.description` — pamiętaj przy tym o [[figma-description-entity-escaping]]. Nie numeruj też ramek „dla kolejności": układ na canvasie już ją niesie, a numer trzeba by przepinać przy każdej wstawce. Jeśli naprawdę potrzebne jest zgrupowanie, użyj Figma Section, nie tekstu. Osobny TEXT ma sens tylko wtedy, gdy niesie treść, której nazwa nie zawiera: opis grupy wielu ramek, notatka o decyzji, legenda.

Kontekst pliku: [[zebrani-figma-file-layout]].
