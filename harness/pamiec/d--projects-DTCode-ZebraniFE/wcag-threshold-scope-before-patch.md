---
name: wcag-threshold-scope-before-patch
description: "Zanim dołożysz element UI żeby przejść próg kontrastu, sprawdź czy próg w ogóle dotyczy tej roli — inaczej produkujesz łatkę"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b3d00754-daff-496a-9afc-2a22018d9f66
  modified: 2026-08-23T21:42:09.895Z
---

Gdy pomiar kontrastu „wymusza" dołożenie czegoś do komponentu (obrys, tło, obwódka), **najpierw ustal, czy próg dotyczy tej konkretnej roli** — dopiero potem projektuj. Automatyczny pomiar mówi, czy para przechodzi, ale nie mówi, czy tę parę w ogóle należało mierzyć.

Konkretnie WCAG 1.4.11: wymaga 3:1 dla „visual information **required to identify** user interface components and states". Obrys albo kształt podlega progowi **tylko wtedy, gdy to on identyfikuje kontrolkę lub jej stan** — pierścień focusu, obramowanie pola formularza (tło pola bywa równe tłu strony), warianty `outlined`/`text`. **Wypełniony przycisk z etykietą przechodzącą 4,5 identyfikuje się etykietą** i jego wypełnienie NIE podlega progowi 3,0 wobec tła strony.

**Why:** 2026-08-02 zastosowałem próg 3,0 do wypełnionego CTA (Wasabi 400 na Cream, 1,46:1) i dołożyłem obrys Wasabi 700, mimo że etykieta Ink na Wasabi daje 11,09:1. Damian to odrzucił: „to obramowanie wygląda okropnie… mam wrażenie, że to jakieś łatanie taśmą problemu WCAG, zamiast holistyczne podejście". Miał rację merytorycznie, nie tylko estetycznie. Sygnał ostrzegawczy, który przegapiłem: **rozwiązanie było widoczne tylko w jednym trybie** (w Dark obrys i wypełnienie to ten sam Wasabi 300) — prawdziwa decyzja o anatomii komponentu nie znika przy przełączeniu motywu.

Ten sam błędny argument podparł jeszcze dwie korekty (warianty funkcjonalne, `secondary` w Dark). Ich wartości okazały się dobre, ale z **innych** powodów (próg tekstowy 4,5 przy hover/active; jakość percepcji) — czyli uzasadnienie było fałszywe nawet tam, gdzie wynik był poprawny.

**Ten sam błąd w drugą stronę, 2026-08-03.** Zgłosiłem Damianowi „naruszenie AA 3,62:1" w banerze komunikatu błędu — a zmierzoną parą była **ikona**, nie tekst. Ikona to treść nietekstowa: obowiązuje ją próg **3,0**, więc 3,62 przechodzi. Tekst banera stał na zupełnie innym tokenie (`default-text`, 9,86) i nigdy nie był zagrożony. Sprawdziłem to dopiero po odczytaniu, **do czego realnie przypięty jest każdy węzeł** — a nie po nazwie tokenu, która brzmiała jak „tekst błędu". Fałszywy alarm kosztował rundę decyzji: Damian zdążył wybrać wariant na podstawie mojej błędnej diagnozy.

**Trzecia odsłona, 2026-08-23 — reguła zwalniająca ikonę była sformułowana odwrotnie.** Pisałem w briefach: „ikona **stojąca obok etykiety** nie podlega progowi, bo kolor nie jest jedynym nośnikiem". To fałsz. Rozstrzyga nie sąsiedztwo etykiety, tylko **czy etykieta powtarza tę samą informację**:

- **przycisk `outlined`/`text`** — etykieta i ikona niosą to samo, w tym samym kolorze severity → ikona zwolniona z progu, słusznie;
- **`Messages`** — etykieta jest na `default-text` i niesie **treść komunikatu**, a nie jego rangę. Severity niesie **wyłącznie ikona** → obowiązuje **3:1**.

Zastosowana dosłownie, moja reguła zwalniała z progu dokładnie tę ikonę, która go najbardziej potrzebuje. Wyłapał to wykonawca, zanim zdążyła zaszkodzić.

**How to apply:** Zanim zgłosisz naruszenie albo dołożysz element do komponentu, **odczytaj `boundVariables` realnego węzła**, zamiast wnioskować z nazwy tokenu — `danger-text` bywa kolorem ikony, nie tekstu. Potem przypisz parze **próg właściwy dla jej roli**: 4,5 dla tekstu, 3,0 dla treści nietekstowej i elementów identyfikujących kontrolkę, brak progu dla dekoracji. Zanim dołożysz element „bo pomiar nie przechodzi", odpowiedz na pytanie: *co identyfikuje tę kontrolkę bez tego elementu?* Jeśli odpowiedź brzmi „etykieta, z zapasem" — próg nie dotyczy tej pary i para nie powinna być w `contrast-pairs.ts`. Argument „lepiej widać kształt" jest legalny, ale nazywaj go **jakością percepcji**, nigdy wymogiem WCAG. Sprawdź też, czy proponowana zmiana działa w obu motywach — zmiana widoczna tylko w jednym to prawie zawsze łatka. Powiązane: [[skill-tokens-are-stale]].
