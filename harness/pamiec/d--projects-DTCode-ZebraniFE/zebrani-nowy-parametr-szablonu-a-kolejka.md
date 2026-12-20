---
name: zebrani-nowy-parametr-szablonu-a-kolejka
description: "Nowy WYMAGANY parametr szablonu wiadomości Zebrani unieruchamia wiadomości zakolejkowane przed wdrożeniem (render przy wysyłce z PayloadJson → DeadLetter po 7 dniach) — istotne od chwili, gdy istnieje prod"
metadata:
  node_type: memory
  type: project
  originSessionId: dd8e637b-8855-451d-b59d-1503e4db83f6
  modified: 2026-11-03T11:01:13.698Z
---

Kolejka wiadomości ZebraniBE (`MessageOutbox`) zapisuje przy zakolejkowaniu tylko `PayloadJson` z parametrami,
a treść renderuje dopiero `MessageDeliveryProcessor.DeliverAsync` przy wysyłce. Szablon z nowym parametrem
w `Required`/`context.Require` rzuca `MissingTemplateParameterException` dla wiadomości zakolejkowanej przed
wdrożeniem → `RecordFailureAsync` → ponowienia → `DeadLetter` (pułap ok. 7 dni). Znacznik jednorazowości
(np. `RunningLowNotifiedAt` partii) zostaje ustawiony, więc nic nie wyśle zastępstwa — trwałe niedoręczenie, bez pętli.

Ustalone przy Bugu #2668 (2026-11-03, recenzja Sol `high`, P2): dla tamtego wydania bez skutków — baza PRE
`Zebrani` miała 0 wiadomości typu 111 (odczyt `sqlcmd` przez `mcp__mikrus__exec`, kontener `projectx-mssql`), a prod
nie istniał.

**Why:** dopóki prod nie działa, przejście dotyczy tylko PRE i baz deweloperskich, więc znalezisko jest obalane
populacją. Po uruchomieniu prod ta sama zmiana zgubi realne wiadomości.

**How to apply:** od chwili, gdy prod istnieje, każdy brief dodający wymagany parametr do istniejącego szablonu
potrzebuje ścieżki zgodnej wstecz (np. wyliczenie z parametrów już zapisanych) albo sprawdzenia kolejki przed
wdrożeniem. Przed prod — sprawdź kolejkę PRE jednym SELECT-em (`MessageTypeId`, status, `PayloadJson LIKE`) i obal
populacją. Powiązane: [[zebrani-powiadomienia-puli-kodow-to-poller]], [[zebrani-srodowisko-produkcyjne-mikrus]].
