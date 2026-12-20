---
name: linkedsignal-nie-widzi-niezaobserwowanego-okna
description: linkedSignal ze źródłem computed czytanym tylko w odmontowanej gałęzi szablonu nie resetuje się po przebiegu true→false→true; reset stanu przy odmontowaniu robi effect
metadata:
  node_type: memory
  type: feedback
  originSessionId: f66093b7-4a52-46a1-8f83-35a82ab442c2
  modified: 2026-10-05T12:50:25.883Z
---

`linkedSignal({ source: () => this.x(), computation: () => init })` resetuje się tylko wtedy, gdy wersja źródła zmieniła się między odczytami. `computed` przelicza się leniwie i podbija wersję wyłącznie przy zmianie wartości między ewaluacjami. Jeśli w oknie `false` nic go nie czyta (np. `@if (x())` leży w gałęzi `@else if`, którą faza `Loading`/`LoadFailed` całkiem odmontowuje), przebieg `true → false → true` daje zerową zmianę wersji i reset nie następuje (PBI #1603, G-1F/E, 2026-10-05 — Spark obalił mój brief dowodem różnicowym).

**Why:** `linkedSignal` z `invoiceShown` działał tylko dlatego, że `@if (invoiceShown())` był czytany przy każdym CD; ten sam wzór z `invoiceRowMounted` (czytanym wewnątrz odmontowanej gałęzi) — nie.

**How to apply:** stan należący do warunkowo renderowanego dziecka (edycja, błąd) zeruj `effect()` na sygnale obecności (efekt jest stałym konsumentem i widzi każde okno), albo trzymaj stan w samym dziecku. `linkedSignal` tylko wtedy, gdy źródło jest czytane także w oknie, które ma resetować. Dowód: test z przejściem przez fazę bez pośrednich odczytów sygnałów rodzica.
