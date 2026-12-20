---
name: zebrani-ssr-guard-przekierowuje-zalogowanego
description: "Strażnik sesji w SSR odsyła na logowanie także zalogowanego, bo żądanie dokumentu nie niesie poświadczenia — i Angular nie powtarza strażników po hydratacji"
metadata: 
  node_type: memory
  type: project
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-09-07T13:38:48.751Z
---

`isAuthenticatedGuard` czyta `session.isAuthenticated()`, a `Session` żyje wyłącznie
w pamięci karty. Ciasteczko odnawiające ma `Path=/api/auth`, więc **do żądania dokumentu
nie dociera**. Na serwerze odpowiedź brzmi więc zawsze „niezalogowany".

**Zmierzone (2026-09-07):** `curl -L http://localhost:4200/panel/biznes` zwracał stronę
logowania (`<title>Logowanie</title>`), podczas gdy `POST /api/auth/refresh` z tego samego
ciasteczka odpowiadał `200` z kompletem ról. Czyli każde wejście z zakładki albo `F5`
wyrzucało człowieka z ważną sesją.

**Why:** to nie jest błąd strażnika, tylko skutek architektury sesji, którą opisuje
`AT-UWIERZYTELNIANIE-I-SESJA`. `DEC-PIERWSZY-RENDER-POWLOKI` rozstrzyga to w drugą stronę:
serwer ma wysłać **ramę powłoki z zarysem menu**, identyczną dla każdego. Przy przekierowaniu
w SSR kryteria akceptacji PBI #1411 o zarysie są nieosiągalne.

**How to apply:** strażnik przepuszcza na serwerze (`isPlatformServer`), a rozstrzygnięcie
zapada w przeglądarce. **I tu jest pułapka: Angular NIE powtarza strażników dla trasy
odtworzonej z renderu serwerowego.** Sam przepust zostawia gościa na `/panel/...` z pustą
powłoką — sprawdzone, zostawał. Domknięcie musi więc siedzieć w `LoggedLayout`, w
`afterNextRender` (biegnie tylko w przeglądarce, więc nie wymaga sprawdzania platformy
i nie łamie `sonarjs/no-async-constructor`): brak sesji → `navigateByUrl('/logowanie')`.
Sprawdzenie jest tam wiarygodne, bo `provideAppInitializer` robi ciche odnowienie
**przed** bootstrapem.

Konsekwencja przyjęta świadomie: gość wchodzący prosto pod adres powłoki zobaczy krótkie
mignięcie ramy z zarysem. To ta sama klasa kompromisu co mignięcie jasnego motywu
z `WP-WYBOR-MOTYWU`.

Pokrewne: [[zebrani-konto-dziala-bez-potwierdzenia-adresu]],
[[ng-serve-hmr-stary-styl-w-browser-check]]
