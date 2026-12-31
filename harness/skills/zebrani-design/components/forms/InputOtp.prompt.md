PrimeNG `p-inputotp`. **The app does not use it.** Every short code is one real input with drawn cells, so pasting, the password manager and the phone's code autofill work as in any other field (WCAG 2.2 SC 3.3.8).

- **Seller's 4-digit PIN at login** — `zeb-pin-input-cells`: one `type="password"` field. A filled cell shows a stamp, never the digit, so the PIN does not reach the page content or a screen reader.
- **Six-digit SMS code** — `zeb-verification-code-field`: one text field, the digits are visible in the cells.

The PIN is always exactly 4 digits. It is not a one-time start PIN and the seller does not change it on first login. The form is sent by "Zaloguj się" or Enter, never by the fourth digit. Failure copy must NOT distinguish an unknown phone number from a wrong PIN; the lockout after repeated failed attempts gets its own message stating the time left (its rules are owned by the PIN policy, WP-FORMAT-PINU-PERSONELU). Both belong to the form, not this component.
