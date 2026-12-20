---
name: spark-nie-zbuduje-dotnet-w-wsl
description: "Spark nie ma SDK.NET w WSL, ale od 2026-09-28 zmierzone: przez cmd.exe (interop, -Access write) buduje .slnx i puszcza testy SQL — walidację i tak powtarzam sam"
metadata: 
  node_type: memory
  type: project
  originSessionId: 711b06c0-9692-46ba-872b-0cc29df44d2e
  modified: 2026-12-20T17:44:15.891Z
---

**Notatka dotyczy hosta WSL (`-MuseHost wsl`).** Na hoście `windows` (od 2026-11-01) dotnet działa natywnie.

Spark (`muse`) na hoście WSL działa w Ubuntu, gdzie **nie ma systemowego SDK.NET**. Przy
zadaniu backendowym w `ZebraniBE` zgłosił „implementacja kompletna, zweryfikowana
statycznie — przeczytałem każdy plik", po czym `dotnet build` na Windowsie dał
**cztery błędy**. W drugim przebiegu doinstalował sobie SDK do `/tmp/dotnet`, ale
`dotnet build ZebraniBE.slnx` i tak padał tam z pustą diagnostyką (defekt obsługi
formatu `.slnx` w tamtym SDK) — musiał budować per projekt. Na Windowsie `.slnx`
działa bez zarzutu.

Zgłosił też „7 błędów CA1861 było w repo wcześniej". Nieprawda: `git stash` plus
build na czystym `HEAD` dał zero błędów. Wprowadził je jego własny pierwszy
przebieg (asercje z literałami tablic), a naprawił w drugim — diagnoza fałszywa,
poprawka słuszna.

**Why:** CI (`.github/workflows/ci.yml` w ZebraniBE) buduje na każdy push, więc
`main` z definicji jest zielony — każde „to było zepsute wcześniej" da się obalić
jednym `git stash` + `dotnet build`. Raport workera opisuje jego intencję, nie
stan repozytorium.

**How to apply:** w briefie backendowym dla Sparka pisz wprost: „jeśli nie masz
SDK, **napisz to w pierwszym zdaniu raportu**, zamiast pisać »zweryfikowane
statycznie«". Build i testy uruchamiam sam, na Windowsie, na `.slnx`. Zanim uwierzę
w „pre-existing", robię pomiar różnicowy na `HEAD` — ten sam odruch co przy
[[ng-serve-hmr-stary-styl-w-browser-check]].

**Aktualizacja 2026-09-28 — dotnet z Windows przez interop DZIAŁA.** Przy
`-Access write` (piaskownica wyłączona) Spark w BE-3b-A (PBI #1762) sam zbudował
i przetestował ZebraniBE poleceniami z briefu:
`cmd.exe /c "cd /d D:\projects\DTCode\ZebraniBE && dotnet build ZebraniBE.slnx -c Release -v q -nologo"`
i `cmd.exe /c "cd /d … && set ZEBRANI_TEST_SQLSERVER=Server=.\SQLEXPRESS;Integrated Security=true;TrustServerCertificate=true&& dotnet test ZebraniBE.slnx -c Release --no-build -v q -nologo"`
— build 0/0, pełny test 3378/3378, 0 pominiętych (Integrated Security działa, bo
proces jest windowsowy). Mój build i test po nim dały to samo. Brief BE dla Sparka
może więc zawierać pętlę build/test (jeden budujący BE naraz, `-c Release`); zdanie
„jeśli dotnet nie działa po dwóch próbach — napisz to w raporcie” zostaje.

**Pułapka własna:** po `git stash pop` binaria w `bin/` pochodzą z builda baseline.
Uruchomienie serwera z `--no-build` daje wtedy stary kontrakt API i stare zasoby
wkompilowane w DLL (skrypty SQL!) — objawia się jako „brak nowych pól w odpowiedzi"
i „konto demo nie istnieje". Po każdym `stash pop` przebuduj przed uruchomieniem.

Pokrewne: [[wykonawca-moze-zlecic-zadanie-dalej]],
[[brief-premisy-o-cudzych-dokumentach-sprawdzaj-w-pliku]]
