---
name: axe-wisi-pod-sztucznym-zegarem-vitest
description: expectNoAxeViolations pod vi.useFakeTimers() wisi do timeoutu albo rzuca „Axe is already running” — audyt AXE po vi.useRealTimers()
metadata:
  node_type: memory
  type: project
  originSessionId: 90c23609-ad80-40fe-845a-b3e8ce48cf59
  modified: 2026-09-23T11:13:49.036Z
---

W ZebraniFE `expectNoAxeViolations` (axe-core w jsdom) **nie działa pod `vi.useFakeTimers()`**. Axe planuje
własne asynchroniczne timery, które sztuczny zegar Vitest zatrzymuje. Objaw jest jeden z dwóch:
- test wisi do timeoutu;
- drugie wywołanie audytu w tym samym pliku rzuca `Axe is already running`, bo pierwsze nigdy się nie skończyło.

Zmierzone 2026-09-23 (CR #2263, `scan-code-panel.spec.ts` › AXE stanu „Zbyt wiele prób” po dojściu odliczania do zera).

**Why:** stany z odliczaniem (`createCountdownSignal`, „Za wcześnie”, „Zbyt wiele prób”) testuje się sztucznym
zegarem. Odruch „dopisz AXE w tym samym teście” kończy się czerwienią, która nie ma nic wspólnego z dostępnością.

**How to apply:**
- W teście AXE stanu z odliczaniem przewiń zegar do potrzebnego stanu.
- **Przed** `expectNoAxeViolations` wywołaj `vi.useRealTimers()`.
- Jeśli stan nie wymaga tykania, nie włączaj sztucznego zegara wcale.

Nie „zieleń” tego przez `skip` ani przez wyłączenie reguł.

Powiązane: [[axe-koszyk-reguly-zalezy-od-systemu]], [[rxresource-wisi-w-zoneless-testbed]].
