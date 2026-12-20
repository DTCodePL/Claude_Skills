---
name: fe-enums-over-union-types
description: "On the Angular FE, model closed value sets as enums, not union string types"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 06cd8a33-c102-4fb5-9f9d-b6e80e14c34c
---

On the frontend, use **enums** for closed value sets instead of union string types (`type X = 'a' | 'b'`). Angular/TS support enums well and CLAUDE.md already mandates "enum-over-union". One enum per file in `enums/`.

**Why:** User explicitly asked ("Używaj na FE enumów zamiast typów, skoro angular je wspiera"); also enforced by the project's enum-over-union lint rule.

**How to apply:** New domain concepts (statuses, levels, decisions) → `enum` in `enums/`, with a sibling `*-labels.ts` map for i18n/severity/icon. Example done in acts details: `IdeaDecision`, reused `ReviewStatus`/`HitLevel`.

**Exception:** `models/tag-severity.ts` stays a **union** on purpose — it mirrors PrimeNG's `severity` string-literal union and must stay assignable to PrimeNG `[severity]` inputs. A string enum's member type is nominal and is NOT assignable to PrimeNG's literal union, which would force `as`/`$any` casts at every binding. Library-mirror types are the documented exception.
