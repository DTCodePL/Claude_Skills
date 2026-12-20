---
name: zebrani-benefit-use-zapisuje-kazda-identyfikacja
description: "W programie poziomów BE zapisuje zdarzenie typu 4 (BENEFIT_USE) przy KAŻDEJ identyfikacji klienta z poziomem — także technicznej (FE re-identify po cofnięciu, F5); reguła oparta na „skorzystaniu z korzyści” strzela przy odświeżeniu ekranu"
metadata: 
  node_type: memory
  type: project
  originSessionId: e53db282-ba8e-4bf2-a258-ba6dba83aa62
  modified: 2026-09-18T14:33:24.317Z
---

`IdentifyCustomerCommandHandler` (ZebraniBE, `BuildExistingResultAsync`) wstawia `StampEvents` typu 4 przy każdej identyfikacji klienta w programie LEVELS, gdy ma poziom. FE (`customer-card.ts`) woła `identify()` ponownie po cofnięciu z karty (`onUndo` → `switchMap(identify)`) i przy odświeżeniu strony (`identifyResource`). Skutek: typ 4 to ślad *wyświetlenia* poziomu, nie wydania korzyści.

**Why:** 2026-09-18, PBI #2128 — pierwotna definicja „naliczenie wykorzystane = po nim odbiór nagrody ALBO skorzystanie z korzyści” blokowałaby cofnięcie po zwykłym F5. Wykryła to recenzja `/code-review` BE, nie testy (mocki) ani SQL na bazie. Właściciel produktu zawęził wykorzystanie do odbioru nagrody (typ 2) — [[zebrani-okno-wycofania-15-minut]].

**How to apply:** każda reguła biznesowa/zapytanie liczące „skorzystanie z korzyści” (typ 4) jako zdarzenie biznesowe musi uwzględnić, że powstaje ono przy technicznym odświeżeniu — albo wykluczyć typ 4, albo najpierw zmienić model zapisu w `IdentifyCustomer`. Przy recenzji zmian BE pisanych przez Codex (Terra) recenzentem jest Claude `/code-review` (inna rodzina niż autor), nie Sol.
