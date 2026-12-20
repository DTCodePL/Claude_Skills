## BE · Project Structure

### The two tiers: feature first, layer inside it

**`Features/{Feature}/` is the top tier. The layer is a folder INSIDE the feature** — `Api/ Application/ Infrastructure/ Persistence/ Domain/` — so a change to one feature touches one folder, not four parallel trees. A file's full path is:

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

The feature root keeps the options class of the whole feature (`{Feature}Options`) — or nothing; a project may also keep the feature's explicit DI configuration class there (its facts say so).

> **These are NOT top-level Clean Architecture projects**, despite sharing their names. They are folders inside one feature, and `Features/` stays above them. There is never a global `Commands/` folder: commands distribute across features first.

Rules that come with this tier:

- A layer that grows a coherent concern gets a sub-folder inside that layer (`Infrastructure/{Concern}/`). A concern spanning layers **repeats its name in each layer it touches**. That repetition is the accepted cost of the layer tier, not an accident.
- Adapter options live with their adapter (each options class beside the adapter it configures), never in one bag.
- An exception thrown by exactly one operation stays with that operation; one thrown from several places goes to `Domain/Exceptions/`.
- **Feature-split threshold:** when `Application/Commands/` + `Queries/` of one feature exceeds ~15 operations, the feature covers two things and must split into two features (`Auth` → `Auth` + `AccountRecovery`). This — not the layer tier — is what keeps operation folders navigable.
- Size is not a criterion: a small feature gets the same shape as a large one. Two competing layouts in one repository are worse than a redundant folder in a small feature. A layer with nothing in it simply does not exist (`Orders` has no `Infrastructure/`, because it has no adapters).

### Where the flow's artifacts live

- **Controller:** `Features/{Feature}/Api/{Feature}Controller.cs`. A second controller sits in the same `Api/` folder — do **not** add a `Controllers/` sub-folder.
- **Commands and Queries:** `Features/{Feature}/Application/Commands/{OperationName}/` and `.../Queries/{OperationName}/`.
- **Repository:** `I{Entity}Repository` and `{Entity}Repository` in the feature's `Persistence/` folder. DAOs sit next to the repository. Parameter classes sit next to it too, as `{MethodName}Parameters.cs` — move them into `Persistence/Parameters/` once a feature accumulates several. A feature with several repositories may group each under its own concern folder inside `Persistence/`, each carrying its own `Sql/` subtree: `Features/Orders/Persistence/Auditing/Sql/OrderAuditRepository/InsertEntryAsync.sql`.

### Colocation, promotion and artifact homes

- **Colocation + promotion**, the same rule the frontend uses: an artifact lives next to its only consumer. When a second consumer appears, promote it to the lowest common ancestor. The ladder is: operation folder (`Application/Commands/{OperationName}/`) → layer folder (`Application/`, `Persistence/`, …) → feature folder (`Features/{Feature}/`) → `Common/`. **Promoting to `Common/` before a second feature actually needs the artifact is a mistake** — `Common/` is for code shared by multiple features today, not for code that might be reused "someday". A DAO, helper, or exception used by exactly one feature stays in that feature's folder even if it feels generic. Conversely, something under `Features/` that has no controller and no operation is not a feature at all: shared cross-cutting code used by two features belongs in `Common/`.
- **Where the artifacts the flow does not mention go** — every one of these used to end up loose in the feature root, which is exactly how the roots became dumping grounds:

  | Artifact                                                           | Home                                                       |
  | ------------------------------------------------------------------ | ---------------------------------------------------------- |
  | Options POCO for the whole feature                                 | feature root (`{Feature}Options.cs`)                       |
  | Options POCO for one adapter                                       | beside that adapter (`{Adapter}Options.cs`)                |
  | `BackgroundService` / hosted service                               | `Infrastructure/{Concern}/` — it is a host, not logic      |
  | "Cycle" service (one pass of background work)                      | `Application/{Concern}/` — it is logic, not a host         |
  | External-system client (SMTP, IMAP, HTTP gateway)                  | `Infrastructure/{Concern}/`                                |
  | Hasher, token generator, cookie writer, renderer                   | `Infrastructure/{Concern}/`                                |
  | Static helper with no dependencies (normalizer, masker, constants) | `Domain/`                                                  |
  | Helper shared by two handlers of the same feature                  | `Application/`                                             |

- Reference layout (read the live tree under the backend project for the current state — it is the source of truth, this is illustrative):

  ```
  {Project}BE/
  ├── Common/                     # shared by 2+ features — promote here only once a second consumer exists
  │   ├── Behaviors/               # MediatR pipeline behaviors (ValidationBehavior, ...)
  │   ├── Exceptions/              # AppException and its subclasses
  │   ├── Helpers/
  │   │   └── Sql/                 # SqlHelper<T>, IResourceProvider, AssemblyResourceProvider
  │   ├── Models/
  │   ├── Persistence/             # DapperWrapper, type handlers, PersistenceConfiguration
  │   ├── Validation/
  │   └── BaseRepository.cs
  ├── Features/
  │   └── Orders/                  # one feature; layers live INSIDE it
  │       ├── Api/
  │       │   ├── OrdersController.cs
  │       │   └── Dto/
  │       │       ├── Requests/
  │       │       └── Responses/
  │       │           └── OrderResponse.cs
  │       ├── Application/
  │       │   ├── Commands/
  │       │   │   └── {OperationName}/
  │       │   └── Queries/
  │       │       └── GetOrderById/
  │       │           ├── GetOrderByIdQuery.cs
  │       │           └── GetOrderByIdQueryHandler.cs
  │       ├── Infrastructure/      # omitted entirely when the feature has no adapters
  │       ├── Persistence/
  │       │   ├── IOrdersRepository.cs
  │       │   ├── OrdersRepository.cs
  │       │   ├── OrderDAO.cs
  │       │   └── Sql/             # belongs to the repository class — moves with it
  │       │       └── OrdersRepository/
  │       │           └── GetOrderByIdAsync.sql
  │       └── Domain/
  │           ├── Enums/
  │           └── Exceptions/
  ├── Middleware/
  ├── Properties/
  ├── Scripts/
  └── StartupSettings/
  ```

### Namespaces, visibility and the DI scan

- **Namespace mirrors the folder path** — `Features/Orders/Application/Queries/GetOrderById/GetOrderByIdQuery.cs` declares `namespace {Project}BE.Features.Orders.Application.Queries.GetOrderById`. Enforce it with `IDE0130` at `error` severity in `.editorconfig`; it works from the command line only when `Directory.Build.props` exposes `RootNamespace` and `ProjectDir` via `CompilerVisibleProperty` — without those two lines the rule silently checks nothing in CI. Namespaces are file-scoped, also enforced (`IDE0161`).
- **Splitting layers removes free visibility.** Files today sitting in a nested namespace see the feature's other types without any `using`. Once `Application/`, `Infrastructure/`, `Persistence/` and `Domain/` become siblings, that stops — a handler reaching for `IAuthRepository` now needs an explicit `using`. This applies to **every** file reaching into another branch, whatever its role: handlers, static classes, validators, controllers. The compiler catches it; just expect it when moving files.
- **A directory that is planned but still empty gets a `.gitkeep`** so the intended structure is visible in the repository even before it has content.
- **A convention DI scan complements explicit registrations — it does not compete with them.** Where the project registers repositories by a scan (its facts name the class), the scan registers as scoped **every** non-abstract class implementing an interface literally named `I{ClassName}` — so hashers, token services, cycle services and senders all get picked up alongside repositories — but via `TryAddScoped`, so an explicit registration always wins. Consequences worth knowing before touching it:
  - Adding `I{Entity}Repository.cs` + `{Entity}Repository.cs` anywhere is enough; no registration entry needed.
  - Services needing explicit, configuration-dependent registration are registered explicitly in a DI configuration class; the scan only fills the gap when no explicit entry exists — the extra descriptor the scan would otherwise add is a no-op, not a second registration. Do not "clean up" either side blindly.
  - Some implementations are deliberately named so the scan will **not** match them, because they need explicit, configuration-dependent registration — or a lifetime the scan cannot express (a singleton the scan would register as scoped, silently disabling the intended sharing). A name that does not match the scan is deliberate; do not "fix" it.
  - **The scan runs LAST:** one class owns the full registration order with the scan at the end, so explicit entries are already in place when it fills the gaps. A DI guard test allows one descriptor per application service type (listed exceptions aside) and builds the container with `ValidateOnBuild`/`ValidateScopes`.
  - **Do not narrow the scan to names ending in `Repository`** — it would silently unregister the "cycle" services and break DI at runtime.
