## BE · Data Integrity

- Money is always `decimal` — never `double` / `float`.
- Store and expose dates in **UTC**; convert to the local (PL) timezone only at the edges (presentation / API boundary).
- Write operations (Commands) run inside a transaction (`connection.CurrentTransaction`); reads run without one. One transaction per command.
- SQL is always parameterized (Dapper parameters) — never string-concatenate values into SQL.
