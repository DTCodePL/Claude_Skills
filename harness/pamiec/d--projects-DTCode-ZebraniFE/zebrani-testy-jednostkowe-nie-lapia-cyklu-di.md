---
name: zebrani-testy-jednostkowe-nie-lapia-cyklu-di
description: Cykl wstrzykiwania NG0200 przechodzi przez cały pakiet testów na zielono — łapie go dopiero uruchomienie w przeglądarce
metadata: 
  node_type: memory
  type: project
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-09-07T13:39:17.266Z
---

Dołożenie `inject(TranslateService)` do `ThemeMode` (komunikat o nieudanym zapisie
preferencji) zamknęło cykl:

`TranslateService` konstruuje się i ładuje `pl.json` → `HttpClient` rozwiązuje interceptory
→ `authInterceptor` wstrzykuje `ThemeMode`/`LanguageMode` → te wstrzykują `TranslateService`,
który **wciąż się konstruuje** → `NG0200`.

Skutek w przeglądarce: tłumaczenia się nie ładowały, a formularz logowania wysyłał się
natywnym GET-em (parametry lądowały w URL-u). **`npm run lint`, `npm test` i `npm run build`
były przy tym w pełni zielone** — `TestBed` buduje inny graf wstrzykiwania i tego cyklu
nie odtwarza.

**Why:** interceptor HTTP biegnie w kontekście wstrzykiwania przy KAŻDYM żądaniu, w tym przy
żądaniu, którym ngx-translate pobiera własny plik językowy. Każdy serwis wstrzyknięty wprost
do interceptora staje się więc zależnością konstrukcji `TranslateService`. `LanguageMode`
ma tę krawędź nieusuwalnie (`language` to `computed` nad `translate.currentLang()`), więc
odchudzenie samego `ThemeMode` nie wystarcza.

**How to apply:** w `authInterceptor` (i w `provideAppInitializer`) bierz `inject(Injector)`
i rozwiązuj `ThemeMode`/`LanguageMode` **dopiero w momencie użycia** — wtedy
`TranslateService` jest już gotowy. Realizuje to `applyAccountContext(injector, response)`
w `core/auth/`; komentarz w tym pliku opisuje powód, żeby ktoś nie „uprościł" tego z powrotem
do wstrzykiwania wprost.

Szerszy wniosek: zielony pakiet testów **nie jest dowodem, że aplikacja wstaje**. Etap zamyka
się dopiero po uruchomieniu w prawdziwej przeglądarce i sprawdzeniu konsoli — dokładnie tak
samo jak przy kontraście, którego jsdom nie mierzy.

Pokrewne: [[zebrani-ssr-guard-przekierowuje-zalogowanego]],
[[ng-serve-hmr-stary-styl-w-browser-check]], [[spark-nie-zbuduje-dotnet-w-wsl]]
