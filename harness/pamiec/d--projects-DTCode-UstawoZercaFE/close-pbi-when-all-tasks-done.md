---
name: close-pbi-when-all-tasks-done
description: "When all tasks under an Azure DevOps PBI are Done, also move the PBI itself to Done"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 30ee3d9f-120b-4047-b13a-197baf4d9f1f
---

When working with Azure DevOps work items (project UstawoŻerca), whenever all child Tasks under a PBI are set to Done, also move the parent PBI to Done in the same action — don't leave it open.

**Why:** The user expects the PBI state to reflect its tasks; an open PBI with all tasks Done is stale and clutters the backlog.

**How to apply:** After setting task states to Done, check whether that was the last open task under the PBI. If so, PATCH the PBI's `System.State` to `Done` too (Scrum process valid state). If only some tasks are Done, leave the PBI as is. Applies to the same ADO REST flow used for [[primeng21-version-deviations]]-era work — the `azure-devops` MCP isn't connected in Claude Code, so use the REST API with the PAT from the Claude Desktop config.
