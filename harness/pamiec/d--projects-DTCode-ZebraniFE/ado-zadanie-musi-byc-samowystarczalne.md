---
name: ado-zadanie-musi-byc-samowystarczalne
description: "Opis PBI w ADO niesie 100% informacji do implementacji; linki do dokumentacji są referencją pochodzenia, nigdy odesłaniem po brakujące dane"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5b61725a-76b4-41e8-a0cc-3be3f51dc2ea
  modified: 2026-08-27T12:01:46.976Z
---

Zadanie w Azure DevOps musi być **samowystarczalne** — zawierać komplet informacji potrzebnych do implementacji, wpisanych wprost: konkretne wartości, adresy, wymiary, etykiety w obu językach, listę tego, czego zadanie NIE obejmuje. Linki do dokumentacji na GitHubie wolno dołączać **wyłącznie jako referencję pochodzenia decyzji** („skąd się to wzięło"), nigdy jako „sprawdź tam".

Jeżeli czegoś nie ma w dokumentacji, **dopisujemy to do dokumentacji** przed założeniem zadania — nie wymyślamy wartości tylko w ADO. Co przycisk ma robić, wyciągaj z dokumentacji produktowej.

**Why:** wykonawca zadania (człowiek albo agent) nie ma kontekstu rozmowy ani dostępu do wszystkich dokumentów naraz; zadanie odsyłające po dane jest zadaniem niekompletnym. Jednocześnie ADO nie może stać się drugim źródłem prawdy — dlatego luki zamyka się w repozytorium `Dokumentacja`, a nie w opisie work itema.

**How to apply:** przed założeniem PBI przeczytaj dokumenty źródłowe, wypisz luki, uzupełnij je decyzjami w `Dokumentacja` (`https://github.com/DTCodePL/Dokumentacja`, poddrzewo `Zebrani/`), wypchnij, dopiero potem pisz opis ADO cytujący wartości wprost. Zobacz [[zebrani-pbi-tylko-w-repozytoriach-kodu]] i [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]].
