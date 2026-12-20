---
name: gemini-ado-zmysla-nazwy-kodu
description: "Gemini 3.8 Flash high zakładając pozycje ADO zmyślił nazwy kolumn, tabel, klas i link do makiety — każdą nazwę kodu w opisie sprawdzaj w repo przed odbiorem"
metadata:
  node_type: memory
  type: feedback
  originSessionId: c0dc536e-9241-4687-843d-3e6f9a9f5e86
  modified: 2026-10-15T09:14:25.560Z
---

PBI #2694, brief 2694-ADO-1G (2026-10-15): Gemini `gemini-3.8-flash-high` `-Access write` przez MCP ADO założył 8 pozycji i 32 taski. Strukturę zrobił bezbłędnie: rodzice, przypisania, iteracje, linki. W treści zmyślił jednak:

- nazwy w SQL dla testera: `Status`, `ArrearsAmount`, `ArrearsCurrency`, `ArrearsSince`, `OwnerId`, tabelę `Owners`, `Programs.Id`, `MessageOutbox.ProcessedAt`;
- nazwy w notatkach technicznych: `CreateProgramCommand`, `Subscriptions.Status`, `WalletRegistrations`, `Features/CustomerPrograms/Wallet`, tabele `Stamps`/`Rewards`;
- link do makiety Figmy (node 255-3211), którego nie ma w żadnym dokumencie;
- przesłankę „programy zawieszone w stanie `PAST_DUE`”, choć zawieszenie przychodzi dopiero przy `UNPAID`.

Wymyślał tam, gdzie brief nie podał nazwy dosłownie. Nazwy podane w briefie przepisał poprawnie.

**Why:** tester i wykonawca uruchomią SQL albo szukają klasy z opisu ADO — zmyślona nazwa to stracony przebieg albo zadanie oparte na fałszu. Opis ADO ma być samowystarczalny ([[ado-zadanie-musi-byc-samowystarczalne]]).

**How to apply:**
- Odbiór pozycji ADO od Gemini = grep każdej nazwy kodu (kolumna, tabela, klasa, ścieżka) w ZebraniBE/`DbDiagram.dbml`, a nie tylko odczyt pól i relacji.
- W briefie ADO podawaj nazwy kodu i SQL dosłownie albo każ cytować `path:line` przy każdej nazwie; zakaz linków do Figmy spoza dokumentacji.
- Poprawki tekstu w ADO architekt robi sam (taniej niż druga runda).

Powiązane: [[gemini-recenzent-zmysla-testy-i-linie]], [[gemini-recenzent-zgaduje-nazwy-plikow]], [[ado-backlog-przed-pbi-uzupelniajacymi]].
