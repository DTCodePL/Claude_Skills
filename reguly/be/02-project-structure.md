## BE · Project Structure

- **Group by feature first, then by layer inside it.** Everything belonging to one feature lives in a single `Features/{Feature}/` directory; inside it, `Api/ Application/ Infrastructure/ Persistence/ Domain/` separate the layers (see BE · Request-Handling Flow §0). A change to one feature touches one folder, not four parallel trees.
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

- **Namespace mirrors the folder path** — `Features/Orders/Application/Queries/GetOrderById/GetOrderByIdQuery.cs` declares `namespace {Project}BE.Features.Orders.Application.Queries.GetOrderById`. This is **enforced**, not advisory: `IDE0130` is `error` in `.editorconfig`, and it works from the command line only because `Directory.Build.props` exposes `RootNamespace` and `ProjectDir` via `CompilerVisibleProperty` — without those two lines the rule silently checks nothing in CI. Namespaces are file-scoped, also enforced (`IDE0161`).
- **Splitting layers removes free visibility.** Files today sitting in a nested namespace see the feature's other types without any `using`. Once `Application/`, `Infrastructure/`, `Persistence/` and `Domain/` become siblings, that stops — a handler reaching for `IAuthRepository` now needs an explicit `using`. This applies to **every** file reaching into another branch, whatever its role: handlers, static classes, validators, controllers. The compiler catches it; just expect it when moving files.
- **A directory that is planned but still empty gets a `.gitkeep`** so the intended structure is visible in the repository even before it has content.
- **The convention DI scan complements explicit registrations — it does not compete with them.** `RepositoriesConfiguration.ConfigureRepositories` (in `StartupSettings/RepositoriesConfiguration.cs`) registers as scoped **every** non-abstract class implementing an interface literally named `I{ClassName}` — so hashers, token services, cycle services and senders all get picked up alongside repositories — but via `TryAddScoped`, so an explicit registration always wins. Consequences worth knowing before touching it:
  - Adding `I{Entity}Repository.cs` + `{Entity}Repository.cs` anywhere is enough; no registration entry needed.
  - Services needing explicit, configuration-dependent registration are registered explicitly in a DI configuration class in `StartupSettings/`; the scan only fills the gap when no explicit entry exists — the extra descriptor the scan would otherwise add is a no-op, not a second registration. Do not "clean up" either side blindly.
  - Some implementations are deliberately named so the scan will **not** match them, because they need explicit, configuration-dependent registration — or a lifetime the scan cannot express (a singleton the scan would register as scoped, silently disabling the intended sharing). A name that does not match the scan is deliberate; do not "fix" it.
  - **The scan runs LAST.** `ApplicationServicesConfiguration.ConfigureApplicationServices` owns the full registration order (the same chain `Startup` used to inline) with `ConfigureRepositories` at the end, so explicit entries are already in place when the scan fills the gaps. `ApplicationServicesConfigurationTests` guards this: exactly one descriptor per application service type, plus a `ValidateOnBuild`/`ValidateScopes` container build.
  - **Do not narrow the scan to names ending in `Repository`** — it would silently unregister the "cycle" services and break DI at runtime.
