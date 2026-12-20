---
name: codex-wiadomosc-wazy-tyle-ile-effort
description: "Codex (ChatGPT Plus) pokazuje limit w wiadomościach, ale waga wiadomości rośnie z modelem, kontekstem i effortem — effort NIE jest darmowy; oficjalne widełki Plusa"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: dd282186-f5d2-4380-8e82-058b5804a53a
  modified: 2026-09-30T20:33:34.167Z
---

Wpisałem do routingu (2026-09-16) zdanie „Codex liczy wiadomości, więc effort
na wiadomość jest darmowy — bierz najwyższy". Damian to wyłapał: „z tego by
wynikało, że nie ma sensu korzystać z mniejszych effortów — to nie może być
prawda". Sprawdzone na oficjalnej stronie cen Codexa
(`learn.chatgpt.com/docs/pricing`): *„The number of messages you can send
depends on the model used, size and complexity of your tasks"* oraz *„Model
choice, context, reasoning, tool use, retrieval, and caching all affect
usage"*. „Wiadomość" to jednostka **wyświetlania** limitu, nie rozliczenia.
Oficjalne widełki Plusa / 5 h: Luna 250–2000 · Terra 25–200 · Sol 10–100 ·
Astra 5–45 (stara rozpiska miała 20–110 / 15–90 / 3–30 — ze źródeł
zewnętrznych).

**Why:** przeniosłem to zdanie z własnej rozpiski z 6.09, która sama
zastrzegała „limity policzone, nie zmierzone", i zbudowałem na nim regułę
(„na Sol nie oszczędzaj effortu"). Fałszywa premisa z **własnego** starszego
dokumentu jest tak samo groźna jak z cudzego — a trudniejsza do zauważenia,
bo brzmi jak coś już ustalonego.

**Zmierzone 2026-09-16 (9 wiadomości Codexa):** pełna skala `minimal…ultra`
działa na Lunie i Terrze, nie tylko na Sol — stara blokada wrappera była
nieaktualną obserwacją. Effort jest **stosowany**: zadanie rozumowe bez
narzędzi (prawda 12) Luna `low` → 11 przy 18,8 k tokenów, `xhigh` → 12 przy
23,9 k; w repo `xhigh` zrobił to samo w 3 wywołaniach narzędzi zamiast 6.
Pułapka wrappera przy okazji: `StandardInputEncoding` nie był ustawiony —
brief z polskimi znakami wysłany z tła (`Start-Job`) padał na „input is not
valid UTF-8"; naprawione jawnym UTF-8 bez BOM.

**Aktualizacja 2026-09-23 (linia GPT-6):** ta sama strona cen podaje dla Plusa
/ 5 h: GPT-6 Luna 350–3000 · GPT-6 Sol 15–150 · GPT-6 Astra 5–45 (GPT-5.6 bez
zmian). Sol przejął role Terry — jego wiadomość waży ~1,3× wiadomość Terry,
ale II `medium` 39,8 wobec 30,1. GPT-6 wymaga Codex CLI ≥ 0.155 (szczegóły:
skill `external-workers`).

**Aktualizacja 2026-09-30 (GPT-6.1 Sol):** role Sola przeszły na
`gpt-6.1-sol` — Plus 15–160 / 5 h (6 Sol 15–150), ta sama cena tokenu
i zwięzłość (25 M tokenów wyjścia na indeks przy `high`), II +4–8 pkt.

**How to apply:** na Codexie effort dobieram do roli tak samo jak na Sparku:
Sol (`gpt-6.1-sol`) `high` do recenzji (świadomy wydatek, nie „darmowy
dodatek"), trudnego researchu i przelewu ciężkich briefów, `medium` do
researchu; Luna (`gpt-6-luna`) `xhigh` do przelewu lekkiego i masówki (`max`
per zadanie, gdy poprawność > czas). Każde zdanie o tym, *jak liczy*
abonament, cytuję ze strony dostawcy albo oznaczam jako niezmierzone — nie
z poprzedniej wersji własnej tabeli.

Pokrewne: [[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]]
