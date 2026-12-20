## BE · Request-Handling Flow

Every HTTP feature follows a strict layered flow. Never skip a layer or bypass it. Background work follows the project's hosting and cycle conventions instead.

```
Controller  →  MediatR Command/Query  →  Handler  →  Repository  →  .sql file
```

Where each artifact lives: BE · Project Structure, or the project's facts.

### 1. Controller

- Controllers are thin — they only validate input, call `mediator.Send(...)`, and return the result.
- Never put business logic in a controller.
- Create a dedicated Command or Query class for every action.

```csharp
OrderResponse result = await mediator.Send(new GetOrderByIdQuery(request.OrderId), cancellationToken);
```

### 2. Commands & Queries

- **Commands** = write operations (insert, update, delete). **Queries** = read operations. Each operation has its own folder named after it.
- Each operation has two files in its folder:
  - `{OperationName}Command.cs` / `{OperationName}Query.cs` — the MediatR request record/class.
  - `{OperationName}CommandHandler.cs` / `{OperationName}QueryHandler.cs` — implements `IRequestHandler<,>`.
- Handlers contain business logic and call the relevant repository method. They do NOT execute SQL directly.

```csharp
OrderDAO order = await ordersRepository.GetOrderByIdAsync(query.OrderId, cancellationToken);
```

### 3. Repository

- Every entity has `I{Entity}Repository` interface + `{Entity}Repository` implementation.
- Repositories use **Dapper** for data access. They do NOT contain SQL strings inline.
- Load SQL from embedded `.sql` files through the project's `SqlHelper<T>`; the call form is in the project's facts.

```csharp
string sqlQuery = SqlHelper.GetSql(nameof(GetOrderByIdAsync));
await connection.QueryFirstOrDefaultAsync<OrderDAO>(sqlQuery, parameters, connection.CurrentTransaction);
```

### 4. SQL Files

- One `.sql` file per repository method, named exactly like the method. **The SQL folder belongs to the repository class, not to the feature**, and moves with it; where it sits: BE · Project Structure, or the project's facts.
- **Why this is dangerous:** `SqlHelper<T>` builds the embedded-resource name from the namespace and name of the repository class. Move a repository without its SQL folder and there is **no compile error** — the app throws `FileNotFoundException` at the first query. The same trap exists for `.html` resolved by a class's namespace: the files stay in that class's folder.
- The gate for both is the resource-name tests, never the compiler. **Run `dotnet test` after moving any repository.** Beware a third variant: a namespace kept as a _string literal_ in a test — no `using` rewrite and no compiler will catch that one.
- SQL and HTML files are embedded by globs in the `.csproj`: a file under a covered folder needs no project-file edit, one outside the glob is not embedded.
