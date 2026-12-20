---
name: brief-czerwony-test-tylko-dla-dowodu-poprawki
description: "W briefie wymagaj „czerwony bez poprawki” tylko od testów dowodzących poprawki, nigdy od testów regresji (gość, ścieżka bez zmiany)"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 056b2f9d-2699-4d35-9753-e0135bf0b8ca
  modified: 2026-10-23T14:31:27.289Z
---

W briefie poprawki wypisuj imiennie, które testy mają zczerwienieć na starym kodzie. Testy regresji (np. „gość → brak żądania”, ścieżka, której poprawka nie zmienia) przechodzą w obu wariantach i zostają zielone.

**Why:** 2026-10-23 (PBI #1402) Codex dwa razy zatrzymał się (STOP) na GK-A i GK-A2, bo brief żądał „każdy test musi zczerwienieć”, a jeden z testów był regresją. Każdy taki STOP kosztował pełny przebieg i część okna 5 h Codexa.

**How to apply:** w sekcji testów briefu pisz „czerwone na dzisiejszym kodzie: (x), (y); (z) to zielony test regresji”. Powiązane: [[workerzy-indeks]].

**Komentarze czerwonego testu (Bug #3596, 2026-12-13):** tester zostawił w spec numer Buga i zdanie prawdziwe tylko przed łatką („ten klucz dziś nie istnieje”) oraz osłabił typ, żeby test się kompilował przed łatką. Recenzja zgłosiła to jako łamanie zasady „kod dla człowieka”, a poprawka po zieleni zmienia plik objęty dowodem SHA. W briefie czerwonego testu pisz: komentarze opisują zachowanie docelowe w czasie teraźniejszym, bez numerów zgłoszeń i bez stanu sprzed poprawki; czerwień z błędu kompilacji (brak symbolu) jest dopuszczalna, nie obchodź jej rzutowaniem.
