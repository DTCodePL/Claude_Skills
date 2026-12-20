---
name: zebrani-fe-primeng-first-minimal-custom-css
description: "Przy budowie komponentów FE w Zebrani.pl maksymalizować użycie PrimeNG i grid Bootstrapa, minimalizować własny CSS per komponent"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 697e5418-d605-4382-b81f-a23b4e780960
  modified: 2026-09-02T10:03:36.581Z
---

Zasada „PrimeNG pierwsze, grid Bootstrapa” jest w `AGENTS.md` (FE · Figma Design System & Brand Assets, FE · Responsive, FE · Styling & Colors) i w globalnej regule „Najpierw gotowa biblioteka”. Zostają dwa szczegóły, których reguły nie mają:

**Why:** właściciel potwierdził ten kierunek 2026-09-02 przy planowaniu layoutu publicznego — UI ma stać na PrimeNG z tokenami presetu, a nie na warstwie własnego CSS; poniższy przypadek pokazał, że „koloruj przez tokeny” nie wystarcza, bo mechanizm stanu (hover/focus) też ma pochodzić z biblioteki.

**How to apply:** zanim dla linku lub elementu nawigacji napiszesz własny SCSS, użyj `<a pButton [link]="true">` (szczegóły niżej); analogiczna zasada po stronie projektowania w Figmie: [primeng-first-in-figma](primeng-first-in-figma.md).

**Przypadek złapany na żywo (2026-09-02, implementacja navbaru i stopki layoutu publicznego):** dwóch subagentów zbudowało zwykłe `<a routerLink>`/`<button>` jako linki nawigacyjne, w całości stylowane ręcznym SCSS — `color`, `:hover`, `:focus-visible { text-decoration: underline }`, `transform` na hover — mimo że kolory szły przez tokeny `--zeb-*`. Użytkownik to złapał wprost w IDE: „czemu używasz `<a>` i stylujesz to hardcodowo zamiast komponentów button od PrimeNG”. To pokazuje, że sama reguła „koloruj przez tokeny” NIE wystarcza — MECHANIZM stanu (hover/focus/kolor) też ma pochodzić z biblioteki, nie tylko jego paleta barw.

Zweryfikowane w kodzie (`node_modules/primeng/fesm2022/primeng-button.mjs`): dyrektywa `ButtonDirective` ma selector `'[pButton]'` **bez ograniczenia do `<button>`** — działa na dowolnym hoście, w tym na `<a>`. Ma gotowe warianty `[link]="true"` („renders the button as a textual link without background or border”) i `[text]="true"` — dokładnie to, czego trzeba dla linku nawigacyjnego/tekstowego, żeby hover/focus/kolor pochodziły z theme'u, a nie z ręcznych selektorów `&:hover`/`&:focus-visible`. Realny wzorzec: `<a routerLink="..." pButton [link]="true">Etykieta</a>` zamiast `<a class="my-link">` + custom CSS na stan.

Uzasadniony wyjątek na własny SCSS przy takim linku zostaje wyłącznie dla tego, czego żaden wariant Buttona nie modeluje — np. trwałe podkreślenie sygnalizujące aktywną pozycję w nawigacji (osobny element/pseudo-element, niezależny od stanu hover/focus samego przycisku).

**Pułapka przy naprawie (2026-09-02, ten sam dzień):** globalna reguła `a { color:...; text-decoration: none; &:hover { underline } }` w `styles.scss` (domyślny styl zwykłych linków treści) przeciekała na `<a pButton>` w całej appce — hover pokazywał podkreślenie pod etykietą przycisku, bo **PrimeNG w ogóle nie ustawia własnego `text-decoration`** (zero wystąpień w `primeng-button.mjs`). Pierwsza, zbyt gorliwa poprawka (`a:not([pButton]) {...cała reguła... }`) wykluczyła `[pButton]` z CAŁEGO bloku, także z bazowego `text-decoration: none` — efekt: linki, które nie miały własnego lokalnego resetu (np. navbar, sekcja konta), dostały podkreślenie **na stałe, nie tylko na hover** (wrócił domyślny styl przeglądarki). Poprawne rozwiązanie: `text-decoration: none` zostaje uniwersalny dla KAŻDEGO `a` (button-styled też), a wykluczeniu `:not([pButton])` podlega wyłącznie kolor + `:hover { underline }`. Zweryfikowane realnym hoverem Playwrighta (`el.matches(':hover')`, nie syntetyczny `dispatchEvent('mouseover')` — ten drugi NIE ustawia stanu `:hover` używanego przez `getComputedStyle`).
