---
name: project_sms_reminders_design
description: SMS reminder copy/spec designed from TachoReminder email mocks — encoding + length decisions for future SMS-send implementation
metadata: 
  node_type: memory
  type: project
  originSessionId: e2cf05d8-367e-43b0-9e57-045e72a13dc2
---

SMS wersje powiadomień TachoReminder (odpowiednik maili [[reference_figma_file]]) — zaprojektowane jako nowe frame'y w Figmie na stronie `Mail/ReminderNotifications` (node 785:158), pod makietami maili. Master frame id `1369:158`.

**Decyzje (ważne przy implementacji wysyłki SMS w BE):**
- Kodowanie **GSM-7, BEZ polskich diakrytyków** (ą ć ę ł ń ó ś ź ż). Jeden taki znak → cały SMS leci UCS-2 = 70/67 zn./segment (połowa pojemności). Dlatego treść transliterowana: „zł"→„zl", „dziś"→„DZIS", „minął"→„minal". Limit: 160 zn. = 1 SMS, 153 zn./segment w wiadomości łączonej (concatenated/UDH).
- **Sender ID: `TachoPing`** (alfanumeryczny ≤11 zn., jednokierunkowy).
- CTA „Zobacz flotę" → krótki link z tokenem per-odbiorca: `tachoping.pl/r/{token}` (deep-link, ~20 zn.). W makietach placeholder `tachoping.pl/f`.
- **Zasada wysyłki: 1 encja = 1 SMS; kilka encji = JEDNA wiadomość łączona** (concatenated, kilka segmentów), nie N osobnych SMS-ów. Encja = jedno auto (tachograf, nr rej.) lub jeden kierowca (karta, nazwisko). Wszystkie terminy danego właściciela schodzą w jednej wysyłce.
- 5 scenariuszy pilności (band/kolor): T-7 amber `#d38b11` (informacyjnie), T-3 orange `#ea580c` (pilne), T-1 red `#b91c1c` (ostatni dzień, dziś), T+1 darkred `#991b1b` (po terminie), oraz zbiorczy (digest lista pozycji posortowana wg pilności).
- Długości pojedynczych: T-7 104 zn., T-3 96, T-1 118, T+1 116, karta-kierowcy 126 — wszystkie **1 SMS**. Zbiorczy 4 pozycje = 218 zn. = **2 SMS**.
- Reguła kciuka kosztu: nagłówek+link ≈60 zn., każda pozycja listy ≈38–43 zn. → ~3 pozycje na segment (153 zn.). UA/RU (cyrylica=UCS-2, 67 zn./seg) → segmentów ~2× więcej, treść trzymać krócej.
- Bez emoji (część wymusza UCS-2). Daty format DD.MM.
