---
name: feedback-db-migrations
description: "Database schema changes must go through numbered SQL script files, never raw DDL in code or instructions"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 547965c2-94fa-4301-9237-f6203a0bce0f
---

ALL schema changes must be a numbered SQL script file in `TachoPingBE/TachoPingBE/Scripts/`.

**Why:** Project uses file-based migration scripts instead of a migration framework. Raw DDL written anywhere else won't be applied to production.

**How to apply:** When any task requires a schema change, create `Script{NNNNN} - {description}.sql` (next number in sequence, zero-padded 5 digits). Check existing scripts to find the last number. Never write the ALTER TABLE / CREATE TABLE directly in plan text or commands — always point to the script file.

Pattern: `Script00015 - addPreviousTachographReadDatesToDrivers.sql`
Scripts location: `d:\projects\DTCode\TachoPingBE\TachoPingBE\Scripts\`
