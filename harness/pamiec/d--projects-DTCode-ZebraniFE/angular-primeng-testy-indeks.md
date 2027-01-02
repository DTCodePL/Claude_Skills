---
name: angular-primeng-testy-indeks
description: "Pułapki Angulara 22, PrimeNG 22, Signal Forms, SSR, Vitest/AXE i dev servera FE — podindeks MEMORY.md"
metadata:
  node_type: memory
  type: reference
  originSessionId: ccc3253f-6fcd-441e-a398-7a094856e0b7
  modified: 2026-10-12T10:24:10.535Z
---

Podindeks MEMORY.md — jedna linia na wpis; pliki leżą w tym samym katalogu.

- [PrimeNG pierwsze, minimum CSS](zebrani-fe-primeng-first-minimal-custom-css.md) — biblioteka+Bootstrap
- [PrimeNG Drawer bez role=dialog](zebrani-primeng-drawer-brak-role-dialog.md) — axe nie łapie
- [Podkreślenie scoped do inline-block](zebrani-fe-podkreslenie-scoped-do-inline-block.md) — margines z paddingu
- [text-button: border na hover](zebrani-primeng-text-button-hover-border-jump.md) — skok 2px
- [focus-visible po roving tabindex](zebrani-focus-visible-niekonsekwentny-po-roving-tabindex.md) — `data-active`
- [ng test po zmianie wersji](ng-test-po-zmianie-wersji-npm-test.md) — register-version-endpoint pada; użyj `npm test`
- [ng test a dev server](ng-test-pada-przez-pozostawiony-dev-server.md) — kolizja, nie regresja
- [`[text]` bez tokenu hoveru](zebrani-primeng-text-hover-brak-tokenu-koloru.md) — specyficzność `:not`
- [Pierścień fokusu przykleja się](zebrani-pierscien-fokusu-przykleja-sie.md) — dowód różnicowy
- [submit() z uchwytu (input) nie działa](signal-forms-submit-z-uchwytu-input-nie-dziala.md) — markAsTouched()
- [submit() blokuje do rozliczenia akcji](signal-forms-submit-blokuje-do-rozliczenia-akcji.md) — akcja tylko uruchamia + token próby
- [Spóźnioną odpowiedź strzeże generacja sesji](spozniona-odpowiedz-strazem-generacja-nie-tozsamosc.md) — nie tożsamość (A→B→A)
- [Messages nie uniesie paska](zebrani-messages-nie-uniesie-paska.md) — krzyżyk nieusuwalny
- [Strażnik SSR a zalogowany](zebrani-ssr-guard-przekierowuje-zalogowanego.md) — przepust na serwerze
- [Unit testy nie łapią cyklu DI](zebrani-testy-jednostkowe-nie-lapia-cyklu-di.md) — NG0200 zielony
- [Drawer bez onHide przy modelu](primeng-drawer-onhide-nie-leci-przy-zmianie-modelu.md) — zamknięcie musi…
- [Koszyk reguły axe zależy od OS](axe-koszyk-reguly-zalezy-od-systemu.md) — incomplete na Win
- [AXE wisi pod sztucznym zegarem](axe-wisi-pod-sztucznym-zegarem-vitest.md) — `vi.useRealTimers()`
- [Tryb ciemny przez przełącznik](theme-dark-test-przez-przelacznik.md) — nie ręczny `app-dark`
- [ngx-webstorage obniża klucze](ngx-webstorage-obniza-klucze.md) — getItem surowy chybia
- [maxlength a maska](primeng-maxlength-blokuje-pole-z-maska.md) — licz długość zamaskowaną
- [Obrys SelectButtona = kreska](zebrani-selectbutton-obrys-i-kreska-to-jedna-wartosc.md) — albo oba, albo żaden
- [Dialog ginie pod nakładką](primeng-dialog-ginie-pod-wlasna-nakladka.md) — elementFromPoint dowodem
- [Natywne radio a checked](natywne-radio-rozjezdza-sie-z-jednokierunkowym-checked.md) — przeglądarka
- [FormData: Blob to plik](formdata-blob-to-plik-nie-pole.md) — zielony test utrwalił wadę
- [Angular 22: Kody QR](angular22-pulapki-kody-qr.md) — httpResource.value() rzuca
- [Prerender zapieka origin](prerender-zapieka-origin-lokalnego-serwera.md) — tylko environment.siteUrl
- [invalid() maluje PrimeNG od razu](signal-forms-invalid-maluje-primeng-od-razu.md) — flaga w modelu
- [p-inputicon bez styleClass](primeng-inputicon-bez-styleclass.md) — legend poza flex
- [Skaner QR: pułapki](zebrani-skaner-kamera-pulapki.md) — video.muted jako właściwość
- [Klasy Bootstrapa są !important](bootstrap-utility-important-lamie-modyfikatory.md) — biją modyfikatory
- [appendTo=body teleportuje dialog](primeng-appendto-body-teleportuje-korzen-dialogu.md) — klasy na <p-dialog>
- [Podział komponentu gubi regułę](angular-podzial-komponentu-gubi-regule-bazowa.md) — enkapsulacja
- [disabled oddaje fokus do body](disabled-przycisk-oddaje-fokus-do-body.md) — cel fokusu w briefie
- [rxResource wisi w zoneless TestBed](rxresource-wisi-w-zoneless-testbed.md) — toObservable+switchMap
- [Dialog z menu ARIA a fokus](dialog-z-menu-aria-nie-zwraca-fokusu.md) — przywracaj na stronie
- [p-select multiple a AXE](primeng-select-multiple-axe-aria-multiselectable.md) — allowedExternalViolations
- [ng test --include](ng-test-filtrowanie-include-filter.md) — `--test-pathPattern` nie istnieje
- [Dwa dev servery z katalogu](dwa-dev-servery-z-jednego-katalogu.md) — surowe klucze i18n
- [Nakładka Skanuj kod](angular22-pulapki-nakladki-skanuj-kod.md) — inputBinding, ngx-mask, @container
- [Prerender a zawieszony BE](prerender-wisi-na-zawieszonym-lokalnym-be.md) — BE :5193 wisi
- [Node 26: localStorage w Vitest](node26-localstorage-pusty-w-vitest.md) — atrapa LOCAL_STORAGE
- [afterNextRender a PLATFORM_ID](afternextrender-w-testbed-ignoruje-platform-id.md) — bramką ngServerMode
- [toggleswitch po odmowie](primeng-toggleswitch-odmowa-wymaga-afternextrender.md) — afterNextRender
- [whenStable() wisi](whenstable-wisi-przy-niesflushowanym-zadaniu.md) — tick()/waitFor przed flushem
- [TimeoutError w cudzym pliku](vitest-wyciek-timeout-rxjs-w-cudzym-pliku.md) — expectOne bez flush
- [linkedSignal nie widzi okna](linkedsignal-nie-widzi-niezaobserwowanego-okna.md) — reset przy odmontowaniu = effect
- [Speci: jedna deklaracja na plik](spec-tez-jedna-deklaracja-na-plik.md) — helpery, let, typy wewnątrz describe; > 200 linii → klasa harness w testing/; nie odrzucaj „praktyką repo”
- [isolate:false — wycieki między plikami](vitest-isolate-false-wycieki-miedzy-plikami.md) — ngx-webstorage, mocki, StrategyIndex; localStorage undefined; `vi.mock` modułu zewnętrznego niestabilny → fabryka przez DI
- [Zrzut sterty: efemerony mylą ścieżkę](heap-snapshot-efemerony-myla-sciezke.md) — pomiń krawędzie „pair in WeakMap”
- [SCSS: `$-` prywatne, wyrocznia `dist`](scss-prywatne-zmienne-i-wyrocznia-dist.md) — `$_` odrzuca stylelint kebab; czysty refaktor = identyczne skróty builda (Bug #2943)
- [Router testowy: catch-all tylko lokalnie](router-testowy-catch-all-tylko-lokalnie.md) — globalny `**` przesłania trasy speców; NG0205 po kliknięciu routerLink (22.2); waliduj pełnym npm test
- [Playwright: locator.click przewija przyklejone](playwright-locator-click-przewija-przyklejone.md) — pomiar scrollY: page.mouse.click albo klawiatura, baza tą samą metodą
- [Chrome: odczyt Playwrighta = gest przy autouzupełnianiu](chrome-autouzupelnianie-odczyt-playwright-liczy-sie-jako-gest.md) — sonda haseł nie dotyka strony przed kliknięciem; 127.0.0.1 zamiast localhost
- [Spec lustra DS a nieaktualna Dokumentacja](ds-mirror-spec-nieaktualna-kopia-dokumentacji.md) — 2 fałszywe porażki w pełnym ng test; ZEBRANI_DS_PACKAGE na worktree z origin/main
- [Spec z-index level-category-select niestabilny](spec-z-index-level-category-select-niestabilny.md) — pada w pełnym ng test, osobno zielony; poza zakresem fali
- [p-chart w PrimeNG 22 jest @deprecated](primeng-22-p-chart-deprecated.md) — wykresy przez Chart.js + własny AdminChart; sprawdzaj @deprecated przed wyborem komponentu
- [Tokeny `--p-<komponent>-*` tylko z komponentem](primeng-tokeny-komponentu-tylko-z-komponentem.md) — `--p-card-shadow` pusty bez `p-card` na stronie; używaj tokenów semantycznych (7 zastanych miejsc)
- [Chart.js: zrzut w trakcie animacji](chartjs-zrzut-w-trakcie-animacji.md) — pusty wykres ≠ defekt; `animation: false` albo czekaj ≥ 1,5 s
- [`@let` w treści okna wywraca SSR](angular-let-w-tresci-rzutowanej-wywraca-ssr.md) — strona 500, testy zielone; też: `gap-*` i `list-unstyled` nie istnieją
- [Parametr adresu przewija na górę](router-parametr-adresu-przewija-na-gore.md) — karta pod `?konto=` wymaga `scroll: 'manual'`; mierz scrollY w przeglądarce
- [InputNumber oddaje wartość dopiero po blur](primeng-inputnumber-zapis-dopiero-po-blur.md) — Android: click ze starą kwotą na ekranie; porównaj kwotę pokazaną z wysyłaną (#4251)
