---
name: zebrani-warstwa-semantyczna-w-bibliotece
description: "Zmienne semantyczne Zebrani żyją w osobnym pliku biblioteki, nie w Zebrani.pl — z mapowaniem ról na realne nazwy"
metadata: 
  node_type: memory
  type: project
  originSessionId: 7e6b6e11-c9f9-4c32-a901-a49c004c6a29
  modified: 2026-08-09T15:05:25.435Z
---

Warstwa semantyczna **nie leży w pliku `Zebrani.pl`**. Mieszka w bibliotece `Primeng Design system (Zebrani)`, plik `ngiTFSOqqH6zqnAGKZT3pd`, w **jednej** kolekcji `Zebrani PrimeNG` (`VariableCollectionId:1569:11933`) razem z prymitywami — osobnej kolekcji prymitywów nie ma. Tryby: Light `1569:0`, Dark `1572:5`. Z pliku produktu ta sama kolekcja widoczna jest jako `…33011c5eef…/3732:46`.

Lokalna kolekcja `Zebrani/Semantic` (`19:17`) w pliku produktu jest **pusta** — Figma nie listuje pustych kolekcji lokalnych w `getLocalVariableCollectionsAsync()`, co łatwo wziąć za „`remove()` nie działa". Lokalne są tylko `Zebrani/Spacing`, `Zebrani/Radius`, `Zebrani/Typography`, każda z jednym trybem.

**Nazwy tokenów CSS z kodu to NIE są nazwy zmiennych Figmy.** Mapowanie ról (ustalone odczytem 151 zmiennych, 2026-08-09):

| Rola | Zmienna |
| --- | --- |
| powierzchnia karty, dialogu, popovera | `Semantic/surfaces/raised` |
| tło **strony** | `Semantic/surfaces/content` |
| obrys powierzchni | `Semantic/surfaces/border` |
| pasmo, wypełnienie wewnątrz komponentu | `Semantic/surfaces/band` |
| tekst / tekst przygaszony | `Semantic/text/default-text` / `secondary-text` |
| przygaszone tło akcentu + jego tekst | `Semantic/utility/primary-transparent` + `Semantic/text/text-on-highlight` |
| Wasabi jako tekst i obrys | `Semantic/text/primary-text` |

Trzy pułapki: `surfaces/content` to tło strony, więc karta na nim daje 1,00:1 — karta idzie na `raised`, który odrywa się od `content` ledwie o 1,03:1, **więc obrys i cień karty są warunkiem widoczności, nie ozdobą**. `Semantic/forms/border` to inna rola niż `surfaces/border`. `text/on-filled` jest poprawne **wyłącznie** na wypełnieniach Wasabi — na Jade obowiązuje `text/on-secondary`, na funkcjonalnych `text/on-functional`, i te dwa odwracają się z motywem.

**Nie istnieje żaden token stanu dla powierzchni** — nie ma czym pomalować hoveru wiersza. Odpowiednik w kodzie też jest zepsuty (`content.hoverBackground`, otwarty `TODO(powierzchnie-hover)`, 1,00:1 w Dark).

**Why:** Plan wdrożenia napisany na nazwach z `semantic-colors.ts` był niewykonalny — żadna z tych nazw nie istnieje w Figmie, co wyszło dopiero po pierwszym zadaniu. Druga strata: kazałem utworzyć trzy tokeny, które już istniały pod innymi nazwami.

**How to apply:** Zanim wpiszesz nazwę zmiennej do briefu, odczytaj ją z pliku — `get_variable_defs` na istniejącym węźle daje realne nazwy w jednym wywołaniu. Dopisanie zmiennej do biblioteki wymaga otwarcia **jej** pliku, a potem **publikacji, której API pluginu nie potrafi wykonać** — musi to zrobić człowiek. Powiązane: [[skill-tokens-are-stale]], [[zebrani-surface-tokens-light-inversion]], [[zebrani-figma-file-layout]].
