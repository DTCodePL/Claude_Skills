---
name: mobywatel-nie-moze-byc-logowaniem
description: mObywatela nie wolno użyć jako metody logowania — zakaz wprost w OWU usługi przekazywania danych; sprawdzone u źródła 2026-09-20
metadata: 
  node_type: memory
  type: project
  originSessionId: cf792c89-c163-40e8-b2f7-08bbe1468492
  modified: 2026-09-20T20:49:16.538Z
---

„Zaloguj przez mObywatel" **nie jest dostępne** dla Zebrani.pl ani dla żadnego
innego podmiotu komercyjnego — i blokada jest regulaminowa, nie techniczna.

Sprawdzone 2026-09-20 w pobranym tekście źródłowym (nie ze streszczenia):
**Ogólne warunki świadczenia usługi przekazywania danych z aplikacji mObywatel,
wersja 0.8**, <https://www.gov.pl/attachment/90d46899-76bd-4b1f-9df2-344ddb6e2f59>.

Trzy fakty, które rozstrzygają sprawę:

1. **§ 2 ust. 9 pkt 4** — świadczenie Usługi nie może „być wykorzystywane do
   wielokrotnego uwierzytelniania w Systemie Podmiotu (w procesie logowania do
   Systemu Podmiotu)". Dokładnie to, do czego chcielibyśmy jej użyć.
2. **Każdy zestaw danych zawiera PESEL, żaden nie zawiera adresu e-mail**
   (§ 2 ust. 6, tabela zestawów mObywatel/mDowód). PESEL to nadmiarowość wobec
   minimalizacji RODO w programie lojalnościowym; brak e-maila zderza się
   z `RB-KONTO-METODY-LOGOWANIA`, gdzie adres jest wymagany do utworzenia konta.
3. Firma prywatna **może** korzystać z tej usługi (OWU definiują „Podmiot" jako
   publiczny **albo niepubliczny**, art. 15 ustawy o aplikacji mObywatel; usługa
   jest bezpłatna wg § 8 ust. 1) — więc odmowa NIE wynika z bycia JDG. To częsty
   błędny domysł.

Nie mylić trzech rzeczy: **aplikacja mObywatel** (usługa z art. 15, jednorazowe
przekazanie danych), **login.gov.pl / Profil Zaufany** i **Węzeł Krajowy**
(infrastruktura wokół usług publicznych). To nie są wymienne nazwy tej samej
rzeczy, a research, który je skleja, jest błędny.

Pułapki proceduralne, gdyby temat kiedyś wrócił: brak sandboxa (§ 2 ust. 11 —
„nie udostępnia usługi do celów testowych"), funkcja musi istnieć w produkcie
**zanim** złoży się wniosek (§ 2 ust. 12), przepływ to QR / kod 6-cyfrowy
i komponent `mObywatel_BackSystem`, **nie OAuth/OIDC/SAML**.

**Odrzucone 2026-09-21** decyzją właściciela produktu: Feature #2217 i PBI #2218
pod Epikiem #2017 „Pomysły na dalszy rozwój" są w stanie `Removed`, z pełnym
uzasadnieniem w komentarzu do #2218.
OWU to wersja 0.8 i minister może ją zmienić — powrót do tematu zaczyna się od
ponownego przeczytania aktualnej wersji, nie od tej notatki.

Powiązane: [[zebrani-adres-powrotu-po-zalogowaniu]],
[[zebrani-logowanie-personelu-bez-turnstile]].
