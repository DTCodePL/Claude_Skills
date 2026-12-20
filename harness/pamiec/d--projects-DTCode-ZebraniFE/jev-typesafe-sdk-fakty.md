---
name: jev-typesafe-sdk-fakty
description: "Jev (TypeSafe AI, @typesafe-ai/sdk 0.6.0) — API, cena, limity i zmierzone opóźnienie; tylko klasyfikacja, bez tekstu, obrazów i narzędzi"
metadata:
  node_type: memory
  type: reference
  originSessionId: 6a495ec9-9727-4fe8-955d-6b193ffdb3a3
  modified: 2026-10-04T11:37:14.421Z
---

SDK `@typesafe-ai/sdk` 0.6.0 zainstalowane globalnie w `C:\Users\Damian\node_modules`; typy w `dist/index.d.mts`, dokumentacja `docs.typesafe.ai` (`models.md` podaje ceny i limity).

- `new TypeSafeClient({ timeout })` czyta `TYPESAFE_API_KEY`. Klucz jest zmienną **User** — w poleceniu: `$env:TYPESAFE_API_KEY = [Environment]::GetEnvironmentVariable('TYPESAFE_API_KEY','User')`. Nigdy go nie wypisuj.
- `client.systemOne({ state, questions: { q: choice(instrukcja, { opcja: kryterium | null }) }, model })` → `answers.q.{ choice, confidence, probabilities }`, `usage.{ input_tokens, output_tokens }`. Typy pytań: `noul`, `choice`, `score`. Model **nie generuje tekstu**, nie widzi obrazów i nie wywołuje narzędzi — wybiera tylko z podanych opcji.
- Modele: `jev-latest` = `jev-preview` = `jev-1.13.0`. Cena 0,042 $/Mtok za wejście, wyjście darmowe. Limit 64k tokenów na żądanie, 32k na `state` + najdłuższe pytanie; 100K tok/s, 80 req/s. Najdokładniejszy po angielsku.
- Zmierzone 2026-10-04: ~260 ms na wywołanie niezależnie od liczby opcji (10/30/60/120), wszystkie trafienia poprawne, confidence 0,86–0,92, wyniki deterministyczne między przebiegami. Opcja leksykalnie podobna do właściwej zawsze na drugim miejscu.
- Znany problem dostawcy „Jev 1.13 jaggedness”: czyta polecenie dosłownie i jest wrażliwy na kolejność opcji. Wniosek z PoC: cel przejścia musi nazywać drogę słowami interfejsu, inaczej wynik to NEED_FALLBACK.

Zastosowanie w DTCode: [[browser-check-narzedzie]].
