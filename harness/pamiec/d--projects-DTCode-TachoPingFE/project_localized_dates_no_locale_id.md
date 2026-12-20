---
name: project_localized_dates_no_locale_id
description: App nie ustawia LOCALE_ID → Angular DatePipe renderuje nazwy miesięcy zawsze po angielsku; używaj tpLocalizedDate / przetłumaczonych tablic miesięcy
metadata: 
  node_type: memory
  type: project
  originSessionId: b5433b64-8139-4e1c-a53d-8d65d19b1bf9
---

Aplikacja **NIE** ustawia `LOCALE_ID` ani nie woła `registerLocaleData` (potwierdzone grepem). Angular `DatePipe` domyślnie renderuje wg `en-US`, więc każdy format z NAZWĄ miesiąca (`MMM`/`MMMM`, np. `| date: 'd MMM y'`) dawał angielskie „Jul" niezależnie od języka wybranego w ngx-translate.

Jedyne źródło zlokalizowanych nazw miesięcy w projekcie to tablice i18n `COMMON.MONTHS_SHORT` / `MONTHS_FULL` / `WEEKDAYS_SHORT` (używa ich `TranslatedDatepickerI18n` dla ng-bootstrap; patrz [[project_format_collapses_i18n_arrays]]).

**How to apply:**
- Do dat z nazwą miesiąca używaj pipe'a `tpLocalizedDate` (`LocalizedDatePipe`, `@shared/pipes/index`) — czyta `COMMON.MONTHS_SHORT/FULL`, jest `pure:false` (reaktywny na zmianę języka, bo data trafia jako parametr do `| translate`). Tokeny: d/dd, M/MM/MMM/MMMM, y/yy/yyyy.
- Formaty czysto liczbowe (`dd.MM.yyyy`, `HH:mm`) mogą zostać na wbudowanym `DatePipe` — wyglądają identycznie w każdej lokalizacji.
- W TS do natywnego `Intl.DateTimeFormat` (np. długi format z gramatyką PL „12 marca 2027") NIE hardkoduj `'pl-PL'` — mapuj z `LanguageService.currentLang()`: pl→pl-PL, en→en-GB, uk→uk-UA, ru→ru-RU.

Bug zgłoszony 2026-07-03: data „aktywna do" i anulowanie subskrypcji po angielsku przy wybranym PL. Fix: nowy `tpLocalizedDate` w `subscription-settings` + `subscription-cancel-sheet`; dodatkowo odhardkodowano `'pl-PL'` w `subscription-upgrade.base.ts` (modal odnowienia pokazywał PL wszystkim językom).
