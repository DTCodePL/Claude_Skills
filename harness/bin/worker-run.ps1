# PowerShell 7.5+ jest WYMAGANY: skrypt uzywa 'ConvertFrom-Json -DateKind'
# (dostepne od PowerShell 7.5; wczesniej w Invoke-MuseUsage i odczycie
# gemini-konta.json). Dodatkowo to samo wywolanie Codexa konczy sie pod
# Windows PowerShell 5.1 bledem 'stdin is not a terminal' (zmierzone
# 2026-09-09). Prog na 7.5 daje czytelny komunikat zamiast mylacej awarii.
#requires -Version 7.5
<#
.SYNOPSIS
    Wrapper do uruchamiania zewnetrznych workerow AI (Spark/muse w WSL albo natywnie
    na Windows - patrz -MuseHost, Codex natywnie,
    Gemini przez Antigravity CLI "agy" natywnie) z zapisem stanu przebiegu dla panelu
    VS Code "Worker Board".

.OPIS
    Uruchamia worker jako proces potomny, strumieniuje jego stdout/stderr rownoczesnie
    na konsole i do pliku logu, oraz utrzymuje rekord JSON w
    %USERPROFILE%\.claude\worker-status\<id>.json przez caly czas trwania przebiegu.
    Kontrakt pliku stanu jest sztywny - czyta go panel VS Code, wiec KAZDE pole
    (nazwy, typy, wartosci status) musi zostac zachowane dokladnie tak, jak opisano
    w specyfikacji zadania.

    Rekord stanu niesie takze 'workerSessionId' - id sesji/watku po stronie silnika
    (dla Sparka: GUID wygenerowany tu i przekazany przez '--session-id'; dla Codexa:
    wyciagniety z bannera 'session id:' na stderr; dla Gemini: 'conversation_id'
    z ostatniego zdarzenia 'result' w logu NDJSON, z zapasem na pierwsze 'init' -
    proba przerwana przez 503 emituje wlasny 'init') - to po nim token-report.py
    dopasowuje zuzycie tokenow z dysku do konkretnego przebiegu.

    Parametr -Mode wybiera podtryb Codexa:
      - 'exec'   (domyslny) - dzisiejsze zachowanie, brief z -BriefFile jest wymagany
                 i trafia do dziecka przez stdin.
      - 'review' - "codex exec review" (przeglad kodu repozytorium). -BriefFile jest
                 wtedy OPCJONALNY: jesli podany, jego tresc trafia do "codex exec review"
                 jako niestandardowe instrukcje przegladu (przez stdin, tak jak w 'exec').
                 Jesli pominiety, wrapper dokleja '--uncommitted' - CLI nie ma zadnego
                 domyslnego zakresu i bez jednego z --uncommitted/--base/--commit albo
                 instrukcji przegladu przerywa bledem (zweryfikowane na zywo); zakres
                 mozna nadpisac przez -Passthru (np. '--base main').
                 Tryb 'review' istnieje wylacznie dla -Engine codex. 'engine' w rekordzie
                 stanu zostaje 'codex' takze w tym trybie - fakt, ze to przeglad, widac
                 w polu 'title' (domyslnie "Przeglad kodu (codex review)", gdy -Title
                 nie zostal podany). Dla -Engine spark i -Engine gemini wrapper przerywa
                 przed startem - 'review' nie istnieje poza Codexem.

    Parametr -Access wybiera tryb uprawnien workera:
      - 'read'  - worker moze wylacznie czytac. gemini: argumenty agy bez zmian (nie
                  dopisujemy '--dangerously-skip-permissions', wiec obowiazuje
                  'permissions.allow' z settings.json - odrzucone narzedzie zeruje ture).
                  spark: do 'muse exec' dopisywane sa '--disable-write --disable-shell'.
                  codex '-Mode exec': '-s read-only' zamiast 'workspace-write'. codex
                  '-Mode review' jest ZAWSZE 'read' - '-Mode review' wymusza to
                  niezaleznie od tego, co podano w -Access (przeglad i tak nic nie zapisuje).
      - 'write' - worker moze zapisywac. gemini: dopisywane jest
                  '--dangerously-skip-permissions'. spark: dopisywane jest
                  '--disable-sandbox' (piaskownica muse blokuje interop WSL->Windows,
                  czyli Node z Windows i MCP stdio przez cmd.exe). codex '-Mode exec':
                  'workspace-write' (dzisiejsze zachowanie).
      Brak -Access rozstrzyga sie PO silniku: gemini -> 'read', spark -> 'write',
      codex -> 'write' (poza '-Mode review', gdzie zawsze 'read'). Procesowi potomnemu
      (tylko jemu, nie globalnie w sesji) ustawiana jest zmienna WORKER_RUN_ACCESS.
      Blokada obejscia: jesli efektywny -Access to 'read', a -Passthru zawiera
      '--dangerously-skip-permissions', '--yolo', '--disable-sandbox' albo (dla codex)
      'danger-full-access', wrapper przerywa PRZED startem (Write-Error, exit 1) -
      -Passthru nie moze po cichu podniesc trybu tylko do odczytu do zapisu.

    -Engine gemini uruchamia 'agy' w trybie bez interfejsu (stream-json na stdin/stdout).
    Model domyslny 'gemini-helium-low' (jest na obu kontach) - efort jest zakodowany w sufiksie nazwy
    modelu ('-low'/'-medium'/'-high'/'-xhigh'); modele bez sufiksu (np. 'claude-sonnet-4-6')
    przyjmuja opcjonalny -Effort (low/medium/high), ktory idzie do CLI jako '--effort'.
    -TimeoutMinutes (domyslnie 30) steruje '--print-timeout <N>m'. Po przejsciowym
    HTTP 503 ("Eligibility check failed") z num_turns=0 wrapper ponawia przebieg do
    3 prob lacznie (20 s, potem 40 s odstepu), zachowujac jeden rekord stanu i jeden log.
    Lokalizacja binarki: zmienna WORKER_RUN_AGY_EXE (hak testowy - pozwala podstawic
    wlasny .ps1 do testow bez zuzywania limitu Google AI Pro; jesli wskazuje plik .ps1,
    wrapper uruchamia go przez 'pwsh -NoProfile -File'), w przeciwnym razie
    %LOCALAPPDATA%\agy\bin\agy.exe, a jako ostatnia deska ratunku - 'agy' z PATH.

    -MuseHost (tylko -Engine spark; domyslnie 'wsl'):
      - 'wsl'     - dotychczasowe zachowanie: wsl.exe -d Ubuntu -- bash -lc 'muse exec ...',
                    sciezki tlumaczone na /mnt/<dysk>/...
      - 'windows' - natywna binarka muse z %LOCALAPPDATA%\Programs\muse\ (muse-bin-<wersja>.exe,
                    wersja z .muse-version), uruchamiana BEZPOSREDNIO (nie przez muse.cmd, wiec
                    PID w rekordzie to PID muse - przycisk "Zabij" w panelu go zabija), sciezki
                    Windows, argumenty tylko przez ArgumentList. Obowiazkowo z
                    '--no-foreign-personal-context' (flaga idzie tez do galezi 'wsl').
      Rekord stanu niesie pole 'museHost' ('windows'/'wsl' dla sparka, null dla innych).

    -GeminiHost (tylko -Engine gemini; domyslnie zalezy od -Access: 'wsl' dla
      odczytu, 'windows' dla zapisu):
      - 'windows' - natywna binarka agy (konto Google A), odczyt i zapis
                    (zapis przez -Access write). Odczyt na koncie A wymaga
                    -GeminiPowod "<powod>" (min. 10 znakow po Trim).
      - 'wsl'     - drugie konto Google AI Pro (konto B) w WSL:
                    wsl.exe -d Ubuntu -u gemini2 --cd <repo> -e
                    /home/gemini2/.local/bin/agy ..., WYLACZNIE do odczytu
                    (-Access write i '--dangerously-skip-permissions' w -Passthru
                    sa odrzucane przed startem), repo tylko D:\projects\DTCode.
                    Sciezki Windows D:\projects\DTCode\... w briefie wrapper
                    tlumaczy na /mnt/d/projects/DTCode/... w tekscie wysylanym
                    do agy (plik briefu bez zmian; bloki ogrodzone bez zmian;
                    sciezka ze spacja musi byc w backtickach, inaczej odmowa).
                    Hak testowy WORKER_RUN_GEMINI_WSL_EXE podmienia wsl.exe tak
                    samo, jak WORKER_RUN_AGY_EXE podmienia agy (plik .ps1 idzie
                    przez 'pwsh -NoProfile -File').
      Modele tylko na koncie A (prefiksy w $GeminiOnlyAModelPrefixes, np.
      'gemini-4-carbon-...'): domyslnie konto A takze dla odczytu, odczyt na A bez
      -GeminiPowod, a jawny -GeminiHost wsl z takim modelem jest
      odrzucany przed startem. Gemini Helium i Gemini 4 Hydrogen sa na A i B, wiec ich
      odczyt idzie domyslnie na B; Gemini 4 Neon jest tylko na A.
      Rekord stanu niesie pole 'geminiHost' ('windows'/'wsl' dla gemini, null dla innych),
      'geminiPowod' (uzasadnienie odczytu na koncie A albo null) i
      'geminiPathsTranslated' (liczba przetlumaczonych sciezek dla konta B albo null).
      Stan blokad 429: %USERPROFILE%\.claude\limity\gemini-konta.json (blokada
      odmawia przed startem; wrapper nigdy sam nie przelacza konta).

    Limit przebiegow Wondera (tylko -Engine spark z modelem zawierajacym 'wonder'):
      worker-wonder-cap.ps1 liczy rekordy spark-*.json z modelem Wonder (kazdy status) - limit
      10 w tygodniu (od pon. 00:00 UTC) i 3 w dniu (czas lokalny). Po przekroczeniu wrapper
      przerywa (exit 1), chyba ze podano -WonderPowod "<powod>" (min. 10 znakow po Trim) -
      wtedy ostrzega i startuje; powod trafia do pola 'wonderPowod' rekordu. Przed przebiegiem
      Wondera wrapper zapisuje tez odpowiedz 'muse usage --json' w polu 'museUsage' (limit
      20 s, blad nigdy nie przerywa przebiegu).

    -DryRun: wykonuje wszystkie walidacje i kontrole limitu Wondera, sklada polecenie,
      wypisuje FileName, kazdy argument w osobnej linii oraz nazwy dodanych zmiennych
      srodowiskowych z dlugoscia wartosci (nigdy wartosci), po czym konczy exit 0 - bez startu
      procesu, bez rekordu stanu, bez logu i bez 'muse usage'. Dziala dla wszystkich silnikow.

    -Console (domyslnie 'summary'): 'summary' pokazuje na konsoli tylko linie
      diagnostyczne wrappera, raport koncowy i zmiany w repo (pelny strumien
      workera trafia wylacznie do pliku logu); 'full' strumieniuje caly output
      workera na konsole jak dotychczas (tryb zgodnosci wstecz, bez raportu).

.PRZYKLADY
    .\worker-run.ps1 -Engine spark -Title "Refaktor tokenow" `
        -BriefFile C:\tmp\brief.md -Repo D:\projects\MyApp

    .\worker-run.ps1 -Engine spark -MuseHost windows -Title "Test natywny" `
        -BriefFile C:\tmp\brief.md -Repo D:\projects\MyApp -Model muse-spark-1.3-contributor `
        -Effort high -Access read -DryRun

    .\worker-run.ps1 -Engine spark -Title "Recenzja plikow niezmiennika" `
        -BriefFile C:\tmp\brief.md -Repo D:\projects\MyApp `
        -Model muse-wonder-full-1.0-contributor -Effort max -Access read `
        -WonderPowod "recenzja plikow niezmiennika high-stakes, limit wyczerpany"

    .\worker-run.ps1 -Engine codex -Title "Test wrappera" `
        -BriefFile C:\tmp\brief.md -Repo D:\projects\MyApp `
        -Model gpt-6-luna -Effort xhigh

    .\worker-run.ps1 -Engine codex -Mode review -Repo D:\projects\MyApp `
        -Model gpt-6.2-sol -Effort high

    .\worker-run.ps1 -Engine gemini -Title "Research" -BriefFile C:\tmp\brief.md `
        -Repo D:\projects\MyApp -Model gemini-4-neon-medium

    .\worker-run.ps1 -Engine gemini -GeminiHost wsl -Title "Recenzja" -BriefFile C:\tmp\brief.md `
        -Repo D:\projects\DTCode\ZebraniFE -Access read
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('spark', 'codex', 'gemini')]
    [string]$Engine,

    # Mandatory tylko dla trybu 'exec' - sprawdzane recznie nizej, bo mandatoriness
    # zalezy tu od wartosci -Mode, a nie da sie tego wyrazic samym atrybutem.
    [string]$Title,

    # Mandatory tylko dla trybu 'exec'. W trybie 'review' jest opcjonalny - patrz
    # opis -Mode w .OPIS powyzej.
    [string]$BriefFile,

    [Parameter(Mandatory)]
    [string]$Repo,

    [string]$Model,

    [string]$Effort,

    # Bez wartosci domyslnej tutaj celowo - rozstrzygana nizej PO $Engine (i $Mode dla
    # codex 'review'). Patrz opis -Access w .OPIS powyzej.
    [ValidateSet('read', 'write')]
    [string]$Access,

    [string[]]$Passthru,

    # Tylko dla -Engine codex -Mode exec -Access write. 'workspace-write' (domyslne) =
    # dotychczasowa piaskownica. 'danger-full-access' = bez piaskownicy (2026-10-20:
    # piaskownica odmawiala zapisu dwoch plikow dokumentacji - Access denied - mimo
    # identycznych ACL jak pliki zapisane; uzywac swiadomie, np. dla briefow samej
    # dokumentacji). Przy -Access read / -Mode review ignorowane (zawsze read-only).
    [ValidateSet('workspace-write', 'danger-full-access')]
    [string]$CodexSandbox = 'workspace-write',

    # 'exec' (domyslne) = dzisiejsze zachowanie bez zadnej zmiany.
    # 'review' = "codex exec review" - dostepne wylacznie dla -Engine codex.
    [ValidateSet('exec', 'review')]
    [string]$Mode = 'exec',

    # Tylko dla -Engine gemini: '--print-timeout <N>m' dla agy. Bez tego zawieszony
    # agent potrafi krazyc ponad 10 min (zmierzone przez architekta 2026-09-23).
    [int]$TimeoutMinutes = 30,

    # Tylko dla -Engine spark. 'wsl' (domyslne) = muse w WSL przez wsl.exe, sciezki
    # tlumaczone na /mnt/...; 'windows' = natywna binarka muse z
    # %LOCALAPPDATA%\Programs\muse\ uruchamiana bezposrednio, sciezki Windows. Dla
    # innych silnikow ignorowany. Domyslna wartosc przelacza architekt po sondzie.
    [ValidateSet('wsl', 'windows')]
    [string]$MuseHost = 'wsl',

    # Tylko dla -Engine gemini. Bez wartosci domyslnej - gdy nie podano jawnie,
    # rozstrzyga sie po -Access: 'wsl' dla odczytu, 'windows' dla zapisu, ale
    # model tylko na koncie A (prefiksy w $GeminiOnlyAModelPrefixes) idzie
    # domyslnie na 'windows' takze dla odczytu.
    # 'windows' = natywna binarka agy (konto Google A), odczyt i zapis;
    # 'wsl' = drugie konto Google AI Pro (konto B) w WSL
    # (wsl.exe -d Ubuntu -u gemini2), wylacznie do odczytu, repo tylko
    # D:\projects\DTCode, sciezki Windows w briefie tlumaczone na /mnt/d/....
    # Dla innych silnikow ignorowany (ostrzezenie).
    [ValidateSet('windows', 'wsl')]
    [string]$GeminiHost,

    # Tylko dla -Engine spark z modelem Wonder. Uzasadnienie przekroczenia limitu
    # przebiegow Wondera (min. 10 znakow po Trim); zapisywane w rekordzie stanu
    # (pole 'wonderPowod').
    # Przy modelu nie-Wonder i innym silniku ignorowany (ostrzezenie).
    [string]$WonderPowod,

    # Tylko dla -Engine gemini z -Access read i -GeminiHost windows (odczyt na
    # koncie A). Uzasadnienie (min. 10 znakow po Trim); zapisywane w rekordzie
    # stanu (pole 'geminiPowod'). Przy innym silniku albo przy gemini z zapisem
    # lub kontem wsl ignorowany (ostrzezenie).
    [string]$GeminiPowod,

    # 'summary' (domyslne) = na konsole tylko linie diagnostyczne wrappera,
    # raport koncowy i zmiany w repo; pelny strumien workera idzie wylacznie
    # do logu. 'full' = kazda linia workera na konsole jak dotychczas
    # (zgodnosc wstecz, bez raportu koncowego).
    [ValidateSet('summary', 'full')]
    [string]$Console = 'summary',

    # Suchy przebieg: walidacje + kontrola limitu Wondera + zlozenie polecenia,
    # wypisanie go i exit 0. Bez startu procesu, rekordu stanu, logu i 'muse usage'.
    [switch]$DryRun
)

Set-StrictMode -Version Latest

# Limit przebiegow Wondera (funkcje Get-WonderRunCount / Test-WonderCap, stale
# $WonderWeekLimit / $WonderDayLimit) - osobny plik, zeby dalo sie go testowac bez
# uruchamiania wrappera.
. (Join-Path $PSScriptRoot 'worker-wonder-cap.ps1')

# Zwiezla konsola (funkcje Get-RepoSnapshot / Compare-RepoSnapshot /
# Format-WorkerConsoleSummary / Write-WorkerConsoleSummary) - osobny plik
# z tego samego powodu.
. (Join-Path $PSScriptRoot 'worker-console.ps1')

# --- Funkcja: translacja sciezki Windows -> WSL --------------------------------
# "D:\projects\MyApp" -> "/mnt/d/projects/MyApp"
# Wolana WYLACZNIE w galezi -MuseHost wsl: natywny muse na Windows dostaje sciezki
# Windows bez tlumaczenia.
function ConvertTo-WslPath {
    param(
        [Parameter(Mandatory)]
        [string]$WindowsPath
    )

    $full = [System.IO.Path]::GetFullPath($WindowsPath)
    if ($full -notmatch '^[A-Za-z]:\\') {
        throw "Sciezka '$WindowsPath' nie jest bezwzgledna sciezka Windows (oczekiwano np. 'C:\...')."
    }

    $driveLetter = $full.Substring(0, 1).ToLowerInvariant()
    $rest = $full.Substring(2) -replace '\\', '/'
    return "/mnt/$driveLetter$rest"
}

# --- Funkcja: tlumaczenie sciezek Windows w briefie dla konta WSL (B) --------
# Brief zawsze moze niesc sciezki Windows; dla -GeminiHost wsl
# wrapper tlumaczy je w TEKSCIE wysylanym do agy (plik briefu na dysku bez zmian). Zwraca obiekt
# o polach Text (przetlumaczony tekst), Count (liczba przetlumaczonych sciezek)
# i AmbiguousLine (numer pierwszej linii, w ktorej za przetlumaczona sciezka
# stoi ciag dalszy z '\' niebedacy osobna sciezka bezwzgledna, albo null).
# Bloki ogrodzone (``` albo ~~~ po maks. 3 spacjach) przechodza bez zmian.
# Prefiks: litera d (niepoprzedzona litera/cyfra), dwukropek, ukosniki,
# projects, ukosniki, dtcode, a po nim separator, koniec tekstu, kropka
# nienastepowana litera/cyfra/_/- (zostaje za sciezka) albo inny znak spoza
# liter, cyfr i _- (wiec DTCode2, DTCode.bak i old:\projects\dtcode nie sa
# tlumaczone). Prefiks zawsze staje sie dokladnie /mnt/d/projects/DTCode,
# reszta zachowuje wielkosc liter, a kazdy ciag ukosnikow staje sie jednym /.
# Tlumaczenie tekstu poza spanami robi pomocnicza ConvertTo-GeminiWslSegment
# (jedno miejsce, wolana przed kazdym spanem i po ostatnim).
function ConvertTo-GeminiWslSegment {
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Segment,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Line,

        [int]$SegmentOffset,

        [Parameter(Mandatory)]
        [string]$PrefixPattern,

        [Parameter(Mandatory)]
        [string]$WslCanonical
    )

    # Zwraca Text (przetlumaczony segment), Count (liczba podmian) i Ambiguous
    # (czy za ktoryms tokenem wykryto ciag dalszy). Niejednoznacznosc liczy
    # sie na reszcie LINII za tokenem: po usunieciu spanow inline-code (`…`)
    # dzieli ja na slowa, a slowo z '\' niezaczynajace sie od '[A-Za-z]:[\\/]'
    # (osobna sciezka bezwzgledna to nie ciag dalszy) oznacza niejednoznacznosc.
    $segOut = ''
    $segPos = 0
    $segCount = 0
    $segAmbiguous = $false
    $prefixMatches = [regex]::Matches($Segment, $PrefixPattern)
    foreach ($pm in $prefixMatches) {
        if ($pm.Index -lt $segPos) { continue }
        $tokEnd = $Segment.Length
        for ($ci = $pm.Index; $ci -lt $Segment.Length; $ci++) {
            if ([char]::IsWhiteSpace($Segment, $ci)) { $tokEnd = $ci; break }
            $chStr = $Segment.Substring($ci, 1)
            if ($chStr -eq '`') { $tokEnd = $ci; break }
            if ($chStr -eq '"') { $tokEnd = $ci; break }
            if ($chStr -eq "'") { $tokEnd = $ci; break }
            if ($chStr -eq '<') { $tokEnd = $ci; break }
            if ($chStr -eq '>') { $tokEnd = $ci; break }
            if ($chStr -eq '|') { $tokEnd = $ci; break }
            if ($chStr -eq ')') { $tokEnd = $ci; break }
            if ($chStr -eq ']') { $tokEnd = $ci; break }
        }
        $token = $Segment.Substring($pm.Index, $tokEnd - $pm.Index)
        $pathEnd = $token.Length
        while ($pathEnd -gt 0) {
            $lastCh = $token.Substring($pathEnd - 1, 1)
            if ($lastCh -eq ',' -or $lastCh -eq '.' -or $lastCh -eq ';' -or $lastCh -eq ':') {
                $pathEnd--
            }
            else {
                break
            }
        }
        if ($pathEnd -lt $pm.Length) { continue }
        $path = $token.Substring(0, $pathEnd)
        $suffix = $token.Substring($pathEnd)
        $rest = $path.Substring($pm.Length)
        $restTranslated = [regex]::Replace($rest, '[\\/]+', '/')
        $translated = $WslCanonical + $restTranslated
        $segOut += $Segment.Substring($segPos, $pm.Index - $segPos)
        $segOut += $translated
        $segOut += $suffix
        $segPos = $tokEnd
        $segCount++
        $fullEnd = $SegmentOffset + $tokEnd
        if (-not $segAmbiguous -and $fullEnd -lt $Line.Length) {
            $restLine = $Line.Substring($fullEnd)
            $restNoSpans = [regex]::Replace($restLine, '`[^`\r\n]*`', '')
            foreach ($word in ($restNoSpans -split '\s+')) {
                if ($word.Contains('\') -and $word -notmatch '^["''(\[<]*[A-Za-z]:[\\/]') {
                    $segAmbiguous = $true
                    break
                }
            }
        }
    }
    $segOut += $Segment.Substring($segPos)
    return [pscustomobject]@{ Text = $segOut; Count = $segCount; Ambiguous = $segAmbiguous }
}
function ConvertTo-GeminiWslBriefText {
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$BriefText
    )

    $wslPrefixPattern = '(?i)(?<![A-Za-z0-9])d:[\\/]+projects[\\/]+dtcode(?![A-Za-z0-9_-])(?!\.[A-Za-z0-9_-])'
    $wslCanonical = '/mnt/d/projects/DTCode'

    if ([string]::IsNullOrEmpty($BriefText)) {
        return [pscustomobject]@{ Text = $BriefText; Count = 0; AmbiguousLine = $null }
    }

    $splitLines = $BriefText -split '\r?\n'
    $outLines = [System.Collections.Generic.List[string]]::new()
    $totalCount = 0
    $ambiguousLine = $null
    $inFence = $false
    $fenceChar = ''

    for ($lineIndex = 0; $lineIndex -lt $splitLines.Count; $lineIndex++) {
        $line = $splitLines[$lineIndex]
        $lineNo = $lineIndex + 1

        if (-not $inFence) {
            if ($line -match '^ {0,3}(```|~~~)') {
                $inFence = $true
                $fenceChar = $Matches[1].Substring(0, 1)
                $outLines.Add($line)
                continue
            }
        }
        else {
            $closing = $false
            if ($fenceChar -eq '`') {
                if ($line -match '^ {0,3}`{3,}') { $closing = $true }
            }
            else {
                if ($line -match '^ {0,3}~{3,}') { $closing = $true }
            }
            if ($closing) {
                $inFence = $false
                $fenceChar = ''
            }
            $outLines.Add($line)
            continue
        }

        $spanMatches = [regex]::Matches($line, '`[^`\r\n]*`')
        $newLine = ''
        $pos = 0
        foreach ($spanMatch in $spanMatches) {
            $segLen = $spanMatch.Index - $pos
            if ($segLen -gt 0) {
                $segResult = ConvertTo-GeminiWslSegment -Segment $line.Substring($pos, $segLen) -Line $line -SegmentOffset $pos -PrefixPattern $wslPrefixPattern -WslCanonical $wslCanonical
                $newLine += $segResult.Text
                $totalCount += $segResult.Count
                if ($segResult.Ambiguous -and $null -eq $ambiguousLine) {
                    $ambiguousLine = $lineNo
                }
            }
            $span = $spanMatch.Value
            $spanContent = $span.Substring(1, $span.Length - 2)
            $spanPrefix = [regex]::Match($spanContent, '^' + $wslPrefixPattern)
            if ($spanPrefix.Success) {
                $spanRest = $spanContent.Substring($spanPrefix.Length)
                $spanRestTranslated = [regex]::Replace($spanRest, '[\\/]+', '/')
                $newLine += '`' + $wslCanonical + $spanRestTranslated + '`'
                $totalCount++
            }
            else {
                $newLine += $span
            }
            $pos = $spanMatch.Index + $spanMatch.Length
        }
        if ($pos -lt $line.Length) {
            $segResult = ConvertTo-GeminiWslSegment -Segment $line.Substring($pos) -Line $line -SegmentOffset $pos -PrefixPattern $wslPrefixPattern -WslCanonical $wslCanonical
            $newLine += $segResult.Text
            $totalCount += $segResult.Count
            if ($segResult.Ambiguous -and $null -eq $ambiguousLine) {
                $ambiguousLine = $lineNo
            }
        }
        $outLines.Add($newLine)
    }

    $joined = $outLines -join "`n"
    return [pscustomobject]@{ Text = $joined; Count = $totalCount; AmbiguousLine = $ambiguousLine }
}

# --- Funkcja: atomowy zapis rekordu stanu --------------------------------------
# Pisze do <id>.json.tmp, dopiero potem Move-Item -Force na <id>.json, zeby panel
# (odpytujacy katalog co 5 s) nigdy nie zobaczyl czesciowo zapisanego pliku.
function Write-WorkerState {
    param(
        [Parameter(Mandatory)]
        [string]$StatePath,

        [Parameter(Mandatory)]
        $StateObject
    )

    $tmpPath = "$StatePath.tmp"
    # Depth 12: pole 'museUsage' niesie w calosci obiekt odpowiedzi 'muse usage --json'
    # o nieznanym ksztalcie (przy glebokosci 5 zostalby uciety do lancucha znakow).
    $json = $StateObject | ConvertTo-Json -Depth 12
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($tmpPath, $json, $utf8NoBom)
    Move-Item -LiteralPath $tmpPath -Destination $StatePath -Force
}

# --- Funkcja: zapis jednej sekcji konta w gemini-konta.json ---------------------
# Odczyt-modyfikacja-zapis pod nazwanym muteksem (dwa rownolegle przebiegi
# Gemini zapisuja ten sam plik - kazdy swoja sekcje). $BuildSection dostaje
# istniejaca sekcje (albo $null) i zwraca nowa. Zapis atomowy przez plik
# tymczasowy o unikalnej nazwie; przy bledzie plik tymczasowy jest usuwany,
# a blad tylko ostrzega (nigdy nie wywala wrappera ani nie zmienia statusu).
function Update-GeminiKontaSection {
    param(
        [Parameter(Mandatory)]
        [string]$KontaPath,

        [Parameter(Mandatory)]
        [string]$SectionName,

        [Parameter(Mandatory)]
        [scriptblock]$BuildSection
    )

    $mutex = $null
    $acquired = $false
    try {
        try {
            $mutex = [System.Threading.Mutex]::new($false, 'Global\worker-run-gemini-konta')
            try {
                $acquired = $mutex.WaitOne(10000)
            }
            catch [System.Threading.AbandonedMutexException] {
                $acquired = $true
            }
            if (-not $acquired) {
                Write-Warning 'worker-run: nie uzyskano muteksu gemini-konta.json w 10 s, zapisuje bez muteksu.'
            }
        }
        catch {
            $acquired = $false
            Write-Warning ("worker-run: nie mozna uzyskac muteksu gemini-konta.json, zapisuje bez muteksu: " + $_.Exception.Message)
        }

        $kontaData = $null
        try {
            if (Test-Path -LiteralPath $KontaPath -PathType Leaf) {
                $existingText = [System.IO.File]::ReadAllText($KontaPath)
                if ([string]::IsNullOrWhiteSpace($existingText)) {
                    $kontaData = [pscustomobject]@{ schemaVersion = 1 }
                }
                else {
                    $kontaData = $existingText | ConvertFrom-Json -DateKind String -ErrorAction Stop
                }
            }
            else {
                $kontaData = [pscustomobject]@{ schemaVersion = 1 }
            }
        }
        catch {
            Write-Warning ("worker-run: nieczytelny plik gemini-konta.json, zaczynam od pustego: " + $_.Exception.Message)
            $kontaData = [pscustomobject]@{ schemaVersion = 1 }
        }
        if ($null -eq (Get-JsonProp $kontaData 'schemaVersion')) {
            $kontaData | Add-Member -NotePropertyName 'schemaVersion' -NotePropertyValue 1 -Force
        }
        $existingSection = Get-JsonProp $kontaData $SectionName
        $newSection = & $BuildSection $existingSection
        $kontaData | Add-Member -NotePropertyName $SectionName -NotePropertyValue $newSection -Force

        $tmpKonta = "$KontaPath.tmp-$PID-" + [Guid]::NewGuid().ToString('N').Substring(0, 8)
        try {
            $kontaJson = $kontaData | ConvertTo-Json -Depth 6
            $utf8Konta = [System.Text.UTF8Encoding]::new($false)
            [System.IO.File]::WriteAllText($tmpKonta, $kontaJson, $utf8Konta)
            Move-Item -LiteralPath $tmpKonta -Destination $KontaPath -Force
        }
        catch {
            try {
                if (Test-Path -LiteralPath $tmpKonta) {
                    Remove-Item -LiteralPath $tmpKonta -Force -ErrorAction SilentlyContinue
                }
            }
            catch { }
            throw
        }
    }
    catch {
        Write-Warning ("worker-run: nie zapisano stanu konta Gemini: " + $_.Exception.Message)
    }
    finally {
        if ($acquired -and $null -ne $mutex) {
            try { $mutex.ReleaseMutex() } catch { }
        }
        if ($null -ne $mutex) {
            try { $mutex.Dispose() } catch { }
        }
    }
}

# --- Funkcja: odczyt 'muse usage --json' (tylko przed przebiegiem Wondera) ------
# Ten sam host co przebieg: 'windows' -> natywna binarka (+ MUSE_RELEASE_INFO jak
# w launcherze), 'wsl' -> wsl.exe -d Ubuntu -- bash -lc 'muse usage --json'.
# Limit 20 s (po przekroczeniu proces jest zabijany - to NASZ proces potomny).
# Blad NIGDY nie przerywa wrappera: zwraca obiekt { error = '<krotki opis>' }. Gdy stdout
# parsuje sie jako JSON, zwraca caly obiekt bez interpretacji (ksztalt 'allowance'
# z danymi jest nieznany).
function Invoke-MuseUsage {
    param(
        [Parameter(Mandatory)]
        [string]$HostKind,

        [string]$Binary,

        [string]$ReleaseInfo
    )

    $proc = $null
    try {
        $usi = [System.Diagnostics.ProcessStartInfo]::new()
        $usi.RedirectStandardOutput = $true
        $usi.RedirectStandardError = $true
        $usi.RedirectStandardInput = $true
        $usi.UseShellExecute = $false
        $usi.CreateNoWindow = $true
        $usi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
        $usi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
        if ($HostKind -eq 'windows') {
            $usi.FileName = $Binary
            $usi.ArgumentList.Add('usage')
            $usi.ArgumentList.Add('--json')
            if ($ReleaseInfo) { $usi.EnvironmentVariables['MUSE_RELEASE_INFO'] = $ReleaseInfo }
            else { $usi.EnvironmentVariables.Remove('MUSE_RELEASE_INFO') }
        }
        else {
            $usi.FileName = 'wsl.exe'
            foreach ($a in @('-d', 'Ubuntu', '--', 'bash', '-lc', 'timeout 18 muse usage --json')) { $usi.ArgumentList.Add($a) }
        }

        $proc = [System.Diagnostics.Process]::Start($usi)
        # stdin zamkniety od razu - nic nie czeka na wejscie.
        $proc.StandardInput.Close()
        $outTask = $proc.StandardOutput.ReadToEndAsync()
        $errTask = $proc.StandardError.ReadToEndAsync()
        if (-not $proc.WaitForExit(20000)) {
            try { $proc.Kill($true); $null = $proc.WaitForExit(3000) } catch { }
            return [pscustomobject]@{ error = 'przekroczono limit 20 s' }
        }
        $null = $outTask.Wait(5000)
        $null = $errTask.Wait(5000)
        $stdout = if ($outTask.IsCompleted) { $outTask.Result } else { '' }
        $stderr = if ($errTask.IsCompleted) { $errTask.Result } else { '' }

        $text = $stdout.Trim()
        if ([string]::IsNullOrEmpty($text)) {
            $errShort = $stderr.Trim()
            if ($errShort.Length -gt 120) { $errShort = $errShort.Substring(0, 120) }
            return [pscustomobject]@{ error = "pusty stdout (exit $($proc.ExitCode)) $errShort".Trim() }
        }
        try {
            return ($text | ConvertFrom-Json -DateKind String -ErrorAction Stop)
        }
        catch {
            $short = $text
            if ($short.Length -gt 120) { $short = $short.Substring(0, 120) }
            return [pscustomobject]@{ error = "stdout nie jest JSON-em: $short" }
        }
    }
    catch {
        return [pscustomobject]@{ error = "wyjatek: $($_.Exception.Message)" }
    }
    finally {
        if ($proc) { $proc.Dispose() }
    }
}

# --- Funkcja: bezpieczny (pod Set-StrictMode) odczyt wlasciwosci PSCustomObject -
# StrictMode -Version Latest wywala blad przy odwolaniu do nieistniejacej
# wlasciwosci zwyklego dot-notation (np. $obj.brak). Wyniki ConvertFrom-Json
# dla Gemini maja pola opcjonalne (np. 'result.response' bywa puste/pominiete
# przy bledzie 503) - ta funkcja zwraca $null zamiast rzucac wyjatek.
function Get-JsonProp {
    param(
        $InputObject,

        [Parameter(Mandatory)]
        [string]$Name
    )
    if ($null -eq $InputObject) { return $null }
    $prop = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $prop) { return $null }
    return $prop.Value
}

# --- Funkcja: ostatnie zdarzenie "result" gemini z listy linii logu ------------
# Linie kolejki wyjscia moga miec nasz wlasny prefiks "[stderr] " (nadany przy
# rejestracji ErrorDataReceived) - trzeba go zdjac przed parsowaniem JSON. Zwraca
# ostatnie dopasowanie (kolejne linie "result" nadpisuja poprzednie), albo $null.
function Get-LastGeminiResultEvent {
    param(
        [string[]]$Lines
    )
    $found = $null
    foreach ($rawLine in $Lines) {
        if ([string]::IsNullOrEmpty($rawLine)) { continue }
        $clean = $rawLine -replace '^\[stderr\] ', ''
        if ($clean -notmatch '"event"\s*:\s*"result"') { continue }
        try {
            $parsed = $clean | ConvertFrom-Json -ErrorAction Stop
        }
        catch {
            continue
        }
        if ((Get-JsonProp $parsed 'event') -eq 'result') {
            $found = $parsed
        }
    }
    return $found
}

# --- Walidacja wejscia (PRZED utworzeniem jakiegokolwiek rekordu stanu) --------
if ($Mode -eq 'review' -and $Engine -ne 'codex') {
    Write-Error "worker-run: tryb 'review' istnieje wylacznie dla -Engine codex (Spark i Gemini go nie maja)."
    exit 1
}

if (-not $Title) {
    if ($Mode -eq 'review') {
        $Title = 'Przeglad kodu (codex review)'
    }
    else {
        Write-Error "worker-run: -Title jest wymagany w trybie '$Mode'."
        exit 1
    }
}

if ($Mode -eq 'exec' -and [string]::IsNullOrWhiteSpace($BriefFile)) {
    Write-Error "worker-run: -BriefFile jest wymagany w trybie 'exec'."
    exit 1
}
if ($BriefFile -and -not (Test-Path -LiteralPath $BriefFile -PathType Leaf)) {
    Write-Error "worker-run: plik briefu nie istnieje: $BriefFile"
    exit 1
}
if (-not (Test-Path -LiteralPath $Repo -PathType Container)) {
    Write-Error "worker-run: katalog repo nie istnieje: $Repo"
    exit 1
}

# --- Rozstrzygniecie -Access ----------------------------------------------------
# Brak -Access rozstrzyga sie po silniku: gemini domyslnie 'read' (zachowanie
# dzisiejsze - bez '--dangerously-skip-permissions'), spark i codex domyslnie 'write'
# (dzisiejsze zachowanie obu). 'codex -Mode review' jest ZAWSZE 'read', niezaleznie od
# tego, co podano w -Access - przeglad i tak nic nie zapisuje (patrz galaz 'review'
# nizej, ktora juz dzis twardo uzywa '-s read-only').
if (-not $Access) {
    $Access = switch ($Engine) {
        'gemini' { 'read' }
        'spark' { 'write' }
        'codex' { 'write' }
    }
}
if ($Engine -eq 'codex' -and $Mode -eq 'review') {
    $Access = 'read'
}

# Modele, ktore ma tylko konto Gemini A (konto B ich nie ma) - po
# prefiksie nazwy. Przy nowym modelu tylko-A dopisz prefiks tutaj.
# Gemini Helium i Gemini 4 Hydrogen celowo nie sa na liscie: ma je takze konto B,
# wiec ich odczyt idzie domyslnie na B.
$GeminiOnlyAModelPrefixes = @('gemini-4-neon-', 'gemini-4-carbon-', 'gemini-pro-orchestrator', 'claude-opus-5-5-', 'claude-sonnet-5-5-')

# Domyslny model Gemini musi byc znany PRZED wyborem konta, bo model tylko-A
# wybiera konto A takze dla odczytu - stad tutaj, a nie w sekcji domyslnych
# modeli nizej.
if ($Engine -eq 'gemini' -and -not $Model) { $Model = 'gemini-helium-low' }

$isGeminiOnlyAModel = $false
if ($Engine -eq 'gemini') {
    foreach ($onlyAPrefix in $GeminiOnlyAModelPrefixes) {
        if ($Model -like "$onlyAPrefix*") { $isGeminiOnlyAModel = $true; break }
    }
}

# Domyslne konto Gemini zalezy od -Access (od 2026-11-02): zapis na koncie A
# ('windows'), odczyt na koncie B ('wsl'), zeby pula A zostala na zapis - ale
# model tylko-A idzie domyslnie na konto A takze dla odczytu, bo B go nie
# ma. Tylko gdy nie podano -GeminiHost jawnie i silnik to gemini. Stoi PO
# rozstrzygnieciu $Access i $Model, a PRZED odmowami kont WSL.
if ($Engine -eq 'gemini' -and -not $PSBoundParameters.ContainsKey('GeminiHost')) {
    if ($Access -eq 'write' -or $isGeminiOnlyAModel) {
        $GeminiHost = 'windows'
    }
    else {
        $GeminiHost = 'wsl'
    }
}

# --- Konto Gemini w WSL (B, tylko odczyt) ------------------------------------
# Tabela niesie uzytkownika Linuksa, binarke agy i litere konta
# w komunikatach. Dla gemini $GeminiHost jest tu zawsze ustawiony (domysl
# powyzej albo ValidateSet), wiec ContainsKey nigdy nie dostaje $null.
$GeminiWslAccounts = @{
    'wsl' = @{ User = 'gemini2'; Agy = '/home/gemini2/.local/bin/agy'; Label = 'B' }
}
$isGeminiWslHost = ($Engine -eq 'gemini' -and $GeminiWslAccounts.ContainsKey($GeminiHost))
$geminiWslLabel = if ($isGeminiWslHost) { $GeminiWslAccounts[$GeminiHost].Label } else { $null }

# Blokada nadpisania modelu Muse: limit Wondera liczy -Model, wiec model przez -Passthru
# omijalby licznik.
if ($Engine -eq 'spark' -and $Passthru) {
    foreach ($passthruArg in $Passthru) {
        if ($passthruArg -eq '--model' -or $passthruArg -eq '-m' -or $passthruArg -like '--model=*') {
            Write-Error 'worker-run: model Muse podaje się wyłącznie przez -Model (limit Wondera liczy -Model).'
            exit 1
        }
    }
}

# --- Odmowa modelu tylko-A na koncie B ---------------------------------------
# Konto B nie ma tych modeli, wiec jawny -GeminiHost wsl
# z takim modelem jest odrzucany przed startem (takze -DryRun). Bez jawnego
# -GeminiHost ten stan nie wystepuje - domyslny wybor konta dalby 'windows'.
if ($isGeminiWslHost -and $isGeminiOnlyAModel) {
    Write-Error "worker-run: model '$Model' jest tylko na koncie Gemini A - uzyj -GeminiHost windows (albo pomin -GeminiHost)."
    exit 1
}

# --- Odmowy konta Gemini w WSL (B): zapis ------------------------------------
# Konto B w WSL jest wylacznie do odczytu (osobne konto Google AI Pro do
# recenzji i researchu). -Access write i '--dangerously-skip-permissions'
# w -Passthru sa odrzucane z wlasnym komunikatem - stad ten blok stoi PRZED
# ogolna blokada obejscia nizej (ona zlapalaby flage z innym komunikatem).
if ($isGeminiWslHost) {
    if ($Access -eq 'write') {
        Write-Error ("worker-run: konto Gemini " + $geminiWslLabel + " (-GeminiHost " + $GeminiHost + ") jest wylacznie do odczytu; zapis tylko -GeminiHost windows")
        exit 1
    }
    if ($Passthru) {
        foreach ($passthruArg in $Passthru) {
            # -like nie rozroznia wielkosci liter; podciag jak w blokadzie nizej.
            if ($passthruArg -like '*--dangerously-skip-permissions*') {
                Write-Error ("worker-run: konto Gemini " + $geminiWslLabel + " (-GeminiHost " + $GeminiHost + ") jest wylacznie do odczytu; zapis tylko -GeminiHost windows")
                exit 1
            }
        }
    }
}

# Blokada obejscia: -Passthru nie moze po cichu podniesc trybu 'read' do zapisu.
# Sprawdzane jako podciag (-like "*wzorzec*"), zeby zlapac flage doklejona do innego
# argumentu (np. '-c sandbox_mode="danger-full-access"'), nie tylko dokladne dopasowanie.
if ($Access -eq 'read' -and $Passthru) {
    $bypassPatterns = @('--dangerously-skip-permissions', '--yolo', '--disable-sandbox', 'danger-full-access')
    foreach ($passthruArg in $Passthru) {
        foreach ($pattern in $bypassPatterns) {
            if ($passthruArg -like "*$pattern*") {
                Write-Error "worker-run: -Access read, ale -Passthru zawiera '$pattern' (w argumencie '$passthruArg') - to obejscie trybu tylko do odczytu. Przerwano przed startem."
                exit 1
            }
        }
    }
}

# Identyfikator konwersacji Claude Code, ktora uruchomila tego workera.
# Zmienna jest dziedziczona przez procesy potomne, wiec nie trzeba jej podawac
# recznie - panel grupuje dzieki niej workery pod ich konwersacja.
$sessionId = if ($env:CLAUDE_CODE_SESSION_ID) { $env:CLAUDE_CODE_SESSION_ID } else { $null }
# briefFull moze zostac $null - tylko w trybie 'review' bez -BriefFile.
$briefFull = if ($BriefFile) { (Resolve-Path -LiteralPath $BriefFile).ProviderPath } else { $null }
$repoFull = (Resolve-Path -LiteralPath $Repo).ProviderPath

# Wynik tlumaczenia briefu dla konta WSL (B) (funkcja
# ConvertTo-GeminiWslBriefText) - zapamietany tutaj, zeby budowa NDJSON nie
# czytala pliku ponownie. Liczba podmian trafia do rekordu stanu (pole
# 'geminiPathsTranslated').
$geminiWslBriefResult = $null
$geminiPathsTranslatedRecord = $null

# --- Odmowy konta Gemini w WSL (B): repo i sciezki w briefie ----------------
# Konto B czyta tylko D:\projects\DTCode (porownanie bez rozrozniania
# wielkosci liter, z granica segmentu - 'DTCode2' nie przechodzi). Sciezki
# Windows D:\projects\DTCode\... w briefie wrapper TLUMACZY na /mnt/d/...
# w tekscie wysylanym do agy (plik bez zmian; bloki ogrodzone bez zmian).
# Odmowa tylko gdy sciezka ze spacja jest poza backtickami (niejednoznacznosc)
# albo gdy po tlumaczeniu poza blokami nadal widac sciezke Windows (inny
# dysk, DTCode2).
if ($isGeminiWslHost) {
    $geminiWslRepoRoot = 'D:\projects\DTCode'
    $repoInDtcode = ($repoFull -ieq $geminiWslRepoRoot) -or ($repoFull -ilike ($geminiWslRepoRoot + '\*'))
    if (-not $repoInDtcode) {
        Write-Error ("worker-run: konto Gemini " + $geminiWslLabel + " czyta tylko D:\projects\DTCode")
        exit 1
    }
    if ($briefFull) {
        $briefTextForWslCheck = [System.IO.File]::ReadAllText($briefFull)
        $geminiWslBriefResult = ConvertTo-GeminiWslBriefText -BriefText $briefTextForWslCheck
        if ($null -ne $geminiWslBriefResult.AmbiguousLine) {
            Write-Error ("worker-run: brief dla konta " + $geminiWslLabel + ", linia " + $geminiWslBriefResult.AmbiguousLine + ": sciezka ze spacja poza backtickami - ujmij ja w backticki.")
            exit 1
        }
        $translatedLines = $geminiWslBriefResult.Text -split '\r?\n'
        $inCheckFence = $false
        $checkFenceChar = ''
        $hasUntranslatable = $false
        foreach ($checkLine in $translatedLines) {
            if (-not $inCheckFence) {
                if ($checkLine -match '^ {0,3}(```|~~~)') {
                    $inCheckFence = $true
                    $checkFenceChar = $Matches[1].Substring(0, 1)
                    continue
                }
            }
            else {
                $isClosing = $false
                if ($checkFenceChar -eq '`') {
                    if ($checkLine -match '^ {0,3}`{3,}') { $isClosing = $true }
                }
                else {
                    if ($checkLine -match '^ {0,3}~{3,}') { $isClosing = $true }
                }
                if ($isClosing) {
                    $inCheckFence = $false
                    $checkFenceChar = ''
                }
                continue
            }
            if ($checkLine -match '(?i)\b[a-z]:[\\/]+projects[\\/]+dtcode') {
                $hasUntranslatable = $true
                break
            }
        }
        if ($hasUntranslatable) {
            Write-Error ("worker-run: brief dla konta " + $geminiWslLabel + " zawiera sciezke Windows do D:\projects\DTCode, ktorej nie da sie przetlumaczyc - uzyj /mnt/d/projects/DTCode/... albo poprawnej sciezki.")
            exit 1
        }
        $geminiPathsTranslatedRecord = $geminiWslBriefResult.Count
    }
}

# --- Odmowa zablokowanego konta Gemini (429) ------------------------------------
# Plik %USERPROFILE%\.claude\limity\gemini-konta.json niesie blokady 429 per konto
# (zapis po przebiegu, patrz finally). Gdy sekcja konta ma 'blockedUntil' w
# przyszlosci, odmawiamy przed startem (takze -DryRun). Brak pliku albo sekcji
# oznacza brak blokady; nieczytelny plik tylko ostrzega. Wrapper nigdy sam nie
# przelacza konta ani nie ponawia na drugim koncie.
if ($Engine -eq 'gemini') {
    $geminiKontaPath = Join-Path $env:USERPROFILE '.claude\limity\gemini-konta.json'
    if (Test-Path -LiteralPath $geminiKontaPath -PathType Leaf) {
        try {
            $geminiKontaText = [System.IO.File]::ReadAllText($geminiKontaPath)
            $geminiKontaData = $geminiKontaText | ConvertFrom-Json -DateKind String -ErrorAction Stop
            $geminiSection = Get-JsonProp $geminiKontaData $GeminiHost
            $geminiBlockedUntilRaw = Get-JsonProp $geminiSection 'blockedUntil'
            $geminiBlockedUntilDt = $null
            if ($geminiBlockedUntilRaw -is [DateTime]) {
                $geminiBlockedUntilDt = $geminiBlockedUntilRaw
            }
            elseif ($geminiBlockedUntilRaw -is [string]) {
                if (-not [string]::IsNullOrWhiteSpace($geminiBlockedUntilRaw)) {
                    try {
                        $geminiBlockedUntilDt = [DateTime]::Parse($geminiBlockedUntilRaw, $null, [System.Globalization.DateTimeStyles]::RoundtripKind)
                    }
                    catch {
                        $geminiBlockedUntilDt = $null
                    }
                }
            }
            if ($null -ne $geminiBlockedUntilDt) {
                if ($geminiBlockedUntilDt.ToUniversalTime() -gt [DateTime]::UtcNow) {
                    $localReset = $geminiBlockedUntilDt.ToLocalTime()
                    $czasText = ''
                    if ($localReset.Date -eq [DateTime]::Now.Date) {
                        $czasText = $localReset.ToString('HH:mm')
                    }
                    else {
                        $czasText = $localReset.ToString('dd.MM HH:mm')
                    }
                    if ($GeminiHost -eq 'wsl') {
                        Write-Error ("worker-run: konto Gemini B zablokowane do " + $czasText + ". Odczyt na koncie A: -GeminiHost windows -GeminiPowod `"B zablokowane do " + $czasText + "`" albo poczekaj na reset.")
                    }
                    else {
                        Write-Error ("worker-run: konto Gemini A zablokowane do " + $czasText + " - zakwalifikuj brief ponownie (inna linia albo czekaj na reset).")
                    }
                    exit 1
                }
            }
        }
        catch {
            Write-Warning 'worker-run: nieczytelny plik gemini-konta.json, pomijam kontrole blokady.'
        }
    }
}

# --- Domyslne model/effort per silnik ------------------------------------------
if ($Engine -eq 'spark') {
    # Od 2026-10-20 najtanszy model linii Muse (regula 8 globalnego CLAUDE.md:
    # para per archetyp, Wonder Full tylko high-stakes); 2026-10-14..19 byl to
    # muse-wonder-full-1.0-contributor. Brief i tak podaje -Model jawnie.
    if (-not $Model) { $Model = 'muse-spark-1.3-contributor' }
    if (-not $Effort) { $Effort = 'max' }
}
elseif ($Engine -eq 'gemini') {
    # Domyslny model jest ustawiony wczesniej, przed wyborem konta (model
    # tylko-A wybiera konto A) - $Effort jest rozstrzygany nizej, bo zalezy
    # od tego, czy $Model niesie sufiks efortu w nazwie.
}
else {
    # Domyslny model to biezacy Sol z routingu. Serwer udostepnia modele wedlug
    # wersji klienta: gpt-6.2-sol przyszedl w katalogu 0.172.0 i nie ma go
    # w 0.159.2, a GPT-6 wymaga codex-cli >= 0.155 - starszy klient dostaje
    # mylace "not supported when using Codex with a ChatGPT account".
    if (-not $Model) { $Model = 'gpt-6.2-sol' }
    if (-not $Effort) { $Effort = 'medium' }
}

# --- Walidacja effortu Sparka PRZED uruchomieniem ------------------------------
# Katalog modeli muse (2026-10-12, plan Power Usage; od 2026-10-14 takze
# muse-wonder-1.0 i muse-wonder-full-1.0, kazdy z -contributor) daje kazdemu
# modelowi tylko minimal..max. 'none' CLI odrzuca przed startem ("not supported with
# --provider meta"), a 'ultra' przechodzi, ale przy zamknietej bramce
# ultra_reasoning_effort biegnie po cichu jako xhigh - slabiej niz domyslny max,
# a rekord stanu zapisalby 'ultra'. Gdy bramka sie otworzy, dopisz tu 'ultra'.
if ($Engine -eq 'spark') {
    $sparkEfforts = @('minimal', 'low', 'medium', 'high', 'xhigh', 'max')
    if ($Effort -notin $sparkEfforts) {
        Write-Error "worker-run: nieobslugiwany effort Sparka '$Effort'. Dozwolone: $($sparkEfforts -join ', ') ('ultra' ma zamknieta bramke i biegnie jako xhigh, 'none' CLI odrzuca)."
        exit 1
    }
}

# --- Katalogi stanu i logow (sciezki; tworzone nizej) --------------------------
# Potrzebne juz tutaj: kontrola limitu Wondera czyta rekordy z $stateDir.
$stateDir = Join-Path $env:USERPROFILE '.claude\worker-status'
$logDir = Join-Path $stateDir 'logs'

# --- Limit przebiegow Wondera + odczyt 'muse usage' + binarka natywnego muse ----
# Zmienne inicjalizowane PRZED uzyciem (Set-StrictMode). Kontrola jest PRZED
# jakimkolwiek startem procesu workera; -DryRun przechodzi ja jak normalny przebieg
# (z odmowa i exit 1), ale pomija 'muse usage'.
$isWonder = ($Engine -eq 'spark') -and ($Model -match '(?i)wonder')
$wonderPowodRecord = $null
$museUsage = $null
$museBinary = $null
$museReleaseInfo = $null
$museHostRecord = if ($Engine -eq 'spark') { $MuseHost } else { $null }
$geminiHostRecord = if ($Engine -eq 'gemini') { $GeminiHost } else { $null }

if ($PSBoundParameters.ContainsKey('GeminiHost') -and $Engine -ne 'gemini') {
    Write-Warning 'worker-run: -GeminiHost jest ignorowany (dotyczy tylko -Engine gemini)'
}

if (-not [string]::IsNullOrWhiteSpace($WonderPowod) -and -not $isWonder) {
    Write-Warning "worker-run: -WonderPowod jest ignorowany (dotyczy tylko -Engine spark z modelem Wonder; silnik '$Engine', model '$Model')."
}

if ($isWonder) {
    $wonderCount = Get-WonderRunCount -StateDir $stateDir -NowUtc ([DateTime]::UtcNow)
    $wonderCap = Test-WonderCap -Count $wonderCount -WeekLimit $WonderWeekLimit -DayLimit $WonderDayLimit
    if ($wonderCount.Skipped -gt 0) {
        Write-Warning "worker-run: $($wonderCount.Skipped) rekordow stanu Sparka pominieto przy liczeniu limitu Wondera (nieczytelne albo bez startedAt/model)."
    }
    $powodTrimmed = if ([string]::IsNullOrWhiteSpace($WonderPowod)) { '' } else { $WonderPowod.Trim() }

    if ($wonderCap.Allowed) {
        Write-Host "worker-run: Wonder $($wonderCount.Week)/$WonderWeekLimit w tygodniu, $($wonderCount.Day)/$WonderDayLimit dzis"
        if ($powodTrimmed) { $wonderPowodRecord = $powodTrimmed }
    }
    elseif ([string]::IsNullOrWhiteSpace($WonderPowod)) {
        Write-Error "worker-run: limit Wondera - $($wonderCap.Reason). Przebieg Wondera zuzywa ~5 % tygodnia Muse. Uzyj Sparka albo podaj -WonderPowod `"<powod>`" (zapisywany w rekordzie)."
        exit 1
    }
    elseif ($powodTrimmed.Length -lt 10) {
        Write-Error "worker-run: limit Wondera - $($wonderCap.Reason). -WonderPowod ma $($powodTrimmed.Length) znakow po przycieciu, wymagane min. 10."
        exit 1
    }
    else {
        Write-Warning "worker-run: PRZEKROCZONY limit Wondera - $($wonderCap.Reason). Przebieg startuje na podstawie -WonderPowod: $powodTrimmed"
        $wonderPowodRecord = $powodTrimmed
    }
}

# --- Wymagany powod odczytu Gemini na koncie A ----------------------------------
# Odczyt idzie domyslnie na konto B (wsl); konto A (windows) dla odczytu tylko
# z jawnym -GeminiPowod (min. 10 znakow po Trim) - poza modelem tylko-A, ktorego
# B nie ma, wiec jego odczyt na A nie jest ominieciem domyslnego konta
# i powodu nie wymaga (podany mimo to zapisuje sie w rekordzie). Przy innym
# silniku albo przy gemini z zapisem lub kontem wsl parametr jest ignorowany
# (ostrzezenie).
$geminiPowodRecord = $null
$isGeminiReadWindows = ($Engine -eq 'gemini' -and $Access -eq 'read' -and $GeminiHost -eq 'windows')
if (-not [string]::IsNullOrWhiteSpace($GeminiPowod) -and -not $isGeminiReadWindows) {
    Write-Warning ("worker-run: -GeminiPowod jest ignorowany (dotyczy tylko -Engine gemini z -Access read i -GeminiHost windows; silnik '" + $Engine + "', dostep '" + $Access + "', host '" + $GeminiHost + "').")
}
if ($isGeminiReadWindows) {
    $geminiPowodTrimmed = ''
    if (-not [string]::IsNullOrWhiteSpace($GeminiPowod)) {
        $geminiPowodTrimmed = $GeminiPowod.Trim()
    }
    # Model tylko-A i tak dziala wylacznie na koncie A, wiec powod jest dla
    # niego opcjonalny i nie ma wymogu dlugosci; podany trafia do rekordu.
    if (-not $isGeminiOnlyAModel -and $geminiPowodTrimmed.Length -lt 10) {
        Write-Error 'worker-run: odczyt Gemini idzie domyslnie na konto B (-GeminiHost wsl). Konto A dla odczytu tylko z -GeminiPowod "<powod>" (min. 10 znakow), np. "B zablokowane do HH:MM", "B 3x503", "MCP Playwright".'
        exit 1
    }
    if ($geminiPowodTrimmed) {
        $geminiPowodRecord = $geminiPowodTrimmed
    }
}

# Natywny muse (tylko -MuseHost windows): binarka rozwiazana wg launchera
# (.muse-launcher.ps1): wersja z .muse-version, muse-bin-<wersja>.exe obok niej.
# MUSE_RELEASE_INFO ustawiamy tak jak launcher: cala tresc .muse-release-info.json,
# ale tylko gdy jego pole 'version' rowna sie wersji z .muse-version (porownanie
# z uwzglednieniem wielkosci liter) - inaczej zmienna ma byc nieustawiona.
if ($Engine -eq 'spark' -and $MuseHost -eq 'windows') {
    $museDir = Join-Path $env:LOCALAPPDATA 'Programs\muse'
    $museVersionFile = Join-Path $museDir '.muse-version'
    $museVersion = $null
    if (Test-Path -LiteralPath $museVersionFile -PathType Leaf) {
        $museVersionText = ([System.IO.File]::ReadAllText($museVersionFile)).Trim()
        # Ten sam wzorzec co w launcherze - chroni przed sciezka z .muse-version.
        if ($museVersionText -cmatch '^[0-9]+\.[0-9]+\.[0-9]+-R[0-9]+(\.[0-9]+)?$') { $museVersion = $museVersionText }
    }
    $museBinaryCandidate = if ($museVersion) { Join-Path $museDir "muse-bin-$museVersion.exe" } else { $museDir }
    if (-not $museVersion -or -not (Test-Path -LiteralPath $museBinaryCandidate -PathType Leaf)) {
        Write-Error "worker-run: brak binarki natywnego muse ($museBinaryCandidate) - uruchom raz 'muse --version', zeby launcher ja dociagnal."
        exit 1
    }
    $museBinary = $museBinaryCandidate

    $museReleaseInfoFile = Join-Path $museDir '.muse-release-info.json'
    if (Test-Path -LiteralPath $museReleaseInfoFile -PathType Leaf) {
        $museReleaseInfoText = [System.IO.File]::ReadAllText($museReleaseInfoFile)
        try {
            $museReleaseInfoObj = $museReleaseInfoText | ConvertFrom-Json -ErrorAction Stop
            $museReleaseVersion = Get-JsonProp $museReleaseInfoObj 'version'
            if ($museReleaseVersion -is [string] -and $museReleaseVersion -ceq $museVersion) {
                $museReleaseInfo = $museReleaseInfoText
            }
        }
        catch { }
    }
}

# Odczyt zuzycia puli Muse - tylko Wonder, nie w -DryRun. Jedna linia na konsole.
if ($isWonder -and -not $DryRun) {
    $museUsage = Invoke-MuseUsage -HostKind $MuseHost -Binary $museBinary -ReleaseInfo $museReleaseInfo
    $usageLabel = $null
    $usageError = Get-JsonProp $museUsage 'error'
    if ($usageError) {
        $usageLabel = "blad: $usageError"
    }
    else {
        $usageAllowance = Get-JsonProp $museUsage 'allowance'
        $usageReason = Get-JsonProp $museUsage 'reason'
        if ($null -ne $usageAllowance) {
            $usageLabel = ($usageAllowance | ConvertTo-Json -Compress -Depth 6)
            if ($usageLabel.Length -gt 200) { $usageLabel = $usageLabel.Substring(0, 200) + '...' }
        }
        elseif ($usageReason) {
            $usageLabel = [string]$usageReason
        }
        else {
            $usageLabel = '(odpowiedz bez allowance i reason)'
        }
    }
    Write-Host "worker-run: muse usage: $usageLabel"
}

# --- Stale hosta WSL dla Gemini (konto B, tylko odczyt) ----------------------
# Dystrybucja, uzytkownik i binarka agy w WSL. Osobny uzytkownik Linuksa niesie
# wlasny token OAuth (konto Google B) i wlasne settings.json (tylko
# odczyt). Uzytkownik i binarka pochodza z tabeli $GeminiWslAccounts
# (poza gemini na hoscie WSL sa nieuzywane).
$GeminiWslDistro = 'Ubuntu'
$GeminiWslUser = $null
$GeminiWslAgy = $null
if ($isGeminiWslHost) {
    $wslAccount = $GeminiWslAccounts[$GeminiHost]
    $GeminiWslUser = $wslAccount.User
    $GeminiWslAgy = $wslAccount.Agy
}

# --- Rozstrzygniecie effortu Gemini (model niesie efort w nazwie) --------------
# $geminiEffortArg zostaje $null, gdy efort jest juz zakodowany w nazwie modelu
# (nie przekazujemy wtedy '--effort' - poszedlby sprzecznie z sufiksem CLI).
# Kotwica na '-' - dzieki niej 'high' nie lapie koncowki 'xhigh'.
$geminiEffortArg = $null
if ($Engine -eq 'gemini') {
    if ($Model -match '-(low|medium|high|xhigh)$') {
        $suffixEffort = $Matches[1]
        if ($Effort -and $Effort -ne $suffixEffort) {
            Write-Error "worker-run: model '$Model' ma efort zakodowany w nazwie ('$suffixEffort'), a -Effort podaje sprzeczna wartosc '$Effort'."
            exit 1
        }
        $Effort = $suffixEffort
    }
    else {
        if ($Effort) {
            if ($Effort -notin @('low', 'medium', 'high')) {
                Write-Error "worker-run: nieznany effort gemini '$Effort'. Model '$Model' nie niesie efortu w nazwie - dozwolone: low, medium, high."
                exit 1
            }
            $geminiEffortArg = $Effort
        }
        else {
            $Effort = 'default'
        }
    }
}

# --- Walidacja effortu Codexa PRZED uruchomieniem ------------------------------
# CLI nie sprawdza tego lokalnie - effort spoza listy modelu przechodzi do API
# i wywala sie tam PO starcie (HTTP 400, rekord 'failed'). Sprawdzamy sami.
if ($Engine -eq 'codex') {
    # Obejscie przez -Passthru '-c','model_reasoning_effort="..."' nadpisuje
    # wartosc z -Effort po stronie CLI (ostatni -c wygrywa). Rekord stanu ma
    # nosic effort EFEKTYWNY, nie zadeklarowany - inaczej panel pokazuje falszywy
    # koszt (zaobserwowane 2026-09-16: rekord 'medium', Codex pracowal na xhigh).
    # Liczone PRZED walidacja, zeby sprawdzac effort, na ktorym Codex naprawde ruszy.
    if ($Passthru) {
        foreach ($arg in $Passthru) {
            if ($arg -match '^model_reasoning_effort\s*=\s*"?([a-z]+)"?$') {
                $effective = $Matches[1]
                if ($effective -ne $Effort) {
                    Write-Warning "worker-run: -Passthru nadpisuje effort '$Effort' -> '$effective'; rekord stanu zapisze '$effective'. Uzyj -Effort zamiast obejscia."
                    $Effort = $effective
                }
            }
        }
    }

    # Ochrona przed literowka w nazwie effortu - niezalezna od modelu.
    $allEfforts = @('minimal', 'low', 'medium', 'high', 'xhigh', 'max', 'ultra')
    if ($Effort -notin $allEfforts) {
        Write-Error "worker-run: nieznany effort Codexa '$Effort'. Dozwolone: $($allEfforts -join ', ')."
        exit 1
    }

    # Efforty obslugiwane per model - supported_reasoning_levels z
    # ~/.codex/models_cache.json zapisanego przez klienta 0.155 (2026-09-23).
    # Tablica, nie odczyt pliku w locie: cache nadpisuje kazdy startujacy klient
    # (apka, rozszerzenie VS Code, CLI z npm), a serwer filtruje liste po wersji
    # klienta - ten sam plik w odstepie minut mial gpt-6-* i ich nie mial.
    # 'minimal' nie ma zaden model (2026-09-21: gpt-5.6-luna -> HTTP 400 po
    # starcie, a wiadomosc z limitu i tak zeszla). Model spoza tablicy przechodzi
    # z ostrzezeniem - tablica lapie literowke w effortcie, nie blokuje nowych
    # modeli; przy zmianie linii modeli w routingu uzupelnij ja.
    $codexModelEfforts = @{
        'gpt-6.3-astra' = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')  # katalog klienta 0.172.0, 2026-12-19
        'gpt-6.2-sol'   = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')  # katalog klienta 0.172.0, 2026-11-25
        'gpt-6.2-astra' = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')  # katalog klienta 0.172.0, 2026-11-25
        'gpt-6.1-sol'   = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')
        'gpt-6.1-terra' = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')  # katalog klienta 0.159.2, 2026-11-04
        'gpt-6-sol'     = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')
        'gpt-6-astra'   = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')
        'gpt-6-luna'    = @('low', 'medium', 'high', 'xhigh', 'max')
        'gpt-5.6-sol'   = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')
        'gpt-5.6-terra' = @('low', 'medium', 'high', 'xhigh', 'max', 'ultra')
        'gpt-5.6-luna'  = @('low', 'medium', 'high', 'xhigh', 'max')
    }
    if ($codexModelEfforts.ContainsKey($Model)) {
        $supportedEfforts = $codexModelEfforts[$Model]
        if ($Effort -notin $supportedEfforts) {
            Write-Error "worker-run: effort '$Effort' nie jest obslugiwany przez $Model (API odrzuca go dopiero po starcie). Obslugiwane: $($supportedEfforts -join ', ')."
            exit 1
        }
    }
    else {
        Write-Warning "worker-run: model '$Model' spoza tablicy efortow wrappera - effort nie zweryfikowany lokalnie. Sprawdz slug i skale effortu modelu."
    }
}

# --- Lokalizacja binarki agy (tylko -Engine gemini -GeminiHost windows) --------
# WORKER_RUN_AGY_EXE to hak testowy/diagnostyczny: pozwala wskazac wlasny .ps1
# zamiast prawdziwego agy.exe, zeby przetestowac galaz gemini (retry po 503,
# walidacje wejscia, kontrakt rekordu stanu) bez zuzywania limitu Google AI Pro.
# Gdy wskazany plik konczy sie na .ps1, uruchamiamy go przez
# 'pwsh -NoProfile -File <plik> <te same argumenty>' zamiast wywolywac go
# bezposrednio jako proces natywny (Windows nie potrafi Start() -owac .ps1 wprost).
# Host WSL ('wsl') nie rozwiazuje binarki Windows w ogole - agy
# zyje tam w WSL, wiec brak agy.exe na Windows nie moze wywrocic przebiegu
# na koncie B.
$agyExePath = $null
$agyIsScript = $false
if ($Engine -eq 'gemini' -and $GeminiHost -eq 'windows') {
    if ($env:WORKER_RUN_AGY_EXE) {
        $agyExePath = $env:WORKER_RUN_AGY_EXE
    }
    else {
        $defaultAgyPath = Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe'
        if (Test-Path -LiteralPath $defaultAgyPath -PathType Leaf) {
            $agyExePath = $defaultAgyPath
        }
        else {
            $foundCmd = Get-Command agy -ErrorAction SilentlyContinue
            if ($foundCmd) { $agyExePath = $foundCmd.Source }
        }
    }

    if (-not $agyExePath -or -not (Test-Path -LiteralPath $agyExePath -PathType Leaf)) {
        Write-Error "worker-run: nie znaleziono binarki agy (Antigravity CLI). Ustaw WORKER_RUN_AGY_EXE albo zainstaluj agy do %LOCALAPPDATA%\agy\bin\agy.exe."
        exit 1
    }
    $agyIsScript = [System.IO.Path]::GetExtension($agyExePath) -ieq '.ps1'
}

# --- Katalogi stanu i logow -----------------------------------------------------
# Sciezki $stateDir / $logDir ustalone wyzej (kontrola limitu Wondera). Suchy
# przebieg niczego nie tworzy.
if (-not $DryRun) {
    New-Item -ItemType Directory -Force -Path $stateDir | Out-Null
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
}

# --- Znana usterka srodowiska: SSL_CERT_FILE / NODE_EXTRA_CA_CERTS -------------
# Jesli wskazuja na nieistniejacy plik, usuwamy je TYLKO dla procesu potomnego -
# nigdy globalnie w sesji uzytkownika.
$certVarsToStrip = @('SSL_CERT_FILE', 'NODE_EXTRA_CA_CERTS') | Where-Object {
    $value = [System.Environment]::GetEnvironmentVariable($_)
    $value -and -not (Test-Path -LiteralPath $value)
}

# --- Budowa ProcessStartInfo per silnik -----------------------------------------
$psi = [System.Diagnostics.ProcessStartInfo]::new()
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true
$psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
$psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8

$briefContent = $null
# Nazwy zmiennych srodowiskowych dodanych/usunietych w $psi (dla wydruku -DryRun).
$addedEnvNames = [System.Collections.Generic.List[string]]::new()
$removedEnvNames = [System.Collections.Generic.List[string]]::new()
# Inicjalizacja PRZED if/else silnika: Set-StrictMode wywali blad przy odczycie
# niezainicjalizowanej zmiennej w galezi 'spark', ktora tej flagi nie ustawia.
$needsCodexStdin = $false
$needsGeminiStdin = $false
# Id sesji/watku po stronie silnika. Spark dostaje wartosc od razu (nizej, przed
# zlozeniem polecenia); Codex zostaje $null do finally, bo baner z id pojawia sie
# dopiero w logu procesu potomnego.
$workerSessionId = $null
# Sciezka pliku ostatniej wiadomosci Codexa (--output-last-message): budowana
# w galezi codex ponizej, $null dla innych silnikow. Id zawiera PID procesu
# znany dopiero po starcie, wiec nazwa jest unikalna, ale nie rowna
# "<id>.last.txt" - po zakonczeniu czytana jako LastMessageText do raportu.
$codexLastMessagePath = $null

if ($Engine -eq 'spark') {
    # Wlasny id sesji muse - bez tego katalog sesji dostaje id nadane przez muse
    # samo, ktorego wrapper nie zna i nie moze zapisac do rekordu stanu. Musi
    # powstac PRZED zlozeniem polecenia, bo trafia do niego jako --session-id.
    $workerSessionId = [Guid]::NewGuid().ToString()

    if ($MuseHost -eq 'windows') {
        # Natywny muse na Windows (sciezki Windows, BEZ tlumaczenia na /mnt/...).
        # Uruchamiamy binarke muse-bin-<wersja>.exe BEZPOSREDNIO, nie przez muse.cmd:
        # muse.cmd -> powershell.exe 5.1 -> launcher -> binarka daje dwie warstwy
        # cytowania (cmd, potem PowerShell 5.1), a PID w rekordzie stanu byl by PID-em
        # posrednika - przycisk "Zabij" w panelu robi process.kill(pid) i zostawilby
        # muse przy zyciu. Binarke i MUSE_RELEASE_INFO rozwiazano wyzej.
        # Argumenty WYLACZNIE przez ArgumentList (zadnego skladania lancucha polecenia).
        $museArgs = [System.Collections.Generic.List[string]]::new()
        foreach ($a in @(
                'exec',
                '--prompt-file', $briefFull,
                '--workspace', $repoFull,
                '--trust-workspace',
                # OBOWIAZKOWE na Windows: muse widzi tam "obce" skille i reguly z
                # ~/.claude i ~/.codex (m.in. skill external-workers i 67 KB routingu
                # architekta) - bez tej flagi worker zaczyna planowac i delegowac
                # zamiast wykonac brief (zmierzone 'muse skills list' 2026-11-01).
                '--no-foreign-personal-context',
                '--approval-mode', 'never',
                '--reasoning-effort', $Effort,
                '--model', $Model,
                '--session-id', $workerSessionId
            )) { $museArgs.Add($a) }
        if ($Access -eq 'read') {
            $museArgs.Add('--disable-write')
            $museArgs.Add('--disable-shell')
        }
        else {
            # --disable-sandbox: parytet z galezia WSL. Na Windows piaskownica
            # 'windows_elevated' uruchamialaby powloke jako osobny uzytkownik z siecia
            # tylko przez proxy - z Node/dotnet niesprawdzone.
            $museArgs.Add('--disable-sandbox')
        }
        if ($Passthru) {
            foreach ($a in $Passthru) { $museArgs.Add($a) }
        }

        $psi.FileName = $museBinary
        foreach ($a in $museArgs) { $psi.ArgumentList.Add($a) }
        # Jak launcher: MUSE_RELEASE_INFO tylko gdy wersja w .muse-release-info.json
        # zgadza sie z .muse-version, w przeciwnym razie zmienna nieustawiona.
        # stdout/stderr: UTF-8 ustawione wyzej na $psi dla wszystkich silnikow (tak samo
        # jak dla Codexa).
        if ($museReleaseInfo) {
            $psi.EnvironmentVariables['MUSE_RELEASE_INFO'] = $museReleaseInfo
            $addedEnvNames.Add('MUSE_RELEASE_INFO')
        }
        elseif ($psi.EnvironmentVariables.ContainsKey('MUSE_RELEASE_INFO')) {
            $psi.EnvironmentVariables.Remove('MUSE_RELEASE_INFO')
            $removedEnvNames.Add('MUSE_RELEASE_INFO')
        }
    }
    else {
        # Galaz WSL (dotychczasowa): tlumaczenie sciezek Windows -> /mnt/... jest
        # potrzebne wylacznie tutaj.
        $briefWsl = ConvertTo-WslPath -WindowsPath $briefFull
        $repoWsl = ConvertTo-WslPath -WindowsPath $repoFull

        # -d Ubuntu: domyslna dystrybucja WSL to docker-desktop, gdzie muse nie istnieje.
        # --trust-workspace: bez tego Spark pomija AGENTS.md i skille projektu po cichu.
        # --no-foreign-personal-context: ujednolica zachowanie z galezia 'windows' (w WSL
        #   nieszkodliwe).
        # --approval-mode never: inaczej worker zawiesi sie na pytaniu, ktorego nikt nie zobaczy.
        $bashCommand = "muse exec --prompt-file `"$briefWsl`" --workspace `"$repoWsl`" --trust-workspace --no-foreign-personal-context --approval-mode never --reasoning-effort $Effort --model $Model --session-id $workerSessionId"
        if ($Access -eq 'read') {
            $bashCommand += ' --disable-write --disable-shell'
        } else {
            # --disable-sandbox: piaskownica muse blokuje interop WSL->Windows
            # ("UtilBindVsockAnyPort: socket failed", zmierzone 2026-09-24), a bez
            # niego Spark nie uruchomi Node z Windows (pętla lint/test przez
            # 'cmd.exe /c npx ...') ani serwerów MCP stdio startowanych przez cmd.exe.
            $bashCommand += ' --disable-sandbox'
        }
        if ($Passthru -and $Passthru.Count -gt 0) {
            $bashCommand += ' ' + ($Passthru -join ' ')
        }

        $psi.FileName = 'wsl.exe'
        foreach ($a in @('-d', 'Ubuntu', '--', 'bash', '-lc', $bashCommand)) {
            $psi.ArgumentList.Add($a)
        }
    }
}
elseif ($Engine -eq 'gemini') {
    # Brief przez stdin jako JEDNA linia NDJSON (zweryfikowane przez architekta
    # 2026-09-23, z polskimi znakami):
    # {"event":"user","message":{"role":"role","content":[{"type":"text","text":"..."}]}}
    # -p= MUSI dostac wartosc (pusta) - "-p" samo w sobie polyka nastepny argument
    # jako swoja wartosc ("-p --model ..." konczy sie bledem).
    $needsGeminiStdin = $true
    $briefRawText = ''
    if ($isGeminiWslHost -and $null -ne $geminiWslBriefResult) {
        $briefRawText = $geminiWslBriefResult.Text
    }
    else {
        $briefRawText = [System.IO.File]::ReadAllText($briefFull)
    }
    $ndjsonEvent = [ordered]@{
        event   = 'user'
        message = [ordered]@{
            role    = 'user'
            content = @(
                [ordered]@{ type = 'text'; text = $briefRawText }
            )
        }
    }
    $briefContent = ($ndjsonEvent | ConvertTo-Json -Compress -Depth 6) + "`n"
    $psi.RedirectStandardInput = $true
    # Jak w galezi Codexa nizej: StandardInputEncoding wolno ustawic WYLACZNIE
    # przy przekierowanym stdin - tu stdin jest zawsze przekierowany (brief
    # zawsze idzie przez stdin dla gemini), wiec ustawiamy zawsze jawnie UTF-8
    # bez BOM, inaczej agy odrzuca brief z polskimi znakami tak samo jak Codex.
    $psi.StandardInputEncoding = [System.Text.UTF8Encoding]::new($false)

    # Workspace to katalog roboczy procesu - agy nie ma flagi --cd (fakt
    # zmierzony przez architekta 2026-09-23).
    $psi.WorkingDirectory = $repoFull

    $geminiArgs = @(
        '-p=',
        '--input-format', 'stream-json',
        '--output-format', 'stream-json',
        '--model', $Model
    )
    if ($geminiEffortArg) {
        $geminiArgs += @('--effort', $geminiEffortArg)
    }
    $geminiArgs += @('--print-timeout', "${TimeoutMinutes}m")
    if ($Access -eq 'write') {
        $geminiArgs += '--dangerously-skip-permissions'
    }
    if ($Passthru -and $Passthru.Count -gt 0) {
        $geminiArgs += $Passthru
    }

    if ($isGeminiWslHost) {
        # Konto WSL (B): ten sam brief NDJSON i te same $geminiArgs, ale
        # przez 'wsl.exe -d Ubuntu -u <uzytkownik> --cd <repo> -e <agy>'
        # (uzytkownik i binarka z tabeli $GeminiWslAccounts). '-e' (exec bez
        # powloki) celowo - 'wsl.exe ... -- <polecenie>' przepuszcza polecenie
        # przez domyslna powloke Linuksa (rozwija '$').
        # Prefiks sciezki jest kanoniczny na sztywno - reguly uprawnien agy
        # porownuja sciezki jako tekst, wiec musi miec dokladnie te pisownie
        # (nie wynik ConvertTo-WslPath); wielkosc liter reszty bez zmian.
        # Repo jest na pewno w D:\projects\DTCode (odmowa przy walidacji wyzej),
        # wiec Substring ponizej jest bezpieczny.
        $dtcodeRootWin = 'D:\projects\DTCode'
        if ($repoFull.Length -eq $dtcodeRootWin.Length) {
            $repoWsl = '/mnt/d/projects/DTCode'
        }
        else {
            $repoWsl = '/mnt/d/projects/DTCode' + ($repoFull.Substring($dtcodeRootWin.Length) -replace '\\', '/')
        }
        $wslPrefixArgs = @('-d', $GeminiWslDistro, '-u', $GeminiWslUser, '--cd', $repoWsl, '-e', $GeminiWslAgy)
        # Hak testowy jak WORKER_RUN_AGY_EXE: podmienia wsl.exe (ta sama lista
        # argumentow); plik .ps1 idzie przez 'pwsh -NoProfile -File'.
        $geminiWslExe = if ($env:WORKER_RUN_GEMINI_WSL_EXE) { $env:WORKER_RUN_GEMINI_WSL_EXE } else { 'wsl.exe' }
        $wslArgs = $wslPrefixArgs + $geminiArgs
        if ([System.IO.Path]::GetExtension($geminiWslExe) -ieq '.ps1') {
            $psi.FileName = 'pwsh'
            $psi.ArgumentList.Add('-NoProfile')
            $psi.ArgumentList.Add('-File')
            $psi.ArgumentList.Add($geminiWslExe)
            foreach ($a in $wslArgs) { $psi.ArgumentList.Add($a) }
        }
        else {
            $psi.FileName = $geminiWslExe
            foreach ($a in $wslArgs) { $psi.ArgumentList.Add($a) }
        }
    }
    elseif ($agyIsScript) {
        $psi.FileName = 'pwsh'
        $psi.ArgumentList.Add('-NoProfile')
        $psi.ArgumentList.Add('-File')
        $psi.ArgumentList.Add($agyExePath)
        foreach ($a in $geminiArgs) { $psi.ArgumentList.Add($a) }
    }
    else {
        $psi.FileName = $agyExePath
        foreach ($a in $geminiArgs) { $psi.ArgumentList.Add($a) }
    }
}
else {
    # Brief podawany przez stdin - dlugi brief w cudzyslowach argumentu sie rozjezdza.
    # W trybie 'review' brief jest opcjonalny (patrz walidacja wejscia wyzej) - stdin
    # uzywamy tylko wtedy, gdy faktycznie mamy co wyslac.
    $needsCodexStdin = [bool]$briefFull
    if ($needsCodexStdin) {
        $briefContent = [System.IO.File]::ReadAllText($briefFull)
        $psi.RedirectStandardInput = $true
        # StandardInputEncoding NIE dziedziczy ze stdout/stderr - bez jawnego UTF-8 stdin
        # bierze kodowanie konsoli (w tle / Start-Job: Windows-1250) i Codex odrzuca brief
        # z polskimi znakami: 'Failed to read prompt from stdin: input is not valid UTF-8'
        # (2026-09-16). Ustawiane WYLACZNIE przy przekierowanym stdin - .NET rzuca
        # 'StandardInputEncoding is only supported when standard input is redirected',
        # co wywalalo kazdy przebieg Sparka (brief idzie tam plikiem, nie stdin) - 2026-09-16.
        $psi.StandardInputEncoding = [System.Text.UTF8Encoding]::new($false)
    }

    # Plik ostatniej wiadomosci do raportu w trybie 'summary': flaga
    # --output-last-message istnieje w 'codex exec --help' i w
    # 'codex exec review --help' (zweryfikowane 2026-11-05: '-o,
    # --output-last-message <FILE> / Specifies file where the last message
    # from the agent should be written'), wiec doklejamy ja w obu trybach.
    # Sciezka bezwzgledna w katalogu logow; odczyt po zakonczeniu (UTF-8).
    $codexLastMessagePath = Join-Path $logDir ("codex-" + [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss') + "-" + [Guid]::NewGuid().ToString('N').Substring(0, 8) + ".last.txt")

    $psi.FileName = 'codex.cmd'

    if ($Mode -eq 'review') {
        # "codex exec review --help" (zweryfikowane na zywo, codex-cli 0.153.4;
        # ponownie 0.156.1 - 2026-09-23, flagi bez zmian):
        # - podkomenda 'review' NIE ma wlasnego -C/--cd ani -s/--sandbox (przeglad
        #   niczego nie zapisuje) - -C dziala tylko przed nazwa podkomendy, bo
        #   nalezy do parsera 'exec', nie 'review' (potwierdzone empirycznie:
        #   'codex exec review -C .' konczy sie bledem "unexpected argument").
        # - PROMPT to argument pozycyjny review'u; '-' czyta niestandardowe
        #   instrukcje przegladu ze stdin, dokladnie jak w trybie 'exec'.
        # - '--skip-git-repo-check' i '-m' review ma we wlasnym zestawie flag.
        # - efort idzie przez to samo '-c model_reasoning_effort=...' co w 'exec' -
        #   review dzieli ten sam mechanizm nadpisywania configu.
        # - BEZ jednego z --uncommitted/--base/--commit LUB instrukcji przegladu
        #   CLI PRZERYWA z bledem "Specify --uncommitted, --base, --commit, or
        #   provide custom review instructions" (zweryfikowane na zywo - nie ma
        #   zadnego domyslnego zakresu). Gdy brief nie zostal podany (brak tresci
        #   do stdin), doklejamy wiec '--uncommitted' - to najlepiej pasuje do
        #   glownego przypadku uzycia (przeglad przed pushem: co jeszcze nie jest
        #   scommitowane) - chyba ze wywolujacy sam poda zakres przez -Passthru.
        # '-s read-only' nalezy do parsera 'exec' i parsuje sie przed 'review'
        # (sprawdzone: 'codex exec -s read-only -C . review --help'). Bez niego
        # obowiazuje globalne sandbox_mode z ~/.codex/config.toml
        # (danger-full-access) - "przeglad niczego nie zapisuje" bylo obietnica
        # modelu, nie piaskownicy (zaobserwowane 2026-09-16).
        $codexArgs = @(
            'exec',
            '-s', 'read-only',
            '-C', $repoFull,
            'review',
            '--skip-git-repo-check',
            '-m', $Model,
            '-c', "model_reasoning_effort=`"$Effort`"",
            '--output-last-message', $codexLastMessagePath
        )
        $passthruHasScope = $Passthru | Where-Object { $_ -in @('--uncommitted', '--base', '--commit') }
        if (-not $needsCodexStdin -and -not $passthruHasScope) {
            $codexArgs += '--uncommitted'
        }
    }
    else {
        $codexArgs = @(
            'exec',
            '-s', $(if ($Access -eq 'read') { 'read-only' } else { $CodexSandbox }),
            '--skip-git-repo-check',
            '-C', $repoFull,
            '-m', $Model,
            '-c', "model_reasoning_effort=`"$Effort`"",
            '--output-last-message', $codexLastMessagePath
        )
    }

    if ($Passthru -and $Passthru.Count -gt 0) {
        $codexArgs += $Passthru
    }
    if ($needsCodexStdin) {
        $codexArgs += '-'
    }

    foreach ($a in $codexArgs) {
        $psi.ArgumentList.Add($a)
    }
}

foreach ($varName in $certVarsToStrip) {
    Write-Verbose "worker-run: usuwam $varName dla procesu potomnego (wskazuje na nieistniejacy plik)."
    $psi.EnvironmentVariables.Remove($varName)
    $removedEnvNames.Add($varName)
}

# Tylko dla procesu potomnego (kolekcja EnvironmentVariables tego jednego
# ProcessStartInfo) - nie ustawiane globalnie w sesji uzytkownika.
$psi.EnvironmentVariables['WORKER_RUN_ACCESS'] = $Access
$addedEnvNames.Add('WORKER_RUN_ACCESS')

# --- Suchy przebieg (-DryRun) ---------------------------------------------------
# Wszystkie walidacje i kontrola limitu Wondera juz przeszly; polecenie jest zlozone.
# Wypisujemy je i konczymy - bez startu procesu, rekordu stanu, logu i 'muse usage'.
# Wartosci zmiennych srodowiskowych NIGDY nie sa wypisywane (tylko nazwa i dlugosc).
if ($DryRun) {
    Write-Host "worker-run: DRYRUN engine=$Engine model=$Model effort=$Effort access=$Access"
    Write-Host "worker-run: DRYRUN console=$Console"
    if ($Engine -eq 'gemini') {
        Write-Host ("worker-run: DRYRUN geminiHost=" + $geminiHostRecord + " geminiPathsTranslated=" + $geminiPathsTranslatedRecord)
    }
    Write-Host "worker-run: DRYRUN FileName=$($psi.FileName)"
    $argIndex = 0
    foreach ($a in $psi.ArgumentList) {
        Write-Host ("worker-run: DRYRUN arg[{0}]={1}" -f $argIndex, $a)
        $argIndex++
    }
    foreach ($envName in $addedEnvNames) {
        Write-Host ("worker-run: DRYRUN env +{0} (dlugosc wartosci {1})" -f $envName, $psi.EnvironmentVariables[$envName].Length)
    }
    foreach ($envName in $removedEnvNames) {
        Write-Host "worker-run: DRYRUN env -$envName"
    }
    exit 0
}

# --- Stan wspoldzielony miedzy try i finally ------------------------------------
$proc = $null
$id = $null
$statePath = $null
$logPath = $null
$startedAtDt = $null
$writer = $null
$outSub = $null
$errSub = $null
$outputQueue = [System.Collections.Concurrent.ConcurrentQueue[string]]::new()
$runError = $null
$exitCode = $null
# Stan trybu 'summary': migawki repo (Before sprzed startu, After po ostatniej
# probie), wynik porownania ($null = brak bloku zmian), tresc ostatniej
# wiadomosci Codexa i wszystkie linie strumienia (zapas raportu).
$repoSnapshotBefore = $null
$repoSnapshotAfter = $null
$repoChanges = $null
$codexLastMessageText = $null
$allStreamLines = [System.Collections.Generic.List[string]]::new()

# Retry po przejsciowym 503 - tylko gemini. Dla spark/codex petla ponizej robi
# dokladnie 1 przebieg (identyczne zachowanie jak przed dodaniem gemini).
$maxAttempts = if ($Engine -eq 'gemini') { 3 } else { 1 }
$retryDelaysSeconds = @(20, 40)

try {
    for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
        if ($attempt -gt 1) {
            # Odczekaj przed ponowieniem - 20 s przed proba 2, 40 s przed proba 3,
            # plus losowe 0-9 s: rownolegle recenzje Gemini trafione ta sama awaria
            # kontroli uprawnien (loadCodeAssist 503, research 2026-09-23) nie
            # ponawiaja wtedy w tej samej sekundzie.
            # Na czas przerwy PID poprzedniej proby jest juz martwy - panel Worker
            # Board uznalby przebieg za przerwany (Stale), ukryl go i dopuscil do
            # sprzatania (zmierzone 2026-09-23). Rekord wskazuje wtedy sam wrapper,
            # zywy przez cala przerwe; nastepna proba nadpisze pid swoim.
            $runningState['pid'] = $PID
            Write-WorkerState -StatePath $statePath -StateObject $runningState
            # Start-Sleep tu jest tez miejscem, w ktorym Ctrl+C przerywa wykonanie.
            Start-Sleep -Seconds ($retryDelaysSeconds[$attempt - 2] + (Get-Random -Minimum 0 -Maximum 10))
        }

        # Migawka repo PRZED startem (tylko proba 1): porownanie z migawka po
        # zakonczeniu daje liste zmian do raportu. Blad nie przerywa przebiegu.
        if ($attempt -eq 1) {
            try {
                $repoSnapshotBefore = Get-RepoSnapshot -Repo $repoFull
            }
            catch {
                $repoSnapshotBefore = $null
                Write-Warning ("worker-run: nie udalo sie zrobic migawki repo przed startem: " + $_.Exception.Message)
            }
        }

        $proc = [System.Diagnostics.Process]::new()
        $proc.StartInfo = $psi
        $proc.EnableRaisingEvents = $true
        $null = $proc.Start()

        if ($attempt -eq 1) {
            $startedAtDt = [DateTime]::UtcNow
            # id: <engine>-<yyyyMMdd-HHmmss>-<pid>. Dla Sparka pid to PID wsl.exe po stronie
            # Windows - to jest to, co panel potrafi sprawdzic i zabic. Dla gemini to pid
            # pierwszej proby - kolejne proby aktualizuja 'pid' w rekordzie, ale 'id' i
            # 'startedAt' zostaja z pierwszej (jeden rekord/log na caly przebieg).
            $id = "$Engine-$($startedAtDt.ToString('yyyyMMdd-HHmmss'))-$($proc.Id)"
            $statePath = Join-Path $stateDir "$id.json"
            $logPath = Join-Path $logDir "$id.log"
            Write-Host ("worker-run: start id={0} engine={1} model={2} effort={3} access={4} log={5}" -f $id, $Engine, $Model, $Effort, $Access, $logPath)
        }

        if ($needsCodexStdin -or $needsGeminiStdin) {
            $proc.StandardInput.Write($briefContent)
            $proc.StandardInput.Close()
        }

        $outSub = Register-ObjectEvent -InputObject $proc -EventName OutputDataReceived -MessageData $outputQueue -Action {
            if ($null -ne $EventArgs.Data) { $Event.MessageData.Enqueue($EventArgs.Data) }
        }
        $errSub = Register-ObjectEvent -InputObject $proc -EventName ErrorDataReceived -MessageData $outputQueue -Action {
            if ($null -ne $EventArgs.Data) { $Event.MessageData.Enqueue('[stderr] ' + $EventArgs.Data) }
        }
        $proc.BeginOutputReadLine()
        $proc.BeginErrorReadLine()

        $runningState = [ordered]@{
            schemaVersion = 1
            id            = $id
            engine        = $Engine
            model         = $Model
            effort        = $Effort
            access        = $Access
            console       = $Console
            title         = $Title
            repo          = $repoFull
            briefPath     = $briefFull
            sessionId     = $sessionId
            workerSessionId = $workerSessionId
            pid           = $proc.Id
            startedAt     = $startedAtDt.ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
            finishedAt    = $null
            exitCode      = $null
            status        = 'running'
            logPath       = $logPath
            # Pola dodane 2026-11-01 (panel je ignoruje, jesli ich nie zna).
            wonderPowod   = $wonderPowodRecord
            museHost      = $museHostRecord
            geminiHost    = $geminiHostRecord
            museUsage     = $museUsage
            # Pola dodane 2026-11-02 dla mechanizmu konta B.
            geminiPowod   = $geminiPowodRecord
            geminiPathsTranslated = $geminiPathsTranslatedRecord
        }
        Write-WorkerState -StatePath $statePath -StateObject $runningState

        if ($attempt -eq 1) {
            $writer = [System.IO.StreamWriter]::new($logPath, $false, [System.Text.UTF8Encoding]::new($false))
            $writer.AutoFlush = $true
        }
        else {
            $separatorLine = "worker-run: ponowienie $attempt/$maxAttempts po 503 (Eligibility check failed)"
            Write-Host $separatorLine
            $writer.WriteLine($separatorLine)
        }

        $attemptLines = [System.Collections.Generic.List[string]]::new()
        $line = $null
        # Petla z Start-Sleep jest miejscem, w ktorym Ctrl+C przerywa wykonanie -
        # PowerShell wstrzymuje Start-Sleep natychmiast i odwija stos do finally.
        while (-not $proc.HasExited) {
            while ($outputQueue.TryDequeue([ref]$line)) {
                if ($Console -eq 'full') { Write-Host $line }
                $writer.WriteLine($line)
                $attemptLines.Add($line)
                $allStreamLines.Add($line)
            }
            Start-Sleep -Milliseconds 150
        }

        # Doczytanie ewentualnych linii, ktore dotarly tuz po zakonczeniu procesu.
        Start-Sleep -Milliseconds 300
        while ($outputQueue.TryDequeue([ref]$line)) {
            if ($Console -eq 'full') { Write-Host $line }
            $writer.WriteLine($line)
            $attemptLines.Add($line)
            $allStreamLines.Add($line)
        }

        if ($outSub) { Unregister-Event -SourceIdentifier $outSub.Name -ErrorAction SilentlyContinue; $outSub = $null }
        if ($errSub) { Unregister-Event -SourceIdentifier $errSub.Name -ErrorAction SilentlyContinue; $errSub = $null }

        # Dla spark/codex zawsze konczymy po 1 probie - identycznie jak przed
        # dodaniem gemini. Retry dotyczy wylacznie gemini po przejsciowym 503.
        if ($Engine -ne 'gemini') { break }

        $attemptExitCode = $null
        try { $attemptExitCode = $proc.ExitCode } catch { $attemptExitCode = $null }
        if ($attemptExitCode -eq 0) { break }
        if ($attempt -ge $maxAttempts) { break }

        $resultEvent = Get-LastGeminiResultEvent -Lines $attemptLines
        $resultPayload = Get-JsonProp $resultEvent 'result'
        $numTurns = Get-JsonProp $resultPayload 'num_turns'
        $numTurnsZero = ($null -ne $resultPayload) -and ($numTurns -eq 0)
        $attemptOutputText = $attemptLines -join "`n"
        $has503 = $attemptOutputText -match [regex]::Escape('Eligibility check failed: UNAVAILABLE (code 503)')

        if (-not ($has503 -and $numTurnsZero)) { break }
        # W przeciwnym razie petla for kontynuuje do nastepnej proby.
    }

    # Migawka repo PO zakonczeniu (po doczytaniu kolejki ostatniej proby) i
    # porownanie z migawka sprzed startu. Tylko normalne wyjscie z petli -
    # przerwanie (Ctrl+C, wyjatek) zostawia $repoChanges rowne $null.
    try {
        $repoSnapshotAfter = Get-RepoSnapshot -Repo $repoFull
    }
    catch {
        $repoSnapshotAfter = $null
        Write-Warning ("worker-run: nie udalo sie zrobic migawki repo po zakonczeniu: " + $_.Exception.Message)
    }
    $repoChanges = Compare-RepoSnapshot -Before $repoSnapshotBefore -After $repoSnapshotAfter

    # Ostatnia wiadomosc Codexa do raportu w trybie 'summary' (UTF-8). Brak
    # pliku (np. wczesna porazka) to nie blad - raport spada na strumien.
    if ($Engine -eq 'codex' -and $codexLastMessagePath) {
        try {
            if (Test-Path -LiteralPath $codexLastMessagePath -PathType Leaf) {
                $codexLastMessageText = [System.IO.File]::ReadAllText($codexLastMessagePath, [System.Text.Encoding]::UTF8)
            }
        }
        catch {
            $codexLastMessageText = $null
        }
    }
}
catch {
    $runError = $_
}
finally {
    if ($outSub) { Unregister-Event -SourceIdentifier $outSub.Name -ErrorAction SilentlyContinue }
    if ($errSub) { Unregister-Event -SourceIdentifier $errSub.Name -ErrorAction SilentlyContinue }
    # Pelna lista zmian na koncu logu (oba tryby konsoli), zanim $writer
    # zostanie zamkniety. Wiersze z prefiksem 'worker-run:' nie myla parserow
    # logu (zdarzenia gemini, 'session id:' codexa, detekcja 429).
    if ($writer -and $null -ne $repoChanges) {
        try {
            $logChangeItems = @($repoChanges)
            $writer.WriteLine(("worker-run: --- zmiany w repo w trakcie przebiegu: {0} ---" -f $logChangeItems.Count))
            foreach ($logChangeEntry in $logChangeItems) {
                $writer.WriteLine("worker-run: $logChangeEntry")
            }
        }
        catch { }
    }
    if ($writer) {
        try { $writer.Close() } catch { }
    }

    # Codex nie ma wlasnego --session-id jak Spark - id watku rollouta trafia
    # tylko do bannera na stderr ('session id: <uuid>'), ktory jest juz w logu
    # dopiero teraz, po zamknieciu $writer. Pierwsze dopasowanie wygrywa.
    if ($Engine -eq 'codex' -and $logPath -and (Test-Path -LiteralPath $logPath -PathType Leaf)) {
        $logText = Get-Content -LiteralPath $logPath -Raw -ErrorAction SilentlyContinue
        if ($logText -and $logText -match '(?m)^\[stderr\] session id: ([0-9a-f-]{36})') {
            $workerSessionId = $Matches[1]
        }
    }

    # Gemini nie ma wlasnego --session-id jak Spark - conversation_id trafia do
    # zdarzen 'init'/'result' na stdout (NDJSON), ktore sa juz w logu dopiero
    # teraz, po zamknieciu $writer.
    #
    # UWAGA - zmierzone na zywo 2026-09-23 (prawdziwy agy, nie hak testowy):
    # zalozenie "probe 503 konczy sie zanim jakakolwiek konwersacja powstanie"
    # jest FALSZYWE. Proba przerwana przejsciowym 503 TEZ emituje wlasny 'init'
    # z WLASNYM conversation_id, zanim natychmiast padnie. "Pierwsze zdarzenie
    # init w logu" (dosl. brzmienie specyfikacji) trafia wiec w nieudana probe,
    # nie w te, ktora faktycznie odpowiedziala i policzyla tokeny. Poprawka:
    # bierzemy conversation_id z OSTATNIEGO zdarzenia 'result' (ono odpowiada
    # za rekord, ktory faktycznie sie liczy), z fallbackiem na pierwsze 'init'
    # w logu, gdy zadne 'result' nigdy nie przyszlo (np. przebieg zabity Ctrl+C
    # przed pierwsza odpowiedzia).
    $geminiLastResult = $null
    if ($Engine -eq 'gemini' -and $logPath -and (Test-Path -LiteralPath $logPath -PathType Leaf)) {
        $geminiLogLines = Get-Content -LiteralPath $logPath -ErrorAction SilentlyContinue
        $geminiLastResult = Get-LastGeminiResultEvent -Lines $geminiLogLines

        $sessionConversationId = Get-JsonProp (Get-JsonProp $geminiLastResult 'result') 'conversation_id'
        if ($sessionConversationId -and $sessionConversationId -match '^[0-9a-f-]{36}$') {
            $workerSessionId = $sessionConversationId
        }
        else {
            $logText = Get-Content -LiteralPath $logPath -Raw -ErrorAction SilentlyContinue
            if ($logText -and $logText -match '"conversation_id":"([0-9a-f-]{36})"') {
                $workerSessionId = $Matches[1]
            }
        }
    }

    $finishedAtDt = [DateTime]::UtcNow
    $status = 'failed'

    if ($proc) {
        if (-not $proc.HasExited) {
            # Proces wciaz dziala mimo wyjscia z petli - wyjatek albo przerwanie Ctrl+C.
            try {
                Stop-Process -Id $proc.Id -Force -ErrorAction Stop
                $proc.WaitForExit(3000) | Out-Null
            }
            catch { }
            $status = 'killed'
            try { $exitCode = $proc.ExitCode } catch { $exitCode = $null }
        }
        else {
            $exitCode = $proc.ExitCode
            $status = if ($exitCode -eq 0) { 'done' } else { 'failed' }
        }
    }

    # Gemini: kontrola wyniku, gdy ostatnia proba wyszla z kodem 0. Kod 3 oznacza
    # pusta ture - proces wyszedl czysto, ale nie ma dowodu, ze cokolwiek
    # odpowiedziano (brak zdarzenia 'result', status != SUCCESS, albo pusta
    # 'response' - np. jedyne narzedzie zostalo odrzucone przez permissions.allow
    # i model nic wiecej nie zwrocil, patrz denied_actions w ostrzezeniu).
    if ($Engine -eq 'gemini' -and $exitCode -eq 0 -and $status -eq 'done') {
        $resultPayload = Get-JsonProp $geminiLastResult 'result'
        $resultStatus = Get-JsonProp $resultPayload 'status'
        $resultResponse = Get-JsonProp $resultPayload 'response'
        $resultError = Get-JsonProp $resultPayload 'error'
        $deniedActions = Get-JsonProp $resultPayload 'denied_actions'

        $statusOk = $resultStatus -eq 'SUCCESS'
        $responseOk = $resultResponse -and ([string]$resultResponse).Trim().Length -gt 0

        if ($null -eq $geminiLastResult -or -not $statusOk -or -not $responseOk) {
            $exitCode = 3
            $status = 'failed'

            $deniedNames = @()
            if ($deniedActions) {
                $deniedNames = @($deniedActions | ForEach-Object { Get-JsonProp $_ 'display_name' })
            }
            $errorLabel = if ($resultError) { $resultError } else { '-' }
            $deniedLabel = if ($deniedNames.Count -gt 0) { $deniedNames -join ', ' } else { '-' }
            Write-Warning "worker-run: gemini zakonczyl ture bez odpowiedzi. blad=$errorLabel odrzucone=$deniedLabel"
        }
    }

    # --- Stan kont Gemini: blokady 429 -----------------------------------------
    # Po ustaleniu koncowego statusu (po kontroli pustej tury), przed zapisem
    # rekordu. Tylko silnik gemini, tylko gdy proces wystartowal i nie -DryRun.
    # Zrodla bledu: result.error ostatniego zdarzenia 'result' + WYLACZNIE linie
    # logu z prefiksem '[stderr]' (zdarzenia stdout, w tym 'response' modelu,
    # ktory moze cytowac takie teksty, nie licza sie). 429: ktores zrodlo
    # zawiera RESOURCE_EXHAUSTED, Individual quota reached albo "error_code":429.
    # Czas resetu z pierwszego Resets in + h/m/s. Done zapisuje lastOkAt
    # i czysci blokade; inne porazki nie zmieniaja sekcji. Zmieniamy WYLACZNIE
    # sekcje swojego konta (helper Update-GeminiKontaSection: muteks, zapis
    # atomowy przez unikalny plik tymczasowy). Blad odczytu/zapisu tylko ostrzega.
    if ($Engine -eq 'gemini' -and -not $DryRun -and $id -and $statePath) {
        $geminiSectionName = $geminiHostRecord
        if ([string]::IsNullOrEmpty($geminiSectionName)) {
            $geminiSectionName = $GeminiHost
        }
        $isWslKontaSection = ($null -ne $geminiSectionName -and $GeminiWslAccounts.ContainsKey($geminiSectionName))
        if ($geminiSectionName -eq 'windows' -or $isWslKontaSection) {
            $geminiAccountLabel = 'A'
            if ($isWslKontaSection) {
                $geminiAccountLabel = $GeminiWslAccounts[$geminiSectionName].Label
            }
            $isDoneForKonta = ($status -eq 'done')
            $kontaResultPayload = Get-JsonProp $geminiLastResult 'result'
            $kontaResultError = Get-JsonProp $kontaResultPayload 'error'
            $kontaResultErrorText = ''
            if ($kontaResultError -is [string]) {
                $kontaResultErrorText = $kontaResultError
            }
            elseif ($null -ne $kontaResultError) {
                $kontaResultErrorText = [string]$kontaResultError
            }
            $kontaLogLines = @()
            if ($logPath -and (Test-Path -LiteralPath $logPath -PathType Leaf)) {
                try {
                    $kontaLogLines = @(Get-Content -LiteralPath $logPath -ErrorAction Stop)
                }
                catch {
                    $kontaLogLines = @()
                }
            }
            $kontaStderrLines = @()
            foreach ($kontaLine in $kontaLogLines) {
                if (([string]$kontaLine).StartsWith('[stderr]')) {
                    $kontaStderrLines += [string]$kontaLine
                }
            }
            $kontaCombined = $kontaResultErrorText + "`n" + ($kontaStderrLines -join "`n")
            $is429 = $false
            if ($kontaCombined.Contains('RESOURCE_EXHAUSTED') -or $kontaCombined.Contains('Individual quota reached') -or $kontaCombined.Contains('"error_code":429')) {
                $is429 = $true
            }
            if ($isDoneForKonta -or $is429) {
                $kontaPath = Join-Path $env:USERPROFILE '.claude\limity\gemini-konta.json'
                $kontaDir = Split-Path -Parent $kontaPath
                $kontaReady = $true
                try {
                    New-Item -ItemType Directory -Force -Path $kontaDir -ErrorAction Stop | Out-Null
                }
                catch {
                    Write-Warning ("worker-run: nie mozna utworzyc katalogu limity: " + $_.Exception.Message)
                    $kontaReady = $false
                }
                if ($kontaReady) {
                    $endIso = $finishedAtDt.ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
                    if ($isDoneForKonta) {
                        Update-GeminiKontaSection -KontaPath $kontaPath -SectionName $geminiSectionName -BuildSection {
                            param($existingSection)
                            [pscustomobject]@{
                                blockedUntil = $null
                                blockedMessage = $null
                                blockedRecordedAt = $null
                                lastOkAt = $endIso
                                lastRunId = $id
                            }
                        }.GetNewClosure()
                    }
                    else {
                        $blockedUntilIso = $null
                        $blockedUntilDt = $null
                        $resetMatch = [regex]::Match($kontaCombined, 'Resets in\s+(?:(\d+)h)?\s*(?:(\d+)m)?\s*(?:(\d+)s)?')
                        $hasTime = $false
                        $rh = 0
                        $rm = 0
                        $rs = 0
                        if ($resetMatch.Success) {
                            if ($resetMatch.Groups[1].Success) {
                                $rh = [int]$resetMatch.Groups[1].Value
                                $hasTime = $true
                            }
                            if ($resetMatch.Groups[2].Success) {
                                $rm = [int]$resetMatch.Groups[2].Value
                                $hasTime = $true
                            }
                            if ($resetMatch.Groups[3].Success) {
                                $rs = [int]$resetMatch.Groups[3].Value
                                $hasTime = $true
                            }
                        }
                        if ($hasTime) {
                            $blockedUntilDt = $finishedAtDt.AddHours($rh).AddMinutes($rm).AddSeconds($rs)
                            $blockedUntilIso = $blockedUntilDt.ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
                        }
                        $blockMsgSource = ''
                        if ($kontaResultErrorText.Contains('RESOURCE_EXHAUSTED') -or $kontaResultErrorText.Contains('Individual quota reached') -or $kontaResultErrorText.Contains('"error_code":429')) {
                            $blockMsgSource = $kontaResultErrorText.Trim()
                        }
                        else {
                            foreach ($ll in $kontaStderrLines) {
                                $lineStr = [string]$ll
                                if ($lineStr.Contains('RESOURCE_EXHAUSTED') -or $lineStr.Contains('Individual quota reached') -or $lineStr.Contains('"error_code":429')) {
                                    $blockMsgSource = $lineStr.Trim()
                                    break
                                }
                            }
                            if ([string]::IsNullOrEmpty($blockMsgSource)) {
                                $blockMsgSource = $kontaResultErrorText.Trim()
                            }
                        }
                        $blockMsg = $blockMsgSource
                        if ($blockMsg.Length -gt 300) {
                            $blockMsg = $blockMsg.Substring(0, 300)
                        }
                        Update-GeminiKontaSection -KontaPath $kontaPath -SectionName $geminiSectionName -BuildSection {
                            param($existingSection)
                            # GetNewClosure() tworzy osobny zakres modulu, w ktorym funkcje skryptu
                            # (np. Get-JsonProp) nie sa widoczne, wiec wlasciwosc czytamy wprost.
                            $existingLastOkRaw = $null
                            if ($null -ne $existingSection) {
                                $lastOkProp = $existingSection.PSObject.Properties['lastOkAt']
                                if ($null -ne $lastOkProp) { $existingLastOkRaw = $lastOkProp.Value }
                            }
                            $existingLastOk = $null
                            if ($existingLastOkRaw -is [DateTime]) {
                                $existingLastOk = $existingLastOkRaw.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
                            }
                            elseif ($existingLastOkRaw -is [string] -and -not [string]::IsNullOrWhiteSpace($existingLastOkRaw)) {
                                $existingLastOk = $existingLastOkRaw
                            }
                            [pscustomobject]@{
                                blockedUntil = $blockedUntilIso
                                blockedMessage = $blockMsg
                                blockedRecordedAt = $endIso
                                lastOkAt = $existingLastOk
                                lastRunId = $id
                            }
                        }.GetNewClosure()
                        if ($null -ne $blockedUntilDt) {
                            $localHm = $blockedUntilDt.ToLocalTime().ToString('HH:mm')
                            Write-Host ("worker-run: konto Gemini " + $geminiAccountLabel + ": 429, blokada do " + $localHm)
                        }
                        else {
                            Write-Host ("worker-run: konto Gemini " + $geminiAccountLabel + ": 429 bez czasu resetu")
                        }
                    }
                }
            }
        }
    }

    if ($id -and $statePath) {
        $finalState = [ordered]@{
            schemaVersion = 1
            id            = $id
            engine        = $Engine
            model         = $Model
            effort        = $Effort
            access        = $Access
            console       = $Console
            title         = $Title
            repo          = $repoFull
            briefPath     = $briefFull
            sessionId     = $sessionId
            workerSessionId = $workerSessionId
            pid           = $proc.Id
            startedAt     = $startedAtDt.ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
            finishedAt    = $finishedAtDt.ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
            exitCode      = $exitCode
            status        = $status
            logPath       = $logPath
            # Pola dodane 2026-11-01 (panel je ignoruje, jesli ich nie zna).
            wonderPowod   = $wonderPowodRecord
            museHost      = $museHostRecord
            geminiHost    = $geminiHostRecord
            museUsage     = $museUsage
            # Pola dodane 2026-11-02 dla mechanizmu konta B.
            geminiPowod   = $geminiPowodRecord
            geminiPathsTranslated = $geminiPathsTranslatedRecord
        }
        Write-WorkerState -StatePath $statePath -StateObject $finalState

        $duration = $finishedAtDt - $startedAtDt
        $workerLabel = if ($workerSessionId) { $workerSessionId } else { '-' }
        if ($Console -eq 'summary') {
            $summaryResultText = $null
            if ($Engine -eq 'gemini') {
                $summaryResultPayload = Get-JsonProp $geminiLastResult 'result'
                $summaryResponseRaw = Get-JsonProp $summaryResultPayload 'response'
                if ($null -ne $summaryResponseRaw) {
                    $summaryResponseString = [string]$summaryResponseRaw
                    if (-not [string]::IsNullOrWhiteSpace($summaryResponseString)) {
                        $summaryResultText = $summaryResponseString
                    }
                }
            }
            $summaryStreamLines = @()
            if ($null -ne $allStreamLines) {
                $summaryStreamLines = $allStreamLines.ToArray()
            }
            # Write-WorkerConsoleSummary nigdy nie rzuca - blad podsumowania
            # daje jedna linie z komunikatem, a linia koncowa i kod wyjscia
            # zostaja bez zmian.
            Write-WorkerConsoleSummary -Engine $Engine -Access $Access -Lines $summaryStreamLines -LastMessageText $codexLastMessageText -ResultText $summaryResultText -Changes $repoChanges -LogPath $logPath -RunStatus $status
        }
        Write-Host ("worker-run: id={0} status={1} czas={2:N1}s log={3} worker={4}" -f $id, $status, $duration.TotalSeconds, $logPath, $workerLabel)
    }
    elseif ($runError) {
        Write-Error "worker-run: proces nie zostal uruchomiony: $($runError.Exception.Message)"
    }
}

if (-not $id -and $runError) {
    exit 1
}
# Skrypt wymaga PowerShell 7.5+ (patrz #requires na gorze pliku).
if ($null -eq $exitCode) { exit 1 } else { exit $exitCode }
