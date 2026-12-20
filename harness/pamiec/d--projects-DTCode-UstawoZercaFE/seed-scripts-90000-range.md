---
name: seed-scripts-90000-range
description: "Mock/seed DB migration scripts go in the 90000+ number range, separate from real schema migrations"
metadata: 
  node_type: memory
  type: project
  originSessionId: 1f4947fc-4fea-4c66-8afe-d9d50029425f
---

In the .NET backend (UstawoZercaBE), DbUp migration scripts follow `Script{NNNNN} - desc.sql`. Real schema/DDL migrations use the low sequential range (Script00001, 00002, 00003…). **Mock/seed data must live in scripts numbered 90000+** (e.g. `Script90001 - seed-legal-acts-mock-data.sql`).

**Why:** the high number range clearly separates throwaway mock/demo seed data from production migrations, so it's easy to identify and delete the mock scripts later when real data/logic lands.

**How to apply:** put DDL (CREATE/ALTER TABLE, indexes) in the next low sequential number; put any mock/demo INSERTs in a separate 90000+ script. Keep seeds idempotent (`IF NOT EXISTS`). Related: [[avoid-double-loader-skip-loading]].
