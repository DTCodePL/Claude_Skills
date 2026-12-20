---
name: project_ngx_toastr_to_hot_toast
description: ngx-toastr (porzucony) → @ngxpert/hot-toast za fasadą ToastService; toasty tylko przez ToastService
metadata: 
  node_type: memory
  type: project
  originSessionId: d5f9289c-9913-4aff-a3e5-7b1b97b24a97
---

Migracja z porzuconego `ngx-toastr` (repo zarchiwizowane ~03.2026, peer Angular 21 maskowany przez
`legacy-peer-deps` na Angular 22) na **`@ngxpert/hot-toast`** — wykonana 2026-07-15.

**Architektura:** toasty idą WYŁĄCZNIE przez własną fasadę `ToastService`
(`src/app/shared/services/toast.service.ts`, alias `@shared/services/toast.service`). NIE wstrzykiwać
`HotToastService` bezpośrednio — fasada deleguje i odtwarza `preventDuplicates` przez stabilne
`id = \`${type}:${message}\``. Metody `.success/.error/.warning/.info(message: string)` — sygnatura 1:1 jak
stary ngx-toastr, więc 148 wywołań w 58 plikach zostało nietkniętych; zmienił się tylko import + typ w
`inject`. Config globalny w `provideHotToastConfig` (app.config.ts): top-right, 1500 ms, `dismissible`,
per-typ `className` (`app-toast--*`) + `iconTheme`. Branding w `src/scss/toasts.scss` (klasy
`.hot-toast-bar-base`/`app-toast--*`, zmienne SCSS). CLAUDE.md + copilot-instructions.md zaktualizowane
(sekcja „Notifications (Toasts)"). Zależności: `+@ngxpert/hot-toast ^6.3.1`, `+@ngneat/overview ^8.1.0`
(peer, jawnie!), `-ngx-toastr`. `.npmrc legacy-peer-deps=true` ZOSTAJE (patrz [[project_ng_bootstrap_legacy_peer_deps]]).

**E2E (Playwright, 2026-07-15) — PRZESZŁO:** npm install OK (peer >=21 działa na Angular 22), FE build z hot-toast
bez błędów, ścieżka `@ngxpert/hot-toast/styles.css` rozwiązuje się (warunek `style` w exports). Zweryfikowane
na żywo (BE 7233 + FE 4200): error toast (role=alert/aria-live=assertive z configu, tło #fef2f2, border #ef4444,
tekst tłumaczony), success (role=status/polite, #e9fef6/#10b981), dedup (id=typ:treść → peak 1 mimo 2 requestów),
brak błędów JS hot-toasta, auto-dismiss ~1500 ms, animacje CSS (hotToastEnterAnimation, nie @angular/animations).
warning/info nietriggerowane na żywo (ta sama ścieżka fasady + config, mechanizm potwierdzony przez error).

**NAPRAWIONY BUG (podczas E2E):** border był przezroczysty — reguła bazowa `.hot-toast-bar-base.app-toast`
(2 klasy) biła `.app-toast--error` (1 klasa). Fix w `src/scss/toasts.scss`: selektory dwuklasowe
`.app-toast.app-toast--*`. Potwierdzone: border renderuje się poprawnie.

**OTWARTA DECYZJA:** przycisk ✕ hot-toasta ma zaszyty `aria-label="Close"` (angielski, NIE tłumaczony) —
łamie regułę i18n z CLAUDE.md (aria-label też przez ngx-translate). Ma dostępną nazwę (AXE OK), ale zawsze EN
niezależnie od języka aplikacji. Do decyzji: zaakceptować czy dorobić shim tłumaczący label.

**Pozostały gotcha:** ikony domyślne hot-toasta (przekolorowane `iconTheme`), NIE kafelek 36×36 jak w ngx-toastr;
1:1 wymaga własnych `TemplateRef` (opcjonalne).

Plan: `C:\Users\Damian\.claude\plans\musimy-pozby-si-ngx-luminous-hopper.md`.
User sam robi `npm install` + `npm run build` (patrz [[feedback_user_runs_build]]); lint:fix + format do
uruchomienia PO instalacji (import `@ngxpert/hot-toast` inaczej się nie rozwiąże).
