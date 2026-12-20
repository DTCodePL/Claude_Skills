---
name: project_notification_bell_redesign
description: Notification bell (dzwonek) redesigned — timeline + per-row severity icon + read/unread + clear-all; FE+BE+Figma
metadata: 
  node_type: memory
  type: project
  originSessionId: dc2ab641-9814-47b2-8353-f2f47170808c
---

Przeprojektowany dzwonek powiadomień (`tp-notification-list` / `tp-notification-bell`):
- **Oś czasu** zamiast grupowania po ważności (`sortedItems` = sort po `createdAt` desc), ikona pilności (Critical/Warning/Info) PRZY KAŻDYM wierszu w kolorowym kółku.
- **Nieprzeczytane** wyraźne: lewa listwa `$primary` + tło `rgba($navy-700,0.06)` + pogrubiony ciemny tekst; przeczytane wyciszone. Stary „dot" → tylko sr-only.
- **Ikona „odrzuć" = kosz** (`faTrashCan`), tylko dla informacyjnych (IsActionable=0).
- **Mobile = bottom-sheet** (≤991.98px): `tp-bell__panel` przyklejony do dołu, pełna szerokość, zaokrąglona góra (18px), uchwyt `tp-bell__handle`, przyciemnione tło (50%) + slide-up — spójne z globalnym [[_sheet]] (wartości skopiowane, NIE reużywa klas `.sheet-*`). Desktop (≥992px) zostaje dropdownem top-right. To wyrównało kod do Figmy mobile (wcześniej mobile pokazywał ten sam dropdown).
- **„Usuń wszystkie"** (stopka panelu): FE `NotificationService.clearAll()` (gated `canClearAll`) → `POST notifications/clear` → `ClearNotificationsCommand`: `DismissAllInformationalAsync` (ta sama reguła co pojedynczy dismiss) + `MarkReadAsync(null)`. Sprawy do podjęcia ZOSTAJĄ (i tak wskrzesza je reconciler — patrz [[project_inapp_notification_center]]). BEZ migracji (tylko UPDATE StateId). i18n CLEAR_ALL ×4.
- GOTCHA architektoniczny: reconciler (`ReconcileAsync.sql` krok 3) wstawia nowy Active, gdy brak wiersza Active dla (UserId, SourceKey) — IGNORUJE Dismissed. Więc dismiss czegokolwiek reconciler-managed (typy 1-4,6-10,12,13) wraca ≤15 min; trwale znikają tylko typy-momenty 5/11. Dlatego „usuń wszystkie" = tylko informacyjne + mark-read (decyzja usera).

Figma (klucz [[reference_figma_file]] aF4IGcuZGCT2rgdl1o9E7g): dzwonek ŻYJE w wariantach komponentu dashboardu (NIE rób osobnego mocka — user tego nie chce):
- Desktop: komponent **14:512** „Page=Dashboard, Notification=True, IsAdmin=False"; panel = frame **1555:158** „Notification panel (open) — #575" (Header 1555:159 zostaje, Body przebudowane).
- Mobile: komponent **14:1233** „Drawer=No, Page=Dashboard, Notification=Yes"; sheet = frame **1560:158** „Notification sheet content — #575".
Plik jest capture-based (brak DS komponentów/zmiennych) → budowane płaskimi ramkami z literalną paletą; panel/sheet to zwykłe FRAME (dzieci absolutne), więc Body buduję jako VERTICAL auto-layout i ręcznie pozycjonuję footer + resize panelu. GOTCHA: tekst zawijany w auto-layout — NIE `layoutSizingHorizontal='FILL'` (zostaje width 0); ustaw `textAutoResize='HEIGHT'` + `layoutSizingHorizontal='FIXED'` + `resize(tw, h)` z policzoną szerokością.
