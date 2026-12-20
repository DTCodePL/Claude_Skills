---
name: domsztuki-nie-ruszac
description: "DomSztukiFE is off-limits — no changes, fixes or proposals unless Damian explicitly brings it up"
metadata:
  node_type: memory
  type: feedback
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-12-19T18:27:08.286Z
---

Do not touch the DomSztukiFE project any more: no edits, commits, deployments or improvement proposals (e.g. the Instagram feed that does not refresh in the daily build because of the BuildKit cache — Damian said „zostaw”).

**Why:** Damian, 2026-12-01, after the PrimeUI cache fix landed there too: „2 zostaw. Nie ruszaj już tego projektu”. The repo also carries someone else's uncommitted favicon changes.

**How to apply:** when a cross-repo change (routing sync, CI fix across FE repos) would include DomSztukiFE, leave it out and say so in one line; only work on it when Damian asks for it directly. Since 2026-12-19 `sync-routing.py` skips DomSztukiFE itself (`SKIPPED`), so it still carries the old "Orchestrator + Subagents" section; that is expected. On 2026-12-02 one routing commit (0b52b01) slipped into DomSztukiFE before this was noticed.
