---
name: whenstable-wisi-przy-niesflushowanym-zadaniu
description: "fixture.whenStable() w zoneless TestBed nie rozstrzyga się, dopóki httpResource/rxResource ma niesflushowane żądanie — timeout 5 s wygląda jak regresja łatki"
metadata:
  node_type: memory
  type: project
  originSessionId: 85d133a3-913a-46c6-8cf1-e825f8060bad
  modified: 2026-09-29T11:42:45.477Z
---

2026-09-29 (Bug #2581, test „sesja ustawiona po zamontowaniu pobiera listę i programy”): po łatce test padał timeoutem 5 s, `mechanik` zgłosił to jako skutek poprawki. Przyczyna była w teście: `await fixture.whenStable()` stało po `setSession`, gdy żądania listy już wisiały — zasób trzyma zadanie oczekujące aplikacji do odpowiedzi, więc stabilność nie przychodzi nigdy. Przed poprawką ta linia była nieosiągalna (test czerwieniał wcześniej), więc nikt jej nie wykonał.

Poprawka: między wystawieniem a flushem żądań `await tick()` (`detectChanges` + `setTimeout 0` + `detectChanges`) albo `vi.waitFor(() => httpMock.expectOne(...))`; `whenStable()` dopiero PO flushu.

**Why:** timeout zamiast asercji maskuje prawdziwy wynik, a ogona testu napisanego test-first nie da się sprawdzić przed poprawką.
**How to apply:** w briefie testu test-first zakazuj `whenStable()` przed flushem; przy timeoucie po łatce najpierw szukaj `whenStable()` przy wiszącym żądaniu. Zob. [[rxresource-wisi-w-zoneless-testbed]].
