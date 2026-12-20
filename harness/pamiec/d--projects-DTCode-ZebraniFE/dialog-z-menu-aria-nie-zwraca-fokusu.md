---
name: dialog-z-menu-aria-nie-zwraca-fokusu
description: "Dialog (PrimeNG p-dialog / zeb-bottom-sheet) otwarty z pozycji `zeb-overlay-menu` (@angular/aria) po Escape oddaje fokus do `body`, nie do przycisku „⋮” — jsdom tego nie wykrywa; działa tylko przywracanie na poziomie strony po `open: true→false`, z odszukaniem nowego węzła po `data-membership-id`"
metadata: 
  node_type: memory
  type: project
  originSessionId: b504c37d-d5ce-48e2-962a-aaca89db395c
  modified: 2026-09-21T18:13:44.828Z
---

Feature #1573 (2026-09-21): trzy dialogi otwierane z menu wiersza „⋮” (`zeb-overlay-menu`,
`@angular/aria/menu`) po `Escape`/Anuluj/X zostawiały `document.activeElement === body`.
Pozycja menu znika z DOM razem z menu w tym samym kliknięciu, więc PrimeNG `p-dialog` zapamiętuje
jako „element do przywrócenia” już nic. Próby naprawy WEWNĄTRZ `RowActionsMenu` (fokus na „⋮”
przed `emit`, `queueMicrotask`, `afterNextRender`) — jednostkowo zielone w jsdom, na żywym
`ng serve` nadal `body` (wyścig z renderem dialogu). Ten sam wzorzec ma `Sellers` (seller-card),
więc defekt jest współdzielony.

**Why:** AC każdego dialogu wymaga zwrotu fokusu do wyzwalacza; test jednostkowy jsdom ma tu
ZEROWĄ moc rozróżniającą (aria-menu w izolacji oddaje fokus synchronicznie), więc zielony spec
nie jest dowodem — dowodem jest Playwright na żywej aplikacji.

**How to apply:** zdarzenie akcji wiersza niesie `opener: HTMLElement` (przycisk „⋮” z
`data-membership-id`, na kartach — kliknięty przycisk); strona obserwuje przejście `open`
`true→false` każdego dialogu i w `afterNextRender` + `queueMicrotask` robi `opener.focus()`;
gdy węzeł zniknął po przeładowaniu listy — odszukuje nowy po `data-membership-id`, a gdy wiersz
usunięto — fokus na pole wyszukiwania (nigdy `body`). Wzorzec: `logged/customers/components/
customers/customers.ts` (`watchDialogClose`, `restoreFocus`). Przy przenoszeniu na `Sellers`
użyj tego samego mechanizmu; nie licz na `p-dialog`.
Pokrewne: [[zebrani-pierscien-fokusu-przykleja-sie]], [[disabled-przycisk-oddaje-fokus-do-body]],
[[zebrani-focus-visible-niekonsekwentny-po-roving-tabindex]].
