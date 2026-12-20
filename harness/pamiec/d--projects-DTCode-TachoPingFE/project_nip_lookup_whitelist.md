---
name: project_nip_lookup_whitelist
description: NIP→company autofill now uses GUS BIR1.1 (REGON) SOAP; MF White List removed
metadata:
  node_type: memory
  type: project
  originSessionId: 4806ea41-146b-426a-a5eb-06c0f16a7a8a
---

NIP→company-data autofill (pola: nazwa, ulica, nr budynku/lokalu, kod, miasto) działa przez **GUS BIR1.1 (REGON)** — SOAP 1.2 + WS-Addressing, usługa `https://wyszukiwarkaregon.stat.gov.pl/wsBIR/UslugaBIRzewnPubl.svc`, klucz prod `aa64dab3e5e64e6baf80` w `appsettings.json` (`ExternalServices:Gus` {ServiceUrl, UserKey, Enabled}). **MF „Biała lista" (wl-api.mf.gov.pl) usunięta** w całości (service/options/model + sekcja config).

BE (`d:\projects\DTCode\TachoPingBE\TachoPingBE`): `GusBir1CompanyLookupService : ICompanyLookupService` (raw `HttpClient`, bez pakietów WCF). Przepływ: `Zaloguj`(klucz)→`sid` cache'owany w `IMemoryCache` 30 min (semafor serializuje login) → `DaneSzukajPodmioty`(NIP) z nagłówkiem HTTP `sid` → odpowiedź MTOM, regex wyłuskuje `…Result`, `HtmlDecode`→`XDocument`. Pusta odpowiedź przy sesji z cache → 1× relogin+retry. Pomocnicze pliki: `ExternalServices/Helpers/GusSoapEnvelopes.cs`, `ExternalServices/Models/GusSearchResult.cs`, `ExternalServices/Options/GusBir1Options.cs`. Rejestracja w `StartupSettings/ExternalServicesConfiguration.cs`.

**Kontrakt niezmieniony** → `GET /company/nip/{nip}` (CompanyController, AllowAnonymous) → `CompanyLookupResponse` (Nip, CompanyName, Street, BuildingNumber, ApartmentNumber, PostalCode, City). Dzięki temu **FE bez zmian** (`buyer-identity-fields.ts`, `company-lookup.service.ts`). GUS daje adres strukturalnie → znika kruche regexowe parsowanie z MF. `street` ma zdejmowany prefiks „ul./al./pl./os."; `KodPocztowy` formatowany do `XX-XXX`. **REGON nie jest zwracany** (GUS go podaje — łatwo dodać później do DTO/faktur/KSeF).

**Zweryfikowane na żywej usłudze prod** (2026-06-10): NIP `6692552025` → `DDSoftware Damian Dziura`, `Adama Śnieżka 10`, `75-386 Koszalin`, Typ `F`. **Build BE: 0 błędów/ostrzeżeń.** ⚠️ Działający proces BE trzeba zrestartować, by podmienił starą implementację (MF) na GUS.

Powiązane: [[project_checkout_pay_first_staging]], [[project_buyer_invoice_data_refactor]], [[project_invoices_fakturownia_ksef]].
