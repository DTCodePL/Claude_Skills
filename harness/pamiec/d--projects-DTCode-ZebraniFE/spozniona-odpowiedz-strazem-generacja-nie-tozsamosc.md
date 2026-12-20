---
name: spozniona-odpowiedz-strazem-generacja-nie-tozsamosc
description: "Spóźnioną odpowiedź polecenia strzeże Session.generation(), nie tożsamość konta — A→B→A przechodzi strażnika tożsamości i cofa nowszy zapis"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 300ad30e-8b73-48a1-83f6-5ded534cc43c
  modified: 2026-09-30T18:25:41.324Z
---

Strażnikiem spóźnionej odpowiedzi na polecenie w obszarze konta jest **generacja sesji** (`const sentInGeneration = session.generation()` przy wysyłce, w odpowiedzi `session.isAuthenticated() && session.generation() === sentInGeneration`) — wzór `PreferenceAutosave` i `AccountDetails.isSameSession` (Bug #2498, 2026-09-30). Porównanie adresu e-mail (`isSameAccountEmail`) nie wystarcza: po A → B → A odpowiedź zastaje „właściwe” konto, a jej `syncSavedName` cofa dane globalne pod nowszy zapis zrobiony po powrocie. Rozdział „tożsamość → dane globalne, token próby → UI” (analogia z `destroyed`) był błędny: zresetowana sekcja żyje dalej, a po zniszczeniu sekcji `onAccountSwitch` nie podbija już tokenu.

**Why:** dwie rundy recenzji Gemini obaliły kolejne wersje łatki (L5 → L6). Sprawdzone: `setSession` podbija generację tylko przy innym koncie, `clear()`/`startSession()` zawsze; `startSession` wołają wyłącznie strony publiczne.

**How to apply:** nowy handler odpowiedzi w `logged/` — generacja, nie `isCurrentAccount`. Token próby tylko dla flag „w toku” w `finalize` (reset w `onAccountSwitch`). A → null → A przy żywej sekcji było 2026-09-30 nieosiągalne: każde `Session.clear()` w obszarze konta przechodzi poza sekcję. Powiązane: [[signal-forms-submit-blokuje-do-rozliczenia-akcji]].
