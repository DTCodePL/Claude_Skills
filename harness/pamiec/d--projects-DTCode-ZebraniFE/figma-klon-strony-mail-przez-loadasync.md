---
name: figma-klon-strony-mail-przez-loadasync
description: "Sprawdzona 2026-09-15 receptura budowy nowej strony Mail/* w pliku Zebrani.pl — klon z Mail/PaymentAttemptFailed (auto-layout), przeniesienie przez loadAsync, swapComponent na sklonowany zestaw"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 77bd355a-3367-4510-9a9a-aa5c7a00c586
  modified: 2026-09-15T14:48:42.065Z
---

Nową stronę `Mail/*` buduj klonując **`Mail/PaymentAttemptFailed`** (albo inną ze stron `3343:*` z 2026-08-30), nie `Mail/ResetPassword`:
wariant ciała, `Karta wiadomosci` i ramka złożona są tam **auto-layoutem** (VERTICAL, HUG), więc dopisanie akapitów przelicza wysokość
karty i stopkę samo — bez ręcznego `resize()`/przesuwania, o którym mówi starsza notatka w [[zebrani-figma-file-layout]].

Przebieg w jednym wywołaniu `use_figma` (jedno `setCurrentPageAsync` na stronę źródłową):
1. `figma.createPage()` + `figma.root.insertChild(idx, page)` (po ostatniej `Mail/*`) + **`await page.loadAsync()`** — bez tego `appendChild` na nową stronę nie działa.
2. `n.clone()` każdego węzła strony źródłowej → `newPage.appendChild(c)`; przywróć `x/y`, zmień nazwy (`replace('PaymentAttemptFailed', NAME)`).
3. Instancje ciała w ramkach złożonych wskazują nadal STARY zestaw → `body.swapComponent(nowyWariant)` po nazwie `Theme=…, Width=…` — hydratuje poprawnie (tekst z nowego wariantu widoczny od razu).
4. Po dopisaniu elementów: `set.resizeWithoutConstraints(w, maxBottom+40)` (zestaw nie rośnie sam — [[figma-zestaw-wariantow-nie-rosnie]]) i ponowne rozstawienie ramek złożonych na stronie (rosną, nachodzą na sąsiadów).
5. Na kompozycjach Dark i ich dzieciach w karcie: oba override'y trybu (`…3732:46` → `1572:5` i `19:17` → `19:2`) — patrz [[figma-tryb-ciemny-mail-nadpisywal-pusta-kolekcje]].
6. **Powód otrzymania w stopce to override tekstu na instancji `Layout/Email/Footer`** — klon niesie cudzy powód; podmień w 4 kompozycjach.

Drobny tekst 14/20: klon `ZdanieUzupelniajace` + `setTextStyleIdAsync('S:9b1cb7060b0f92e0be2a2e7f88faefa1158b4348,')`;
kolor przez `setBoundVariableForPaint` — muted `VariableID:b6c59424c164ac5a7d4e555a49daa1a54e803d98/3732:247`, link/akcent `VariableID:745909efdc5f5158480d3f59a539a16fcafff968/3933:10`.
Tak powstały `Mail/ReceiptCodesRunningLow` (`3629:123`) i `Mail/ReceiptCodesExhausted` (`3629:113578`), PBI #2114.
