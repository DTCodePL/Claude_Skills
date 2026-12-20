## BE · Database Migrations

- ALL schema changes (CREATE/ALTER TABLE, indexes, constraints, etc.) MUST go through a **numbered SQL script file** in `Scripts/` — never inline DDL in code, commands, or instructions.
- Naming: `Script{NNNNNN} - {short-description-in-english}.sql` (zero-padded **6-digit**; pick the next free number in sequence).
- **Three number ranges, and the range decides WHERE the script runs** — this is enforced by the filter in `Program.MigrateDatabase`, which throws on a name that does not match the convention:
  - `000000–899999` — schema changes (DDL). Run on **every** environment.
  - `900000–949999` — **product data that must exist everywhere**, e.g. the system dictionaries. Run on **every** environment, production included.
  - `950000+` — throwaway demo/mock data. Run **only in Development or with `DemoData:Enabled` (pre-prod), never in production**.
- Putting product data in the demo range is a silent, dangerous mistake: the dictionary stays empty in production and the first product write bounces off a foreign key.
- Seeds in **both** data ranges must be idempotent (`WHERE NOT EXISTS`), because the local database is migrated repeatedly.
- Update `DbDiagram.dbml` in the same change (see BE · Database Schema).
