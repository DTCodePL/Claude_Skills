## BE · Database Migrations

- ALL schema changes (CREATE/ALTER TABLE, indexes, constraints, etc.) MUST go through a **numbered SQL script file** in `Scripts/` — never inline DDL in code, commands, or instructions.
- Naming: `Script{NNNNN…} - {short-description-in-english}.sql`, zero-padded; pick the next free number in sequence. The digit count, the number ranges and the gate that decides where a script runs are in the project's facts.
- Throwaway demo/mock data never goes into a DDL migration: it is a separate script in the project's demo range and must not run in production. **Product data that must exist everywhere** (e.g. system dictionaries) is not demo data — putting it in the demo range is a silent, dangerous mistake: the dictionary stays empty in production and the first product write bounces off a foreign key.
- Seeds must be idempotent (`WHERE NOT EXISTS` / `IF NOT EXISTS`), because the local database is migrated repeatedly.
