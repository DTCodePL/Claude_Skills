---
name: qasphere-api-bez-delete
description: "API QA Sphere nie ma DELETE ani przeniesienia test case'a do innego folderu — PATCH folderId ignoruje (zmierzone 2026-10-13); usunięcie i przeniesienie tylko w UI; wycofanie = tag i prefiks [Removed] (tag z nawiasami działa)"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 29fb6f24-6924-465c-a673-d2cc6759b237
  modified: 2026-10-13T08:16:26.398Z
---

`DELETE /project/{KOD}/tcase/{seq}` w QA Sphere zwraca **404** — endpointu nie ma. Sprawdzone 2026-09-06; serwer MCP z 26W36 (27 narzędzi, `tools/list` 2026-09-22) też **nie ma narzędzia delete** — pomyłkę naprawia `update_test_case` po `seq` (pełna podmiana `steps`/`tags`/`requirements`/`links`, nigdy `parameterValues`). Tak samo nie da się usunąć folderu, co skill `qasphere-test-generator` odnotowuje przy regule „nowe foldery zawsze pod korzeniem projektu". Dokumentacja API (`qasphere.com/docs/api/tcases.md`, odczyt 2026-10-13) mówi, że usuwanie jest dozwolone dla wszystkich typów przypadków — ale to opis UI; endpointu usuwania w API nie wymienia.

**Przeniesienia do innego folderu też nie ma w API (zmierzone 2026-10-13 na ZEB/612).** `PATCH /project/ZEB/tcase/612` z `{"folderId": 71}` zwrócił 200, podbił `version` 11 → 12, a `folderId` został 72 — pole jest po cichu ignorowane (nie ma go w udokumentowanym ciele PATCH). MCP `update_test_case` pola `folderId` w ogóle nie przyjmuje. Wcześniejszy wpis tej notatki („PATCH nadpisuje `folderId`”) był błędny. Przeniesienie i usunięcie robi się wyłącznie ręcznie w UI.

**Konsekwencja praktyczna:** każdy błędnie utworzony test case zostaje w rejestrze na stałe, chyba że ktoś skasuje go ręcznie przez UI. Dlatego próbki, eksperymenty i „sprawdzę tylko, czy przejdzie" tworzone przez API są kosztowne. Przypadek nieaktualny API może tylko **oznaczyć** — konwencja od 2026-10-13 (decyzja właściciela, bez folderu „Kosz”): tag `[Removed]` + prefiks tytułu `[Removed] `, przez `qas.py retire`; usunięcie zostaje człowiekowi w UI (filtr po tagu).

**Tag z nawiasami działa (próba 2026-10-13 na ZEB/612):** MCP `update_test_case` z `tags: [..., "[Removed]"]` przyjęte, tag wraca bez zmiany pisowni (id 5006 w ZEB); stan 612 przywrócony (wersja 14). Uboczne: każde `update_test_case` — nawet same `tags` — nadaje krokom **nowe `id`** (7259 → 7263 → 7267) przy tej samej treści; nie porównuj kroków po `id` między wersjami. Przypadek typu **`filled`** (z szablonu) przyjmuje w `update_test_case` wyłącznie `priority` — tytuł i tagi zmienia się na szablonie.

**Wyjście, gdy już coś powstało:** `PATCH /project/{KOD}/tcase/{seq}` nadpisuje `title`, `priority`, `precondition`, `steps`, `tags`, `requirements`, `links`, `customFields` — nie `folderId`. Zamiast prosić użytkownika o ręczne sprzątanie, **przerób śmieć na pierwszy prawdziwy test case** z zestawu — rejestr zostaje czysty. W `PATCH` **nie wysyłaj pola `type`** (jest tylko przy tworzeniu).

Powiązane: [[qasphere-api-niszczy-diakrytyki]]
