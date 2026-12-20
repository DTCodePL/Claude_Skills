## BE · Request-Handling Flow

Every feature follows a strict layered flow. Never skip a layer or bypass it.

```
Controller  →  MediatR Command/Query  →  Handler  →  Repository  →  .sql file
```

### 0. The two tiers: feature first, layer inside it

**`Features/{Feature}/` is the top tier. The layer is a folder INSIDE the feature.** A file's full path is:

```
Features/Auth/Application/Commands/Login/LoginCommandHandler.cs
         ^^^^ feature     ^^^^^^^^^^^ layer inside that feature
```

| Layer folder      | What lives there                                                                                                                                                   |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `Api/`            | the controller(s) plus `Dto/Requests/` and `Dto/Responses/` — the HTTP contract                                                                                    |
| `Application/`    | `Commands/{Op}/`, `Queries/{Op}/`, handlers, validators, result models, logic shared between use cases, and "cycle" services (the logic of a non-HTTP entry point) |
| `Infrastructure/` | adapters to the outside world: password hashers, token services, cookie writers, SMS gateways, SMTP/IMAP clients, template renderers, `BackgroundService` hosts    |
| `Persistence/`    | the repository, its interface, its DAOs, and **its own** `Sql/{RepositoryName}/`                                                                                   |
| `Domain/`         | `Enums/`, `Exceptions/`, constants, and pure dependency-free logic                                                                                                 |

The feature root keeps **only** the options class that governs the whole feature (`{Feature}Options`) — or nothing at all.

> **These are NOT top-level Clean Architecture projects**, despite sharing their names. They are folders inside one feature, and `Features/` stays above them. There is never a global `Commands/` folder: commands distribute across features first.

Rules that come with this tier:

- A layer that grows a coherent concern gets a sub-folder inside that layer (`Infrastructure/{Concern}/`). A concern spanning layers **repeats its name in each layer it touches**. That repetition is the accepted cost of the layer tier, not an accident.
- Adapter options live with their adapter (each options class beside the adapter it configures), never in one bag.
- An exception thrown by exactly one operation stays with that operation; one thrown from several places goes to `Domain/Exceptions/`.
- **Feature-split threshold:** when `Application/Commands/` + `Queries/` of one feature exceeds ~15 operations, the feature covers two things and must split into two features (`Auth` → `Auth` + `AccountRecovery`). This — not the layer tier — is what keeps operation folders navigable.
- Size is not a criterion: a small feature gets the same shape as a large one. Two competing layouts in one repository are worse than a redundant folder in a small feature. A layer with nothing in it simply does not exist (`Orders` has no `Infrastructure/`, because it has no adapters).

### 1. Controller

- Lives in its feature's `Api/` folder: `Features/{Feature}/Api/{Feature}Controller.cs`. A second controller sits in the same `Api/` folder — do **not** add a `Controllers/` sub-folder.
- Controllers are thin — they only validate input, call `mediator.Send(...)`, and return the result.
- Never put business logic in a controller.
- Create a dedicated Command or Query class for every action.

```csharp
OrderResponse result = await mediator.Send(new GetOrderByIdQuery(request.OrderId), cancellationToken);
```

### 2. Commands & Queries (`Features/{Feature}/Application/Commands/` / `.../Queries/`)

- **Commands** = write operations (insert, update, delete). Place in `Features/{Feature}/Application/Commands/{OperationName}/`.
- **Queries** = read operations. Place in `Features/{Feature}/Application/Queries/{OperationName}/`.
- Each operation has two files in its folder:
  - `{OperationName}Command.cs` / `{OperationName}Query.cs` — the MediatR request record/class.
  - `{OperationName}CommandHandler.cs` / `{OperationName}QueryHandler.cs` — implements `IRequestHandler<,>`.
- Handlers contain business logic and call the relevant repository method. They do NOT execute SQL directly.

```csharp
OrderDAO order = await ordersRepository.GetOrderByIdAsync(query.OrderId, tenantId, cancellationToken);
```

### 3. Repository

- Every entity has `I{Entity}Repository` interface + `{Entity}Repository` implementation, both in the feature's `Persistence/` folder: `Features/{Feature}/Persistence/I{Entity}Repository.cs` and `.../{Entity}Repository.cs`.
- Repositories use **Dapper** for data access. They do NOT contain SQL strings inline.
- Load SQL from embedded `.sql` files via `SqlHelper.GetSql("{MethodName}")`.
- DAOs sit next to the repository in `Persistence/`. Parameter classes sit next to it too, as `{MethodName}Parameters.cs` — move them into `Persistence/Parameters/` once a feature accumulates several.
- A feature with several repositories may group each under its own concern folder inside `Persistence/` (e.g. `Persistence/{Concern}/`), each carrying its own `Sql/` subtree.

```csharp
string sqlQuery = SqlHelper.GetSql("GetOrderByIdAsync");
await connection.QueryFirstOrDefaultAsync<OrderDAO>(sqlQuery, parameters, connection.CurrentTransaction);
```

### 4. SQL Files — `Sql/` sits NEXT TO the repository class, in its namespace

- One `.sql` file per repository method. Name matches the method name exactly.
- **The `Sql/` folder belongs to the repository class, not to the feature.** It lives beside the `.cs` file, so it moves whenever the class moves. Example: `Features/Orders/Persistence/Sql/OrdersRepository/GetOrderByIdAsync.sql`; when a repository sits in a concern folder, so does its SQL — `Features/Orders/Persistence/Auditing/Sql/OrderAuditRepository/InsertEntryAsync.sql`.
- **Why this is not a matter of taste, and why getting it wrong is dangerous:** `SqlHelper<T>` builds the embedded-resource name from the class's namespace — `typeof(T).Namespace + ".sql." + typeof(T).Name + "." + fileName`. Move a repository without its `Sql/` folder and there is **no compile error**; the app throws `FileNotFoundException` at the first query against the database. The same trap exists a second time for `.html`: a class resolving embedded HTML by its own namespace requires the `.html` files to stay in the same folder as that class.
- The gate for both is the test suite (the resource-name tests per feature), never the compiler. **Run `dotnet test` after moving any repository.** Beware a third variant: a namespace kept as a _string literal_ in a test — no `using` rewrite and no compiler will catch that one.
- SQL and HTML files are embedded resources via the recursive globs `**\*.sql` and `**\*.html` already in the project's `.csproj` — adding a file needs no project-file edit.
