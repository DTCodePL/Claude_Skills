---
name: zebrani-domena-ado-platnosci-indeks
description: "Zebrani domena i procesy — ADO, Stripe, Fakturownia, logowanie i sesja, PRE, integracje (GUS, Teams, EUR-Lex)"
metadata:
  node_type: memory
  type: reference
  modified: 2026-11-05T00:00:00.000Z
---

Podindeks MEMORY.md — jedna linia na wpis; pliki leżą w tym samym katalogu.

- [DTCode to nie podmiot prawny](dtcode-to-nie-podmiot-prawny.md) — faktury od DDSoftware
- [Historia karty bez stanu pustego](zebrani-historia-karty-bez-stanu-pustego.md) — rodzi się z 1. zdarzeniem
- [Słownik poziomów zamknięty](zebrani-slownik-poziomow-jest-zamkniety-i-zmierzony.md) — 35 pozycji, 6 kategorii
- [Zadanie w ADO samowystarczalne](ado-zadanie-musi-byc-samowystarczalne.md) — 100% w opisie
- [Opis HTML w ADO bez `\`](ado-opis-html-bez-ukosnikow.md) — `<pre>` łam `<br>`, ścieżki `D:/…`
- [Sprint ADO > 1000 elementów](ado-sprint-limit-1000-elementow.md) — Sprint 1 nie otwiera się; iteracje bez dat; propozycja 2-tyg. (11.2026)
- [Backlog przed „osobnym PBI”](ado-backlog-przed-pbi-uzupelniajacymi.md) — 2 z 4 dublowały #1632/#1548; WIQL + opisy
- [MCP azure-devops i REST ADO](ado-mcp-niedostepny-w-claude-code.md) — MCP działa; REST i załączniki: wartość z ~/.claude.json wprost, NIE koduj ponownie (401); załączniki przed sprzątaniem _robocze
- [EUR-Lex nie renderuje się](eurlex-nie-renderuje-sie-webfetch.md) — ISAP i API Sejmu
- [Produkcja to dedykowany mikr.us](zebrani-srodowisko-produkcyjne-mikrus.md) — serwery w Finlandii
- [Konto działa bez potwierdzenia](zebrani-konto-dziala-bez-potwierdzenia-adresu.md) — SMS = wymaganie
- [Nieważna sesja GUS = pustka](gus-bir-niewazna-sesja-zwraca-pustke.md) — zmierzone
- [Kreator blokuje Playwrighta](zebrani-kreator-blokuje-nawigacje-playwrighta.md) — beforeunload
- [Maile puli kodów QR = poller](zebrani-powiadomienia-puli-kodow-to-poller.md) — co 60 s
- [Adres powrotu po logowaniu](zebrani-adres-powrotu-po-zalogowaniu.md) — ?powrot= biała lista /panel
- [Task Figma → Done z FE/BE/DB](ado-task-figma-done-gdy-makiety-gotowe.md) — otwarte Manual/E2e
- [Personel bez Turnstile](zebrani-logowanie-personelu-bez-turnstile.md) — WP-OCHRONA l.50
- [Graph × transkrypcje Teams](graph-teams-transkrypcje-pulapki.md) — GUID nie UPN
- [BENEFIT_USE przy identyfikacji](zebrani-benefit-use-zapisuje-kazda-identyfikacja.md) — typ 4 = F5
- [Połączenia 1:1 = adhocCalls](teams-mostek-nie-widzi-polaczen-1-1.md) — meetingrecap → resolve
- [Pola opcjonalne kreatora → krok 3](zebrani-kreator-pola-opcjonalne-w-kroku-3.md) — „bez tego działa?”
- [mObywatel nie jako logowanie](mobywatel-nie-moze-byc-logowaniem.md) — OWU § 2 ust. 9 pkt 4
- [Pomysły i spike'i w ADO](zebrani-ado-wzorzec-pomyslu.md) — Epic 2017, tag pomysł (+ spike)
- [PBI refaktoru / zależności](zebrani-ado-wzorzec-refaktoru.md) — instrukcja w PBI, tylko task FE, bez testera
- [Cloudflare cache pre.zebrani.pl](cloudflare-cache-krawedzi-pre-zebrani.md) — sprawdź cf-cache-status
- [Stakeholder a tagi ADO](ado-stakeholder-nie-tworzy-tagow.md) — TF401289 = poziom dostępu
- [PRE na Stripe sandbox](zebrani-preprod-stripe-sandbox-wlaczony.md) — od 2026-10-12, wspólny z lokalnym: siatka #2705 zwraca cudze
- [SSR bez sesji: curl + log BE](ssr-zadania-bez-sesji-dowod-curl-log-be.md) — ciche 401
- [Refresh token jednorazowy](zebrani-refresh-token-jednorazowy-rotowany.md) — zapisz ciasteczka po każdym kontekście
- [Konto testowe Stripe](zebrani-stripe-konto-testowe.md) — klucz w appsettings.Development (nie czytać); pk z profilu `zebrani` Stripe CLI; BLIK, min 2 zł, zegary
- [Fakturownia PRE: dtcode1 = sandbox](zebrani-fakturownia-token-pre-niewazny.md) — od 2026-10-19 bez limitu 3/mies.; prod dymekk208j nigdy do testów; stronicuj po 25; requeue przez sqlcmd -I; login panelu w INT-FAKTUROWNIA (rew. 2026-10-19)
- [Stripe: ponowienia 1/3/5/7/9 dni](stripe-wlasny-harmonogram-ponowien.md) — brak „2 dni”; Zebrani: 3× co dzień (+1/+2/+3)
- [Stripe przy unpaid: szkic nowego okresu](stripe-unpaid-szkic-nowego-okresu.md) — stara zapłacona ≠ active; cancel zostawia open + szkic
- [Ręczne expire Checkout → webhook](stripe-reczne-wygaszenie-checkout-wywoluje-webhook.md) — expires_at bez zmian; wypisz wszystkie ścieżki zamykające zlecenie w planie
- [Pomysł w ADO = krótka notatka](ado-pomysl-to-krotka-notatka.md) — pomysł + do ustalenia, bez pełnego szablonu
- [Ready for Review = 2 znaczenia](ado-ready-for-review-dwa-znaczenia.md) — Fix To Do = czeka na dev; QA Blocked PBI czekają na te Bugi
- [Komentarz domknięcia: uwagi architekta](ado-komentarz-uwagi-architekta-dla-testera.md) — metoda retestu, artefakt automatu, ryzyko resztkowe (20.12)
- [Adres w Stripe po porzuconym zakupie: odrzucone](zebrani-adres-w-stripe-po-porzuceniu-odrzucone.md) — #4090 zbędny (23.12); wyniki próby Checkout, nie proponować ponownie
- [Zapis opisów przez agentów: porównaj](ado-zapis-przez-agentow-porownaj.md) — kod 200 mimo literówek; odczyt get_batch i porównanie słów
