---
name: mplrt-preprod-zaproszenia-i-dane
description: "Na preprodzie MPLRT zaproszenia do panelu wysyła Damian; tester może usuwać zastane dane (np. logotypy sponsorów), żeby uzyskać pusty stan startowy"
metadata:
  node_type: memory
  type: project
  originSessionId: e7415afa-fe37-4c62-9a0c-72d5bc72b563
  modified: 2026-12-09T10:15:53.890Z
---

Decyzje Damiana z 9 grudnia 2026, podjęte na bramie QA Sphere przy uzupełnianiu warunków wstępnych 19 przypadków panelu Sponsorzy:

- Zaproszenia na konto redaktora preprodu (`https://pre.mplrt.eu`) wysyła Damian. Przypadki QA Sphere mówią „poproś Damiana Dziurę (DTCode) o zaproszenie” i nie podają żadnego adresu e-mail.
- Tester może usuwać na preprodzie dane, których sam nie dodał (np. logotypy sponsorów), żeby uzyskać pusty stan startowy. Przypadki dodają ostrożność: najpierw upewnić się, że nikt inny nie testuje teraz tego panelu.

**Why:** dokumentacja nie mówi, kto ma konto na preprodzie ani czy dane tam są wspólne; recenzja QA Sphere zgłosiła oba braki jako P1/P2.
**How to apply:** w warunkach wstępnych przypadków MPL na preprodzie używaj tego sformułowania zamiast „Twoje konto redaktora preprodu” bez instrukcji; haseł nigdy nie wpisuj (zob. [[mplrt-preprod-konto-redaktora]]).
