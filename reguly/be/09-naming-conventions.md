## BE · Naming Conventions

| Artifact             | Pattern                          | Example                         |
| -------------------- | -------------------------------- | ------------------------------- |
| Command              | `{Action}{Entity}Command`        | `CreateOrderCommand`            |
| Command handler      | `{Action}{Entity}CommandHandler` | `CreateOrderCommandHandler`     |
| Query                | `{Action}{Entity}Query`          | `GetOrderByIdQuery`             |
| Query handler        | `{Action}{Entity}QueryHandler`   | `GetOrderByIdQueryHandler`      |
| Repository interface | `I{Entity}Repository`            | `IOrdersRepository`             |
| Repository class     | `{Entity}Repository`             | `OrdersRepository`              |
| Parameters class     | `{MethodName}Parameters`         | `CreateOrderParameters`         |
| DAO class            | `{Entity}DAO`                    | `OrderDAO`                      |
| SQL file             | `{MethodName}.sql`               | `GetOrderByIdAsync.sql`         |
