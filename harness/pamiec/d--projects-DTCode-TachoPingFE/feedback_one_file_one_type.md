---
name: feedback-one-file-one-type
description: Każdy interfejs/klasa TypeScript musi być w osobnym pliku — zasada 1 plik = 1 interfejs/klasa
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 84f9308d-49ff-498b-adb6-2f463a523b22
---

Stosujemy zasadę: 1 plik = 1 interfejs / 1 klasa TypeScript.

**Why:** Użytkownik wprost tego zażądał — nie łączyć wielu typów w jednym pliku.

**How to apply:** Każdy interface/class/type w DTO lub modelu trafia do własnego pliku. Barrel `index.ts` re-exportuje wszystkie typy z folderu. Dotyczy zarówno requests jak i responses. Pliki mogą się wzajemnie importować (np. `auth.response.ts` importuje `AuthUserResponse` z `auth-user.response.ts`). Plik typu `auth.response.ts` z kilkoma interfejsami (`AuthResponse` + `AuthUserResponse` + `ContactDataResponse`) to antywzorzec — rozbij od razu, nie zostawiaj zbiorczego pliku tylko dlatego, że tak było wcześniej.
