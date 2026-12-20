---
name: project_black_body_bg_fullscreen_routes
description: "Bootstrap $body-bg=#09090b (prawie czarny) → pełnoekranowe trasy bez własnego tła pokazują czerń"
metadata: 
  node_type: memory
  type: project
  originSessionId: 6efe7b48-838e-4475-9fa0-bf04ddd65411
---

W [styles.scss](src/styles.scss) Bootstrap jest forwardowany z `$body-bg: #09090b` (prawie czarny) — `<body>` jest czarny. Strony landing/owner/auth nakładają własne jasne tło na swoje kontenery, więc nie widać. ALE każda pełnoekranowa trasa/komponent BEZ własnego `background-color` odsłania czarny body i wygląda jak zepsuty.

Realny przypadek (czerwiec 2026, zgłoszenie usera): `/auth/callback` (SocialCallback) miał `:host` bez tła → po powrocie z logowania social pełen czarny ekran z ledwo widocznym spinnerem „Signing in…". Fix = `social-callback.ts` host `background-color: vars.$white` + branding (logo `/images/logo-small.png` ngOptimizedImage + custom spinner navy + tekst slate-500). Inline style mogą używać SCSS-owych zmiennych bo angular.json: `inlineStyleLanguage: "scss"` + `stylePreprocessorOptions.includePaths: ["src/scss"]` (więc `@use 'variables' as vars`). NIE ruszałem globalnego `$body-bg` (ryzyko regresji modali/backdropów) — fix punktowy per komponent.

Reguła: każdy pełnoekranowy komponent trasy montowany bezpośrednio w app-root (poza layoutami public/owner) MUSI ustawić własny `background-color`. Logo na jasnym tle = `logo-small.png`; na ciemnym = `logo-dark-small.png`.

Przy okazji tego samego zgłoszenia: logout w sidebar.ts nawigował do nieistniejącej trasy `/auth/login` → catch-all `**`→`public/404`; fix = `/public/login`. Powiązane z [[project_landing_blank_hydration_fix]].
