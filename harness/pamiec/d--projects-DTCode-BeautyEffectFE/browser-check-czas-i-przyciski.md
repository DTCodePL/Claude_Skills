---
name: browser-check-czas-i-przyciski
description: "browser-check — full-page shots with PageDown steps take ~40 s each, parallel runs blow timeoutMs; Jev flows fail on identically named buttons"
metadata:
  node_type: memory
  type: reference
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-07T22:24:18.530Z
---

In BeautyEffect, a `browser-check` full-page matrix shot with ~30 PageDown steps (to fire W-3 reveals) takes about 40 s. Shots run in batches, so 56 shots need well over 20 min. Two runs in parallel slow each other down, and on 2026-10-08 both hit the scenario's `timeoutMs` of 1 200 000 (ABORT, "Target page… closed"). Run them one after another, or raise `timeoutMs`.

A Jev flow told to click „Czytaj więcej” on a named card ended `NEED_FALLBACK LOW_CONFIDENCE`. Every card's button has that same accessible name. A deterministic matrix step `{"action":"click","target":{"role":"button","name":"…"}}` followed by `wait` for the post-state worked instead. It takes `.first()`, and panels with `display:none` drop out of the accessibility tree.

Full-page shots draw sticky elements (header, tab bar) at their final scroll position, mid-page. That is an artefact of the shot, not a layout bug; use a viewport shot to check them. Related: [[ssr-check-127-0-0-1]].
