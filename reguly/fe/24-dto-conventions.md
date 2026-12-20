## FE · DTO Conventions

- Place DTOs in `[feature]/DTO/Requests/` and `[feature]/DTO/Responses/`.
- Name the file after the service method, kebab-case + `.request.ts` / `.response.ts` (e.g. `login.request.ts` → `LoginRequest`).
- Each folder has a barrel `index.ts` re-exporting its DTOs; import via the barrel (`import { ... } from '../DTO/Requests'`).
