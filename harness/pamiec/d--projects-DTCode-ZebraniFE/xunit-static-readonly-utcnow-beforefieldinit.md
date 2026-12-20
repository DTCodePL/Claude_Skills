---
name: xunit-static-readonly-utcnow-beforefieldinit
description: "Pole `private static readonly DateTime X = DateTime.UtcNow` w klasie testów xunit inicjalizuje się LENIWIE (beforefieldinit) — przy pierwszym odczycie, czyli w asercji PO działaniu handlera; asercja „OccurredAt >= X” pada fałszywie"
metadata: 
  node_type: memory
  type: project
  originSessionId: b504c37d-d5ce-48e2-962a-aaca89db395c
  modified: 2026-09-21T18:13:06.286Z
---

W `ZebraniBE.Tests` test `Handle_NegativeDeltaBelowZero_ClampsToFloorOnBothCounters` (Feature #1573,
2026-09-21) padał na `Assert.True(insert.OccurredAt >= BeforeTestUtc && …)` mimo poprawnego kodu
handlera. Przyczyna: `private static readonly DateTime BeforeTestUtc = DateTime.UtcNow;` w klasie
bez konstruktora statycznego jest `beforefieldinit` — CLR inicjalizuje je przy PIERWSZYM odczycie
pola, a ten następuje dopiero w asercji, już po tym, jak handler wziął własne `DateTime.UtcNow`.
Zdarzenie było więc „starsze” niż „chwila przed testem”.

**Why:** wygląda jak błąd w kodzie produkcyjnym (zła chwila zdarzenia), a jest wyłącznie artefaktem
kolejności inicjalizacji statycznej; Spark pisał test bez kompilatora i nie mógł tego zobaczyć.

**How to apply:** w testach xunit chwilę odniesienia trzymaj w polu INSTANCJI
(`private readonly DateTime beforeTestUtc = DateTime.UtcNow;` — inicjalizowane w konstruktorze
instancji, przed testem) albo w zmiennej lokalnej na początku testu. Gdy asercja czasowa pada
„niemożliwie”, sprawdź najpierw, czy punkt odniesienia nie jest polem statycznym.
Pokrewne: [[spark-nie-zbuduje-dotnet-w-wsl]], [[zebrani-be-analizatory-ograniczaja-ksztalt-dto]].
