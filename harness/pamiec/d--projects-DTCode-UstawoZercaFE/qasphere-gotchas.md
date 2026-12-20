---
name: qasphere-gotchas
description: "QA Sphere API/encoding gotchas when generating test cases (Polish chars, immutable folder, no delete)"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 71535c4c-0b99-46eb-9b6a-703c9c4691f6
---

QA Sphere (projekt UST = Ustawożerca, https://dtcode.eu1.qasphere.com) — pułapki przy tworzeniu test case'ów przez REST API:

- **Bez polskich znaków w treści test case'ów.** User wprost: „QA Sphere nie ogarnia polskich znaków". Pisz treść po polsku ale ASCII (Jan, Haslo, mysnik itd.).
- **UTF-8 tylko z pliku, nie inline w Git Bash.** Inline `curl -d` w Git Bash na Windows psuje UTF-8 (np. „ż" → krzaki), co przy bulk-folder tworzy DUPLIKAT zamiast dopiąć pod istniejący. Wysyłaj body przez `curl --data-binary @plik` (plik zapisany Write = poprawny UTF-8) albo Node `fetch`. Folder root „Ustawożerca" (id 1) ma w API tytuł zwracany jako CP1250-mojibake `UstawoĹĽerca`, ale realne bajty to C5 BC (UTF-8 „ż") — poprawnie wysłany UTF-8 dopina pod id 1.
- **`folderId` jest niezmienialny przez PATCH.** PATCH `/tcase/{seq}` zwraca 200, ale nie przenosi do innego folderu. Ustawiaj właściwy `folderId` od razu przy POST. Żeby „przenieść" — utwórz na nowo w docelowym folderze.
- **Brak DELETE w publicznym API** dla folderów (`/tcase/folder/{id}`, `/folders/{id}`, `/folder/bulk` DELETE — wszystkie 404) i dla test case'ów (`/tcase/{id}` DELETE → 404). Sprzątanie duplikatów = ręcznie w UI.
- **Wymagane custom fieldy:** projekt ma `automation` (dropdown, ustawiaj `Planned`), oraz `module` i `page` (text, wymagane) — używane do strukturyzacji. Dla rejestracji: `module="Uwierzytelnianie i konta"`, `page="Rejestracja konta"`.
- Struktura folderów docelowa: `Ustawożerca / <moduł> / <strona>` (zagnieżdżone pod root id 1), kategorie (happy/negatywny/walidacja...) jako tagi. Powiązane: [[close-pbi-when-all-tasks-done]].
- **URL folderu w UI:** nie ma osobnej trasy listy folderu (`/project/UST/tcases?folder=ID` daje in-app 404). Działający link do folderu = widok test case'a z zaznaczonym folderem: `https://dtcode.eu1.qasphere.com/project/UST/tcase/<seq>?folders=<folderId>` (uwaga: param `folders` w mnogiej, a ścieżka to `tcase/<seq>` w pojedynczej). Detal pojedynczego TC: `/project/UST/tcase/<seq>`.
