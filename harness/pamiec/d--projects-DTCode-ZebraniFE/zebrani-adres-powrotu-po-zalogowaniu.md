---
name: zebrani-adres-powrotu-po-zalogowaniu
description: "Od 2026-09-15 logowanie MA adres powrotu (?powrot=, biała lista /panel) — DEC-ADRES-POWROTU-PO-ZALOGOWANIU uchyliła pkt 3–4 decyzji z 2026-08-27; obszar personelu w docs to /personel, a w kodzie FE trasa 'sprzedawca'"
metadata: 
  node_type: memory
  type: project
  originSessionId: f0e47b4c-5c1f-4c5b-9b00-b6a56b66ad2d
  modified: 2026-09-15T18:17:26.400Z
---

`DEC-ADRES-POWROTU-PO-ZALOGOWANIU` (2026-09-15, PBI #2114) uchyla pkt 3–4 `DEC-ZACHOWANIE-PO-WYLOGOWANIU`:
`isAuthenticatedGuard` odsyła gościa na `/logowanie?powrot=<state.url>` (bez parametru, gdy cel to `/panel`),
`login.ts` po sukcesie nawiguje pod `safeReturnPath(powrot) ?? '/panel'`. Biała lista: `/panel`,
`/panel/…`, `/panel?…`; odrzucane `//`, `/\`, schemat, > 2000 znaków; odrzucenie ciche. `isGuestGuard`
i kanoniczny `/logowanie` bez zmian.

**Why:** działanie z wiadomości e-mail o puli kodów QR (`/panel/biznes/kody-qr?generuj=1&program={id}`)
bez adresu powrotu lądowało na `/panel` i traciło cel. Stara decyzja przewidywała taki wyjątek,
ale wymagała osobnego rozstrzygnięcia z opisem walidacji — powstała nowa decyzja, nie cicha zmiana.

**How to apply:**
- Rozszerzenie białej listy (np. o personel) = zmiana decyzji, nie kodu.
- Komentarz w `is-authenticated.guard.ts` cytujący „logowanie zawsze kończy się na /panel” jest już
  nieaktualny w starych kopiach — czytaj kod, nie pamięć.
- **Rozjazd sprzed PBI:** dokumentacja nazywa obszar personelu `/personel`
  (DEC-ADRESY-OBSZARU-ZALOGOWANEGO), a `app.routes.ts` ma `path: 'sprzedawca'`. Nie „naprawiaj”
  tego przy okazji — to osobna decyzja.
- Konto `wlasciciel.demo@zebrani.pl` NIE przyjmuje `Zebrani-Admin3!`; do E2E na Kodach QR
  używaj `onboarding-kopia2.demo@` (programy 14–16; ma wolne miejsce, więc nad stroną wisi
  kreator onboardingu — stan sprzed PBI, nie defekt).
