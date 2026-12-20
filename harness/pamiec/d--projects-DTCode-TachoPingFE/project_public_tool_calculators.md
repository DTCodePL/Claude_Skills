---
name: project_public_tool_calculators
description: "Konwencje kalkulatorów publicznych /public/narzedzia (kit, plurale, ADO Feature"
metadata: 
  node_type: memory
  type: project
  originSessionId: 0816676b-7aeb-4c21-b148-22e5c7afc0ab
---

Publiczne narzędzia-kalkulatory żyją w `src/app/public/components/tools/<slug>/`,
trasa `/public/narzedzia/<slug>` (routes w `tools.routes.ts`), layout owija
`public-module` (nagłówek/stopka). Trzy: `obligation-checker` (czy-mam-obowiazek,
gotowy), `penalty-risk` (ryzyko-kar — **zrobiony**, PBI #1034), `reading-schedule`
(terminarz-odczytow — **zrobiony**, PBI #1041; 1:1 z prototypu HTML, datepicker
ng-bootstrap zamiast `<input type=date>`, util `shared/utils/calendar-*` Google/Outlook/.ics,
pop-up CTA = `.tpc-modal`, dropdown = `.tpc-caldrop`, `.tpc-input` w kicie).

**Style:** współdzielone prymitywy `.tpc-*` w `src/scss/_tools-kit.scss` (pod
`.tpc-tool`, wpięte globalnie w styles.scss → **NIE liczą się do budżetu stylu
komponentu** 6/8 kB). Tam: card/btn/eyebrow/title/lead/badge/reminders/disclaimer/
sources/mono + dodane przeze mnie kontrolki formularza (`.tpc-stepper`,
`.tpc-countries/.tpc-country`+`.tpc-on`, `.tpc-slider`, `.tpc-segment`, `.tpc-field/
.tpc-lbl/.tpc-hint`, `.tpc-card-title/.tpc-card-sub`). Część specyficzną dla
narzędzia (np. panel wyniku) trzymaj w SCSS komponentu jako `.<slug>__*`. Paleta
to zmienne z `_variables.scss` (slate/navy/green/red…); cienie rgba inline jak w
kicie; ring = `rgba($navy-700,.18)`.

**Liczebniki (plural):** wzorzec jak `pricing-calculator`/`buy-configurator` —
`inject(LanguageService).currentLang` (sygnał) + `new Intl.PluralRules(lang).select(n)
.toUpperCase()` → płaski klucz i18n `PREFIX_${KATEGORIA}` (np. `VAN_WORD_ONE/FEW/
MANY/OTHER`). NIE `translate.getDefaultLang()` (tu API to `getCurrentLang()/
getFallbackLang()`). i18n każdego narzędzia pod `TOOLS.<NAZWA>.*` w 4 plikach;
SEO pod `SEO.TOOLS_<NAZWA>` + breadcrumb (już istnieją dla wszystkich trzech).

**ADO:** PBI kalkulatorów idą pod **Epic #67 „Moduły" → Feature #68 „Public"**,
tytuł wg konwencji `Kalkulator „X" — /public/narzedzia/<slug>` (jak #1022 hub,
#1029, #1034). Patrz [[feedback_commit_branch_include_pbi]].
