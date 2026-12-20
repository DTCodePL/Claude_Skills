---
name: heap-snapshot-efemerony-myla-sciezke
description: Najkrótsza ścieżka retencji w zrzucie sterty V8 idzie przez krawędzie WeakMap (dane debug DI Angulara) i myli — wyklucz krawędzie „pair in WeakMap”
metadata:
  type: feedback
---

Przy szukaniu wycieku w testach Angulara (dev mode) najkrótsza ścieżka od korzenia do `R3Injector`/serwisów prowadziła przez `frameworkDIDebugData.resolverToTokenToDependencies` (WeakMap kluczowana injektorem, wartości kluczowane klasą tokenu) — wyglądało na wyciek Angulara. Po pominięciu w BFS krawędzi, których nazwa zawiera `pair in WeakMap`, prawdziwy trzymacz wyszedł od razu: `Window._eventListeners.storage` → domknięcie ngx-webstorage → `NgZone` → `R3Injector`.

**Why:** V8 zapisuje efemerony jako zwykłe krawędzie tabela→wartość; obiekt żywy z innego powodu „wisi” w raporcie na WeakMap. Plik zrzutu > 512 MB nie przejdzie przez `JSON.parse` (limit długości stringa) — potrzebny własny parser tablic `nodes`/`edges` z bufora (≈100 linii, 7 pól węzła, 3 pola krawędzi), `strings` parsowane osobno.
**How to apply:** zrzut z pliku setup (`writeHeapSnapshot` w `afterAll` po N plikach), statystyka po konstruktorach, porównanie dwóch zrzutów, retencja z wykluczeniem krawędzi WeakMap. Powiązane: [[vitest-isolate-false-wycieki-miedzy-plikami]].
