---
name: project_buyer_name_sharing_617
description: PBI
metadata: 
  node_type: memory
  type: project
  originSessionId: fb660c76-6c54-45e2-ae74-fa73d1825455
---

PBI #617 — DONE, zacommitowane+pushnięte na main (oba repo to GitHub: DTCodePL/TachoPingFE, DTCodePL/TachoPingBE; NIE Azure DevOps → commity nie auto-linkują się do work itema). DevOps: taski FE#618/BE#619/DB#620 → Done, PBI #617 → „Ready for tests" + przypisany Piotr Tuński; Figma#621/Manual#622/E2e#623 zostają właścicielom. Script00040 zaaplikowany na dev DB — do uruchomienia na test/prod.

**Model:** jedno źródło WARTOŚCI imienia/nazwiska = `Users.FirstName/LastName`. Edytory: **„Dane do faktury" (osoba) ↔ „Zgody marketingowe"**. Karta profilu u góry Ustawień pokazuje nazwisko (read-only). Podstawy prawne/retencja rozdzielone per cel: faktura = kopia w `BillingData` (synchronizowana), zgoda = flaga `Users.MarketingConsent`.

**WAŻNE (poprawka po feedbacku usera):** „Kanały komunikacji" (sekcja kontaktu, `ContactData`) to WYŁĄCZNIE konfiguracja GDZIE wysyłać przypomnienia (telefon/SMS/WhatsApp/e-mail) — NIE miejsce na tożsamość. Imię/nazwisko zostało stamtąd USUNIĘTE (fix: FE `c1bad62`, BE `30f8525`). PBI nazwało tę sekcję „dane kontaktowe", ale w realnej apce to czysta konfiguracja kanałów — nie dodawać tam nazwiska. Marketing też NIE ma osobnej sekcji — jest w sekcji „**Konto**" (`account-settings`).

**BE:** `Script00040` → `Users.MarketingConsentRevokedAt` (audyt). `OwnerRepository/UpdateOwnerName.Sql` (zapis kanoniczny, `COALESCE(NULLIF(@x,''),...)` = puste nie nadpisuje) + `BillingDataRepository/UpdatePersonNameIfPersonTypeAsync.sql` (sync do BillingData TYLKO gdy `TaxId IS NULL`). `UpdateMarketingConsent.Sql`: nazwisko zawsze (COALESCE), `Phone`=NULL przy revoke, `MarketingConsentRevokedAt=SYSUTCDATETIME()` przy revoke. `OwnerController`: endpoint marketingu (po zapisie sync do BillingData) + billing-data person (`TaxId==null` → `UpdateOwnerNameAsync`) propagują nazwisko; firma NIE rusza kanonicznego nazwiska. Endpoint **contact-data NIE dotyka nazwiska** (cofnięte). `UpdateContactDataRequest` = tylko phone/phoneType/emails.

**FE:** współdzielony `src/app/shared/owner-name/` — `OwnerNameFields` (`[firstNameControl]`/`[lastNameControl]`, `idSuffix`) + `owner-name-form-group.ts` (`createOwnerNameGroup`, `ownerNameFromUser`, `syncOwnerNameWhenPristine(controls, currentUser)` = effect patchujący nazwisko z `currentUser` gdy `pristine`; sync międzysekcyjny + „prefill≠zgoda"). Używany TYLKO w: `account-settings` (marketing, sekcja „Konto") i `invoice-settings`/`vat-invoice-sheet` (faktura). Marketing: nazwisko WYJĘTE z `@if(consent)` (widoczne zawsze), zawsze wysyłane. Faktura: prefill z `currentUser`; `OwnerService.updateBillingData` patchuje `currentUser` nazwiskiem dla osoby (firma=null→nie nadpisuje). i18n (×4): `OWNER.NAME.FIRST_NAME/LAST_NAME`, `OWNER.SETTINGS.CONSENT.PREFILL_NOT_CONSENT`.

**E2E (Playwright desktop 1440 + mobile 390, test.user2) — PASSED:** faktura↔marketing sync (FE live + DB Users kanoniczne + BillingData person sync), cofnięcie zgody zachowuje nazwisko (flaga 0 + RevokedAt + Phone NULL), firma nie rusza nazwiska, prefill nie zaznacza zgody.

**RODO:** display(zawsze) vs use(za zgodą); kasacja konta `PurgeAccountAsync.Sql` BEZ zmian — record-of-record faktur u Fakturowni/KSeF (założenie).

**Pułapka środowiska:** IDE/proces w tle modyfikuje pliki BE w trakcie pracy (np. `Przelewy24Configuration.cs`, `Helpers/Logger/ProjectLogger.cs` — cudze WIP) → commituj z pathspec `git commit -- <ścieżki>`, nie `git add -A`. Historia gita FE bywała przepisywana zewnętrznie (squash do istniejących commitów). Zob. [[feedback_partial_commit_pathspec]], [[project_buyer_invoice_data_refactor]], [[project_settings_contact_channels]], [[project_marketing_consent]].
