---
name: project_password_requirements_component
description: Shared tp-password-requirements component (strength bar + 5-rule checklist) reused on all password-setting screens (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: b2edf9c1-6daa-4ed2-a459-c1e199150364
---

PBI #627 (parent Feature #34): wydzielono `src/app/shared/components/password-requirements/` (selector `tp-password-requirements`, inputs `password: string`, `showChecklist: boolean`) = jedno źródło wskaźnika siły hasła + listy 5 reguł z odznaczaniem. Zastąpił **4 zduplikowane kopie** w: register, reset-password, owner/settings/security `password-fields`, public buy `buy-form`. Hosty trzymają tylko `passwordValue` (signal) i przekazują `[showChecklist]="ctrl.dirty || ctrl.touched"`.

i18n: wspólny namespace `COMMON.PASSWORD.*` (STRENGTH_WEAK/MEDIUM/STRONG, REQUIREMENTS_LABEL, REQ_MIN_LENGTH/UPPERCASE/LOWERCASE/DIGIT/SPECIAL) we wszystkich 4 językach; usunięto stare per-feature klucze (AUTH.REGISTER / AUTH.RESET_PASSWORD / OWNER.SETTINGS.SECURITY strength+req+PASSWORD_HINT).

Kluczowa zmiana UX: ekran reset/przypomnienie hasła dostał checklistę (wcześniej tylko jedno zdanie-podpowiedź, które usunięto). Próg „Mocna" = 5/5 reguł (sprzężone z bugiem #628 — `score<=2 weak, 3-4 medium, 5 strong`). Reset weryfikowany lokalnie realnym tokenem: POST /auth/forgotPassword → SELECT Users.ResetPasswordToken (raw GUID, TTL 30 min) → /public/auth/resetPassword/{token}. Commit 2f9ea32 (main), PBI #627 → Ready for tests (Piotr T.). Patrz [[project_format_collapses_i18n_arrays]].
