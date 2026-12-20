---
name: extra-usage-claude
description: "Two separate Claude money pools — extra usage (€20/month cap) and Max-plan API credits ($100/month, claimed in Console); how to read each"
metadata:
  node_type: memory
  type: reference
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-11T09:11:31.719Z
---

Two different pools; never conflate them (on 2026-10-08 I answered "tokeny API" with the extra-usage figure and the
user rightly called it wrong):

1. **API credits of the Max plan — $100 a month**, for the Claude Console / API (an API key), offered by
   "Link and claim $100" (linking an organization, Supplemental Credit Terms). Claiming is the user's own action;
   the usage endpoint below does **not** show it. This session has no `ANTHROPIC_API_KEY`, so the credits do not pay
   for this Claude Code session unless the user configures a key.
2. **Extra usage** (pay-as-you-go after plan limits): enabled, cap €20.00/month, €0 used on 2026-10-08. Read from
   `GET https://api.anthropic.com/api/oauth/usage` (OAuth token and `anthropic-beta: oauth-2025-04-20`, as in
   `~/.claude/bin/limity-stan.mjs`): fields `extra_usage` and `spend` (minor units). Never print the token.
   The same response had an unnamed field with $250 limit / $0 used — meaning unknown.

The limits hook ([[limity-hook]]) ignores both pools. Rule 15 cost scale: average `wykonawca` run ~$14.7,
`wykonawca-opus` ~$31.7 at API prices.
