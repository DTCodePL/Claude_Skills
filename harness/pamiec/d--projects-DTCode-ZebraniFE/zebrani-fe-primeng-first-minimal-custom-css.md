---
name: zebrani-fe-primeng-first-minimal-custom-css
description: "Przy budowie komponentów FE w Zebrani.pl maksymalizować użycie PrimeNG i grid Bootstrapa, minimalizować własny CSS per komponent"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 697e5418-d605-4382-b81f-a23b4e780960
  modified: 2026-09-02T10:03:36.581Z
---

Przy tworzeniu komponentów front-endowych (Zebrani.pl, ale zasada ogólna dla stylu pracy z PrimeNG) używać jak najwięcej gotowych komponentów PrimeNG i biblioteki (kolory, tokeny, warianty) zamiast pisać własny CSS per komponent. Layout/responsywność opierać na gridzie Bootstrapa (`.container`/`.row`/`.col-*`), nie na własnych rozwiązaniach.

**Why:** Użytkownik wprost potwierdził to jako standard pracy przy planowaniu implementacji layoutu publicznego (2026-09-02) — chce, żeby UI opierało się na PrimeNG design system z podpiętymi własnymi kolorami (tokeny presetu), a nie na warstwie custom CSS nałożonej na komponenty. To rozwinięcie już istniejącej twardej zasady z `CLAUDE.md` („Style PrimeNG tylko przez theming, nigdy `::ng-deep` ani `.p-*`”) — feedback podkreśla kierunek „maksимum biblioteki” jako pozytywną preferencję, nie tylko zakaz.

**How to apply:** Zanim dla nowego elementu UI napiszesz własny SCSS, sprawdź czy PrimeNG ma gotowy komponent/wariant, który da się dopiąć tokenami. Własny SCSS zostaw wyłącznie na to, czego biblioteka i grid nie dają — pozycjonowanie, animacje (patrz `FE · Animations` w `CLAUDE.md`), i jawnie nazwane wyjątki bespoke (jak `zeb-pin-cells`). Dotyczy też sytuacji, gdy implementujesz layout z Figmy: makieta ustala wygląd, ale nie zwalnia z reguły „PrimeNG pierwsze” — patrz [primeng-first-in-figma](primeng-first-in-figma.md) dla analogicznej zasady po stronie projektowania w Figmie.

**Przypadek złapany na żywo (2026-09-02, implementacja navbaru i stopki layoutu publicznego):** dwóch subagentów zbudowało zwykłe `<a routerLink>`/`<button>` jako linki nawigacyjne, w całości stylowane ręcznym SCSS — `color`, `:hover`, `:focus-visible { text-decoration: underline }`, `transform` na hover — mimo że kolory szły przez tokeny `--zeb-*`. Użytkownik to złapał wprost w IDE: „czemu używasz `<a>` i stylujesz to hardcodowo zamiast komponentów button od PrimeNG”. To pokazuje, że sama reguła „koloruj przez tokeny” NIE wystarcza — MECHANIZM stanu (hover/focus/kolor) też ma pochodzić z biblioteki, nie tylko jego paleta barw.

Zweryfikowane w kodzie (`node_modules/primeng/fesm2022/primeng-button.mjs`): dyrektywa `ButtonDirective` ma selector `'[pButton]'` **bez ograniczenia do `<button>`** — działa na dowolnym hoście, w tym na `<a>`. Ma gotowe warianty `[link]="true"` („renders the button as a textual link without background or border”) i `[text]="true"` — dokładnie to, czego trzeba dla linku nawigacyjnego/tekstowego, żeby hover/focus/kolor pochodziły z theme'u, a nie z ręcznych selektorów `&:hover`/`&:focus-visible`. Realny wzorzec: `<a routerLink="..." pButton [link]="true">Etykieta</a>` zamiast `<a class="my-link">` + custom CSS na stan.

Uzasadniony wyjątek na własny SCSS przy takim linku zostaje wyłącznie dla tego, czego żaden wariant Buttona nie modeluje — np. trwałe podkreślenie sygnalizujące aktywną pozycję w nawigacji (osobny element/pseudo-element, niezależny od stanu hover/focus samego przycisku).

**Pułapka przy naprawie (2026-09-02, ten sam dzień):** globalna reguła `a { color:...; text-decoration: none; &:hover { underline } }` w `styles.scss` (domyślny styl zwykłych linków treści) przeciekała na `<a pButton>` w całej appce — hover pokazywał podkreślenie pod etykietą przycisku, bo **PrimeNG w ogóle nie ustawia własnego `text-decoration`** (zero wystąpień w `primeng-button.mjs`). Pierwsza, zbyt gorliwa poprawka (`a:not([pButton]) {...cała reguła... }`) wykluczyła `[pButton]` z CAŁEGO bloku, także z bazowego `text-decoration: none` — efekt: linki, które nie miały własnego lokalnego resetu (np. navbar, sekcja konta), dostały podkreślenie **na stałe, nie tylko na hover** (wrócił domyślny styl przeglądarki). Poprawne rozwiązanie: `text-decoration: none` zostaje uniwersalny dla KAŻDEGO `a` (button-styled też), a wykluczeniu `:not([pButton])` podlega wyłącznie kolor + `:hover { underline }`. Zweryfikowane realnym hoverem Playwrighta (`el.matches(':hover')`, nie syntetyczny `dispatchEvent('mouseover')` — ten drugi NIE ustawia stanu `:hover` używanego przez `getComputedStyle`).
