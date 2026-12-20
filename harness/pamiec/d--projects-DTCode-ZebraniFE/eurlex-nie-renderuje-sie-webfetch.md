---
name: eurlex-nie-renderuje-sie-webfetch
description: "EUR-Lex zwraca pustą treść dla WebFetch; teksty aktów UE bierz z ISAP, API Sejmu albo z dwóch niezależnych źródeł wtórnych"
metadata: 
  node_type: memory
  type: reference
  originSessionId: bfa4cd00-ce6d-42bc-8f05-3f80ea12f388
  modified: 2026-08-28T10:36:51.792Z
---

**`eur-lex.europa.eu` nie renderuje się dla `WebFetch`** — zwraca pustą treść, także dla
wariantów `/legal-content/PL/TXT/HTML/` i `/eli/reg/.../oj`. Trzy niezależne researche
i moja własna próba potknęły się o to samo w jednej sesji (2026-08-27).

**Co działa zamiast:**

- **Polskie ustawy:** `isap.sejm.gov.pl` — PDF-y pobierają się i konwertują poprawnie.
  Jeszcze lepiej `api.sejm.gov.pl/eli/acts/DU/<rok>/<poz>/text.pdf` — czysty tekst aktu.
- **RODO po polsku:** literalna kopia hostowana przez UODO (`uodo.gov.pl/pl/file/727`).
- **Wytyczne EROD:** `edpb.europa.eu/system/files/...` — PDF-y bywają czytelne, ale
  Wytyczne 01/2022 nie dały się odczytać narzędziowo.
- **Akty UE, gdy nic innego nie zostaje:** dwa **niezależne** źródła wtórne i porównanie ich
  ze sobą. Tak zweryfikowano strukturę rozdziału III DSA (że `art. 17` leży w Sekcji 2,
  a `art. 19` wyłącza tylko Sekcję 3).

**Czego nie robić:** nie przyjmować pojedynczego streszczenia kancelarii za tekst przepisu —
w tej samej sesji źródła wtórne rozjeżdżały się co do liter w `art. 3` DSA.

Powiązane: [[skrypt-przed-audytem-agentowym]], [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]]
