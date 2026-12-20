---
name: zebrani-be-analizatory-ograniczaja-ksztalt-dto
description: "ZebraniBE ma TreatWarningsAsErrors z SonarAnalyzer — S107 (7 parametrów) i S1200 (30 zależności) rozstrzygają kształt DTO, więc sprawdzam je przed napisaniem kontraktu"
metadata: 
  node_type: memory
  type: project
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-09-07T11:29:48.116Z
---

`ZebraniBE/Directory.Build.props` ustawia `TreatWarningsAsErrors=true` razem
z SonarAnalyzer.CSharp (wersja przypięta) i `AnalysisMode=Recommended`. **Każde**
ostrzeżenie analizatora wywala build. To świadoma decyzja właściciela, surowsza niż
w UstawoŻercy, i nie wolno jej obchodzić `#pragma`, `SuppressMessage` ani edycją
`.editorconfig`.

Reguły, które realnie ograniczają projektowanie kontraktów:

- **S107** — konstruktor ma najwyżej **7 parametrów**.
- **S1200** — klasa zależy od najwyżej **30 typów**.
- **CA1861** — literał tablicy przekazany jako argument; w testach wychodzi jako
  błąd, więc wspólne tablice idą do `private static readonly`.
- **S4144** — dwie metody o **identycznym ciele**. Uderza w TESTACH: dwa `[Theory]`
  róžniące się wyłącznie zestawem `[InlineData]`, z tą samą asercją w środku, wywalają
  build (zmierzone 2026-09-22 na `SmsConfigurationTests`). Nie scalaj ich wtedy w jeden
  test — **róžnicuj asercją na treść komunikatu**: kažcy test dowodzi wtedy, że zapaliła
  się WŁAŚCIWA gałąź bramki, a nie że polecił jakikolwiek wyjątek. Analizator wymusza
  tu mocniejszy test, nie obejście.

**Why:** Spark i Codex tych limitów nie znają i **nie zbudują**, więc każdy z nich
oddaje kod łamiący analizator bez jednego ostrzeżenia w swoim raporcie — wychodzi to
dopiero przy `dotnet build` u architekta. Wcześniej: zaprojektowałem `AuthResponse` jako płaskie osiem pól (token, nazwa
i sześć pól kontekstu powłoki) i to złamało S107 — build padł. Dołożenie kontekstu
do `AccountRegistrar` przepchnęło go przez S1200 na 33 zależności. Obu dało się
uniknąć, sprawdzając limity **przed** napisaniem specyfikacji, a nie po raporcie
wykonawcy.

**How to apply:** projektując DTO albo serwis w `ZebraniBE`, licz parametry
konstruktora (≤7) i zależności klasy (≤30). Powyżej progu **zagnieżdżaj zamiast
spłaszczać** i wynoś odczyty do wstrzykiwanego serwisu — to i tak zwykle lepszy
kształt. Nie obchodź S107 właściwościami `init` zamiast konstruktora; to gra
z regułą, nie rozwiązanie. Rozwiązanie z 2026-09-07: `AuthResponse` = 3 pola,
kontekst pod kluczem `shell` jako `ShellContextResponse` (6 pól), a składanie
kontekstu w `IShellContextProvider`.

Pokrewne: [[spark-nie-zbuduje-dotnet-w-wsl]]
