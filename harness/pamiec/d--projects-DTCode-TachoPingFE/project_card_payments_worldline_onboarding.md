---
name: project_card_payments_worldline_onboarding
description: "Onboarding płatności kartą (Worldline przez P24) + korekta danych firmy (REGON, kod pocztowy)"
metadata: 
  node_type: memory
  type: project
  originSessionId: adaedcbd-3929-4bca-aa93-da06d818c7a3
---

Agent Rozliczeniowy P24 włączył przelewy; **płatności kartą czekają na osobną umowę z Worldline + zgodę ich Działu Ryzyka** (prowizja 1,29%+0,30 PLN, +1% karty spoza EOG, +1,2% karty biznesowe spoza PL). Stan na 2026-06-22: dokumenty kompletowane (zrzut bankowości Nest z IBAN, faktura domeny SEOHOST→DDSoftware, skan dowodu), dane biznesowe podane (obrót ~10k netto, ~300 transakcji/rok, najtańszy 15 zł netto, najdroższy 15k netto=100 aut).

Aby spełnić wymogi strony dodano **REGON `382623854`** (firma = JDG/CEIDG → **brak KRS**, KRS tylko dla spółek/stowarzyszeń) i **poprawiono błędny kod pocztowy 75-367 → 75-386 Koszalin** (poprawny wg CEIDG/faktury SEOHOST; Script00030 miał literówkę). REGON przeszedł całą architekturę „jednego źródła prawdy": `Company.Regon` w dbo.AppConfig (Script00053 = INSERT REGON + UPDATE AddressCity) → `GET /config/company` (CompanyDataConfig/CompanyDataResponse) → FE [[project_company_data_centralization]] (CompanyConfigService.regon + env ×3) → stopka, /public/contact, §1 Regulaminu (PUBLIC.TERMS.S1_TEXT ×4) + stopki maili ({CompanyRegon} w 6 dict EmailNotificationService + EmailDigestSender + 6 szablonów). Maile i faktury Fakturownia/KSeF (SplitCity) łapią adres z configu automatycznie. Pozostałe 4 wymogi strony były już OK (checkbox akceptacji Regulaminu blokujący zakup, §8 odstąpienie 14 dni, imię/nazwisko/adres w formularzu).

**Rekurencja działa tylko z kartą i BLIK, NIE z przelewem** (przelew = brak tokenu/mandatu do auto-pobrania; karta=card-on-file+3DS, BLIK=alias). Pierwsza płatność przelewem na hostowanej bramce P24 nie zostawi tokenu → odnowienie padnie; stąd aktywacja kart jest praktycznie konieczna dla modelu subskrypcyjnego [[project_owner_subscription_purchase]].

Deploy: FE+BE razem. Script00053 odpala się automatycznie przez DbUp na starcie BE (Program.cs `WithScriptsEmbeddedInAssembly`, csproj `**\*.sql`) na preprod+prod — UPDATE adresu MUSI przejść, bo FE fallback z env łapie tylko PUSTY REGON, a nie istniejący-błędny addressCity. ZACOMMITOWANE na main + push 2026-06-22 (FE af52ab5, BE 57aeec2), deploy ręcznie wywołany: FE deploy.yml + BE deploy-mikrus.yml, environment=PreProd+Prod, runner=local (oba workflow mają te same inputy environment{PreProd|Prod|PreProd+Prod}+runner{github|local|self-hosted}, matrix równolegle). Wszystkie 4 nogi success.

GOTCHA (fix 96db821): dodanie pola do `CompanyData` MUSI iść z bumpem `CACHE_VERSION` w CompanyConfigService — inaczej stary wpis w localStorage (bez `regon`, stary adres) nadal ważny → `company.regon()` undefined → ngx-translate zostawia `{{regon}}` DOSŁOWNIE w stopce + trzyma stary kod pocztowy. Bump 1→2 unieważnił cache. CACHE_VERSION jest teraz 2.
