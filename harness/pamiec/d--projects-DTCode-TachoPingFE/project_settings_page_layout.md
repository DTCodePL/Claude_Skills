---
name: project-settings-page-layout
description: Owner settings page desktop layout + scroll-spy side nav (PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: b6d7698d-8c4b-48bd-aeb4-207dce62acd4
---

Strona `/owner/settings` (`src/app/owner/components/settings/`) to dwukolumnowy desktop layout zbudowany w PBI #387 (feature #386 „Ustawienia właściciela konta"):

- `Settings` (host) — trzyma scroll-spy: `IntersectionObserver` + strażnik krawędzi dołu (rAF scroll listener), obserwuje `.settings__section` względem kontenera przewijania panelu `.owner-layout__main` (NIE window — patrz [[project_panel_inner_scroll_container]]). Klik w nav → `scrollIntoView({behavior:'smooth'})`.
- `SettingsSideNav` (`side-nav/`) — przyklejona (sticky) nawigacja 220px, scroll-spy. Aktywny item: tło `$green-success`, dot+tekst `$green-dark`, semibold. „Konto" = `danger`: czerwony, separator powyżej.
- `SettingsPlaceholderSection` (`placeholder-section/`) — TYMCZASOWA karta (nagłówek + notka „wkrótce") dla 6 sekcji jeszcze niezbudowanych.

WAŻNE: tylko sekcja „Subskrypcja" (`subscription-settings/`) jest pełna. Sekcje owner/invoice/contact/security/history/account to placeholdery — pełną treść dostarczają OSOBNE PBI #389 (faktura), #390 (kontakt), #391 (hasło), #392/#393/#394 (subskrypcja: pojazdy/płatność/anulowanie), #395 (zgody), #396 (usunięcie konta). Robiąc którekolwiek z nich: podmień placeholder w `settings.html` na realny komponent (zachowaj `id="sec-*"` + `class="settings__section"`, by scroll-spy działał). Mobile = PBI #388 (na razie nav ukryty < 768px).

AKTUALIZACJA (2026-06-08): sekcja „Właściciel konta" (`sec-owner`) + pozycja nav „Właściciel" **USUNIĘTE** z desktop i mobile (FE + Figma) — imię/nazwisko/e-mail logowania duplikowały dane nagłówka. Dane konta pokazujemy RAZ w nowym wspólnym `SettingsProfileCard` (`settings/profile-card/`): awatar z inicjałami + nazwa + e-mail + badge „Właściciel"; na mobile to pierwszy element listy, na desktop pierwszy element `.settings__content` (nad sekcjami). Nazwa = `imię nazwisko`, a gdy brak → część e-maila przed `@` (`email.split('@')[0]`) — ta sama logika co w `OwnerSidebar`. Klucze `OWNER.SETTINGS.OWNER.*` i `MOBILE.ROW.LOGIN_EMAIL` zostały w locale, ale są już nieużywane. Czcionka Figmy: patrz [[reference_figma_file]].

i18n pod `OWNER.SETTINGS.NAV.*`, `OWNER.SETTINGS.{OWNER,INVOICE,CONTACT,SECURITY,HISTORY,ACCOUNT}.{TITLE,SUBTITLE}`, `PAGE_TITLE`, `PLACEHOLDER_NOTE` (4 locale). Route został `/owner/settings` (ang. konwencja jak dashboard/event-log), mimo że DevOps opisuje go jako `/ustawienia`.
