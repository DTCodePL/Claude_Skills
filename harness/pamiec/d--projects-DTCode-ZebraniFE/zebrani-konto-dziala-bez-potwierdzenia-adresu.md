---
name: zebrani-konto-dziala-bez-potwierdzenia-adresu
description: "Natychmiastowe zalogowanie po kodzie SMS to zatwierdzone wymaganie, nie regresja; brakuje za to przypomnienia na pulpicie"
metadata: 
  node_type: memory
  type: project
  originSessionId: e878aa18-03f4-4bc8-a217-8e1f45676f3d
  modified: 2026-09-07T08:15:04.046Z
---

Rejestracja klienta kończy się **utworzeniem konta i natychmiastowym zalogowaniem**
po przepisaniu kodu SMS. Nie ma ekranu „Sprawdź e-mail" i **nie powinno go być**.

`WP-POTWIERDZENIE-ADRESU-EMAIL` (status `zatwierdzony`) stanowi wprost:
*„Konto działa i pozwala się zalogować bez potwierdzenia"*, a jego sposób weryfikacji
brzmi *„Założenie konta i próba zalogowania przed potwierdzeniem potwierdza, że konto
działa bez potwierdzonego adresu"*. `UI-PUBLICZNE-REJESTRACJA-KLIENTA` linia 329 dokłada:
*„Potwierdzenie adresu e-mail odbywa się poza tym ekranem i nie warunkuje utworzenia konta"*.
To jest też **dosłowne kryterium akceptacji PBI #1365**, 2026-09-07 w `Ready for tests`.

Potwierdzenie adresu jest **terminem 48 h na usunięcie konta**, nie bramką aktywacyjną.
Termin biegnie od skutecznego przekazania wiadomości do doręczenia, nie od założenia konta.

**Czego naprawdę brakuje (PBI #1958, taski 1959–1964, Feature #1410):** przypomnienia
po zalogowaniu i ponownej wysyłki wiadomości. **Pas stoi w powłoce, NIE na pulpicie** —
konto wyłącznie klienckie pulpitu nie ma (`DEC-KLIENT-BEZ-PULPITU`), a rolę klienta ma
domyślnie każde konto. Zdanie z `WP-POTWIERDZENIE-ADRESU-EMAIL` o „interfejsie pulpitu"
było nieaktualne i zostało 2026-09-07 poprawione u źródła; brzmienia żyją w
`UI-LAYOUT-ZALOGOWANY`, sekcja „Pas komunikatu o stanie konta". PBI #1365 zostawiło tę dziurę **świadomie** —
wymienia oba braki w sekcji „Czego tu świadomie nie ma". Backend miał 2026-09-07 wyłącznie
anonimowe `inspect` / `confirm` / `reject`; brak autoryzowanego odczytu stanu i wysyłki
ponownej. Model danych już wystarcza: `Accounts.EmailConfirmedAt` oraz `ExpiresAt`,
`HardBouncedAt`, `DeliveryHandedOffAt` na zgłoszeniu potwierdzenia.

**Why:** Zgłoszenie „automatycznie zalogowało mnie, a przecież trzeba potwierdzić e-mail"
wygląda na oczywisty błąd i kusi, żeby dorobić ekran blokujący. Taka „naprawa" odwróciłaby
zatwierdzone wymaganie i wywróciła kryterium akceptacji zadania będącego w testach.

**How to apply:** Zanim uznasz to zachowanie za defekt, przeczytaj
`wymagania-przekrojowe/potwierdzenie-adresu-email.md` i opis PBI #1365. Jeśli ktoś prosi
o ekran „Sprawdź e-mail", pokaż mu tę sprzeczność i poproś o decyzję, zamiast implementować —
to zmiana dokumentacji, kontraktu `/registration/confirm` i logiki BE, nie łatka w komponencie.
Powiązane: [[zebrani-claudemd-bywa-nieaktualny-wobec-decyzji]], [[ado-zadanie-musi-byc-samowystarczalne]].
