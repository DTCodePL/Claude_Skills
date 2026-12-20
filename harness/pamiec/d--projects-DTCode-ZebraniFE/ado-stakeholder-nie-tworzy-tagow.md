---
name: ado-stakeholder-nie-tworzy-tagow
description: "TF401289 „no permissions to create tags” przy roli Project Admin = poziom dostępu Stakeholder; naprawa to Basic, nie uprawnienie. Piotr ma Basic od 2026-09-26."
metadata:
  node_type: memory
  type: reference
  originSessionId: f44865d2-6a07-4247-a245-7a5e5ce377c7
  modified: 2026-09-26T22:01:51.028Z
---

Błąd ADO **TF401289: The current user does not have permissions to create tags** nie musi znaczyć braku uprawnienia **Create tag definition**. 2026-09-26 Piotr Tuński był Project Administratorem w Zebrani.pl i Project Collection Administratorem w DTCode, a mimo to dostawał 403. Przyczyną był **poziom dostępu Stakeholder**. Dokumentacja Microsoftu: „To add new tags: At least **Basic**”, a w projektach prywatnych Stakeholder nie tworzy nowych tagów niezależnie od ACL.

Naprawa przez REST (PAT z `~/.claude.json` › `mcpServers.azure-devops.env.PERSONAL_ACCESS_TOKEN`, czytać `ConvertFrom-Json -AsHashtable`, bo klucze projektów różnią się wielkością liter):
`PATCH https://vsaex.dev.azure.com/DTCode/_apis/userentitlements/<id>?api-version=7.1-preview.3`, `application/json-patch+json`, `[{"op":"replace","path":"/accessLevel","value":{"accountLicenseType":"express","licensingSource":"account"}}]` (`express` = Basic).

Stan po zmianie: Damian i Piotr mają Basic. Pierwszych 5 użytkowników Basic w organizacji jest darmowych.

**2026-09-27 — Piotr dostał pełnego admina** (na prośbę Damiana), poza dwiema rzeczami wymagającymi decyzji: własnością organizacji (jest tylko jeden właściciel) i płatnym poziomem Basic + Test Plans. Grupy: PCA, Project Collection Build Administrators, w każdym projekcie Project/Build/Release Administrators, w DTCode Endpoint Administrators. Jawne Allow: Git `repoV2` (ForcePush, PolicyExempt, PullRequestBypassPolicy), Build „Manage stage run order”, węzły główne Area/Iteration. Role Administrator: środowiska, połączenia usług, grupy wdrożeniowe (`<projectId>_0` / `<projectId>`) i pule agentów (`agentpoolrole/0`). Grup kont usługowych celowo nie ruszano.

**Audyt uprawnień innego użytkownika:** `GET _apis/accesscontrollists/<ns>?descriptors=<identity descriptor>&includeExtendedInfo=true&recurse=true` zwraca `effectiveAllow`. Pojedynczy wynik bywa mylący (węzły Iteration pokazują brak odczytu, a bity wewnętrzne brakują każdemu), dlatego rozstrzyga porównanie z kontem właściciela (Damian), a nie pełna maska bitów.

**How to apply:** przy 403 na tagach najpierw sprawdź `accessLevel.accountLicenseType` w `userentitlements`, dopiero potem ACL w przestrzeni nazw Tagging (`bb50f182-8e5e-40b8-bc21-e8752a1e7ae2`).
