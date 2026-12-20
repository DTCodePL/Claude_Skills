---
name: subagent-cost-discipline
description: Be judicious about spawning subagents/Workflow — most session cost comes from subagent-heavy sessions
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b0db065a-36c3-41f4-8b88-5be34fb2da8e
---

User flagged (via Claude Code usage stats) that 95% of session usage came from subagent-heavy sessions, and asked to be deliberate about spawning them.

**How to apply:** Reserve Workflow/parallel Agent fan-out for genuinely large, open-ended audits or research spanning many files/dimensions (e.g. a full architecture-conformance sweep). For simple questions — even ones that sound analytical ("is X good?", "what's the gap here?") — answer directly from context already gathered in the session, or with a few lightweight Glob/Grep/Read calls, instead of launching a new multi-agent workflow. Before calling Workflow, ask: could I answer this with what I already know plus 2-3 direct tool calls? If yes, do that instead.

Related: [[project_tacho_ping]] — this project has triggered several large BE audits in one session; don't default to re-auditing with fresh agents when the answer is likely already in context or memory.
