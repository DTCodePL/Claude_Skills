# Testy worker-console.ps1 i trybu -Console wrappera - samodzielny skrypt pwsh,
# bez Pestera.
# Uruchomienie: pwsh -NoProfile -File worker-run-console.tests.ps1
# Funkcje format/migawki sa testowane wprost; worker-run.ps1 tylko z -DryRun
# (USERPROFILE ustawiony na swiezy katalog w $env:TEMP). Git (init, commit,
# add, config, restore, mv - i status przez Get-RepoSnapshot) jest uruchamiany
# WYLACZNIE w tymczasowym repo testow. Katalog jest sprzatany na koncu.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'worker-console.ps1')
$workerRun = Join-Path $PSScriptRoot 'worker-run.ps1'

$script:total = 0
$script:passed = 0
$script:failures = [System.Collections.Generic.List[string]]::new()

function Assert-Equal {
    param([string]$Name, $Expected, $Actual)
    $script:total++
    if ($Expected -eq $Actual) {
        $script:passed++
    }
    else {
        $script:failures.Add("$Name : oczekiwano '$Expected', jest '$Actual'")
    }
}

function Assert-True {
    param([string]$Name, [bool]$Condition, [string]$Detail = '')
    $script:total++
    if ($Condition) {
        $script:passed++
    }
    else {
        $msg = $Name
        if ($Detail) { $msg += " : $Detail" }
        $script:failures.Add($msg)
    }
}

# Uruchomienie wrappera jako procesu potomnego; zwraca ExitCode i Output
# (stdout+stderr+warnings jako jeden tekst).
function Invoke-Worker {
    param([string[]]$WorkerArgs)
    $out = & pwsh -NoProfile -File $workerRun @WorkerArgs *>&1 | Out-String
    return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = $out }
}

# Wartosci 'DRYRUN arg[N]=...' w kolejnosci.
function Get-DryRunArgValues {
    param([string]$Output)
    $values = [System.Collections.Generic.List[string]]::new()
    foreach ($line in ($Output -split "`r?`n")) {
        if ($line -match 'DRYRUN arg\[\d+\]=(.*)$') { $values.Add($Matches[1]) }
    }
    return $values
}

# Git WYLACZNIE w katalogu testow ($Dir); przy niezerowym exicie rzuca.
function Invoke-TestGit {
    param(
        [string]$Dir,
        [string[]]$GitArgs
    )
    $null = & git -C $Dir @GitArgs 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "git -C <test> $($GitArgs -join ' ') zakonczyl sie exit $LASTEXITCODE"
    }
}

$testRoot = Join-Path $env:TEMP ('console-tests-' + [Guid]::NewGuid().ToString('N'))
$origUserProfile = $env:USERPROFILE

try {
    New-Item -ItemType Directory -Force -Path $testRoot | Out-Null
    $env:USERPROFILE = $testRoot
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)

    # --- 1. Format: codex z LastMessageText (strumien ignorowany) ---------------
    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines @('stream jeden', 'stream dwa') -LastMessageText "pierwsza`ndruga" -Changes $null -LogPath 'C:\logi\x.log'
    Assert-Equal 'codex msg naglowek' 'worker-run: --- raport workera (ostatnia wiadomosc) ---' $r[0]
    Assert-Equal 'codex msg wiersz1' 'pierwsza' $r[1]
    Assert-Equal 'codex msg wiersz2' 'druga' $r[2]
    Assert-Equal 'codex msg stopka' 'worker-run: pelny log: C:\logi\x.log' $r[$r.Count - 1]
    Assert-Equal 'codex msg liczba' 4 $r.Count
    Assert-True 'codex msg bez strumienia' (($r -join '|') -notlike '*stream*') ($r -join '|')

    # --- 2. Format: codex bez LastMessageText (ostatnie niepuste linie) ---------
    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines @('a', '', '   ', 'b') -Changes $null -LogPath 'L'
    Assert-Equal 'codex stream calosc' 'worker-run: --- raport workera (strumien, 2 linii) ---|a|b|worker-run: pelny log: L' ($r -join '|')
    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines @('s1') -LastMessageText '   ' -Changes $null -LogPath 'L'
    Assert-Equal 'codex biala wiadomosc -> strumien' 'worker-run: --- raport workera (strumien, 1 linii) ---' $r[0]

    # --- 3. Format: uciecie strumienia 250 linii ze srodka (160+40, K = 50) ---
    $lines250 = 1..250 | ForEach-Object { "linia $_" }
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines $lines250 -Changes $null -LogPath 'C:\l\x.log'
    Assert-Equal 'uciecie naglowek' 'worker-run: --- raport workera (strumien, 250 linii) ---' $r[0]
    Assert-Equal 'uciecie pierwsza' 'linia 1' $r[1]
    Assert-Equal 'uciecie koniec glowy' 'linia 160' $r[160]
    Assert-Equal 'uciecie linia' 'worker-run: (pominieto 50 linii ze srodka raportu; pelny log: C:\l\x.log)' $r[161]
    Assert-Equal 'uciecie poczatek ogona' 'linia 211' $r[162]
    Assert-Equal 'uciecie ostatnia tresc' 'linia 250' $r[$r.Count - 2]
    Assert-Equal 'uciecie stopka' 'worker-run: pelny log: C:\l\x.log' $r[$r.Count - 1]
    Assert-Equal 'uciecie liczba' 203 $r.Count

    # --- 3b. Format: uciecie LastMessageText (K = 7 przy MaxReportLines 3) ------
    # Przy MaxReportLines 3 podzial glowa:ogon 4:1 daje 2+1.
    $msg10 = (1..10 | ForEach-Object { "m$_" }) -join "`n"
    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines @('x') -LastMessageText $msg10 -Changes $null -LogPath 'L' -MaxReportLines 3
    Assert-Equal 'uciecie msg naglowek' 'worker-run: --- raport workera (ostatnia wiadomosc) ---' $r[0]
    Assert-Equal 'uciecie msg glowa' 'm1|m2' ($r[1..2] -join '|')
    Assert-Equal 'uciecie msg linia' 'worker-run: (pominieto 7 linii ze srodka raportu; pelny log: L)' $r[3]
    Assert-Equal 'uciecie msg ogon' 'm10' $r[4]

    # --- 3c. Format: raport 200-liniowy pokazuje sie w calosci ------------------
    $lines200 = 1..200 | ForEach-Object { "linia $_" }
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines $lines200 -Changes $null -LogPath 'C:\l\x.log'
    Assert-Equal 'caly naglowek' 'worker-run: --- raport workera (strumien, 200 linii) ---' $r[0]
    Assert-Equal 'caly pierwsza' 'linia 1' $r[1]
    Assert-Equal 'caly ostatnia tresc' 'linia 200' $r[$r.Count - 2]
    Assert-Equal 'caly stopka' 'worker-run: pelny log: C:\l\x.log' $r[$r.Count - 1]
    Assert-Equal 'caly liczba' 202 $r.Count
    Assert-Equal 'caly bez pominiencia' 0 (@($r | Where-Object { $_ -like '*pominieto*' }).Count)

    # --- 4. Format: puste wyjscie ----------------------------------------------
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @() -Changes $null -LogPath 'L'
    Assert-Equal 'puste calosc' 'worker-run: (brak wyjscia workera)|worker-run: pelny log: L' ($r -join '|')
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('', '   ') -Changes $null -LogPath 'L'
    Assert-Equal 'puste biale calosc' 'worker-run: (brak wyjscia workera)|worker-run: pelny log: L' ($r -join '|')
    $r = Format-WorkerConsoleSummary -Engine codex -Access write -LastMessageText '' -Changes $null -LogPath 'L'
    Assert-Equal 'puste codex bez linii' 'worker-run: (brak wyjscia workera)|worker-run: pelny log: L' ($r -join '|')

    # --- 5. Format: MaxChangeLines z linia +M -----------------------------------
    $changes35 = 1..35 | ForEach-Object { "nowy plik$_.txt" }
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('s') -Changes $changes35 -LogPath 'L'
    Assert-Equal 'zmiany naglowek' 'worker-run: --- zmiany w repo w trakcie przebiegu: 35 ---' $r[2]
    Assert-Equal 'zmiany pierwsza' 'worker-run: nowy plik1.txt' $r[3]
    Assert-Equal 'zmiany 30' 'worker-run: nowy plik30.txt' $r[32]
    Assert-Equal 'zmiany +M' 'worker-run: (+5 kolejnych, pelna lista w logu)' $r[33]
    Assert-Equal 'zmiany stopka' 'worker-run: pelny log: L' $r[34]
    Assert-Equal 'zmiany liczba' 35 $r.Count
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('s') -Changes @('nowy a', 'nowy b', 'nowy c') -LogPath 'L' -MaxChangeLines 2
    Assert-True 'zmiany custom +M' ($r -contains 'worker-run: (+1 kolejnych, pelna lista w logu)') ($r -join '|')
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('s') -Changes @('nowy a') -LogPath 'L'
    Assert-Equal 'zmiany rowne limit bez +M' 0 (@($r | Where-Object { $_ -like 'worker-run: (+*' }).Count)

    # --- 6. Format: ostrzezenie read / brak przy write / brak przy pustej ------
    $r = Format-WorkerConsoleSummary -Engine spark -Access read -Lines @('s') -Changes @('zmieniony a.txt') -LogPath 'L'
    Assert-Equal 'read ostrzezenie' 'worker-run: UWAGA: przebieg tylko do odczytu, a pliki w repo sie zmienily (moze to byc praca innego procesu)' $r[2]
    Assert-Equal 'read naglowek po' 'worker-run: --- zmiany w repo w trakcie przebiegu: 1 ---' $r[3]
    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('s') -Changes @('zmieniony a.txt') -LogPath 'L'
    Assert-Equal 'write bez ostrzezenia' 0 (@($r | Where-Object { $_ -like '*UWAGA*' }).Count)
    $r = Format-WorkerConsoleSummary -Engine spark -Access read -Lines @('s') -Changes @() -LogPath 'L'
    Assert-Equal 'read pusta bez ostrzezenia' 0 (@($r | Where-Object { $_ -like '*UWAGA*' }).Count)
    Assert-True 'read pusta naglowek 0' ($r -contains 'worker-run: --- zmiany w repo w trakcie przebiegu: 0 ---') ($r -join '|')

    # --- 7. Format: Changes = $null (brak bloku) --------------------------------
    $r = Format-WorkerConsoleSummary -Engine spark -Access read -Lines @('s') -Changes $null -LogPath 'L'
    Assert-Equal 'null calosc' 'worker-run: --- raport workera (strumien, 1 linii) ---|s|worker-run: pelny log: L' ($r -join '|')
    $r = Format-WorkerConsoleSummary -Engine spark -Access read -Lines @('s') -LogPath 'L'
    Assert-Equal 'pominiete calosc' 'worker-run: --- raport workera (strumien, 1 linii) ---|s|worker-run: pelny log: L' ($r -join '|')

    # --- 8. Format: gemini bierze tekst wyniku (zrodlo 'wynik') -----------------
    # Probka zdarzen w ksztalcie czytanym przez Get-LastGeminiResultEvent
    # w worker-run.ps1 (prefiks '[stderr] ' jest zdejmowany przed parsowaniem
    # JSON; marker '"event":"result"').
    $cid = [Guid]::NewGuid().ToString()
    $sampleLines = @(
        ('{"event":"init","conversation_id":"' + $cid + '"}'),
        'jakis szum nie-json',
        ('[stderr] {"event":"result","result":{"status":"SUCCESS","response":"odpowiedz modelu","conversation_id":"' + $cid + '","num_turns":1}}')
    )
    Assert-True 'gemini probka pasuje do prefiltru result' ($sampleLines[2] -match '"event"\s*:\s*"result"') $sampleLines[2]
    $parsedSample = ($sampleLines[2] -replace '^\[stderr\] ', '') | ConvertFrom-Json
    Assert-Equal 'gemini probka status' 'SUCCESS' $parsedSample.result.status
    $r = Format-WorkerConsoleSummary -Engine gemini -Access read -Lines $sampleLines -ResultText $parsedSample.result.response -Changes $null -LogPath 'L'
    Assert-Equal 'gemini naglowek' 'worker-run: --- raport workera (wynik) ---' $r[0]
    Assert-Equal 'gemini tresc' 'odpowiedz modelu' $r[1]
    Assert-True 'gemini bez strumienia' (($r -join '|') -notlike '*szum*') ($r -join '|')
    $r = Format-WorkerConsoleSummary -Engine gemini -Access read -Lines $sampleLines -Changes $null -LogPath 'L'
    Assert-Equal 'gemini fallback' 'worker-run: --- raport workera (strumien, 3 linii) ---' $r[0]

    # --- 9. Migawka: brak gita rzuca; nie-repo i brak katalogu daja $null ------
    $origPath = $env:PATH
    try {
        $env:PATH = $testRoot
        $threwNoGit = $false
        try { $null = Get-RepoSnapshot -Repo $testRoot } catch { $threwNoGit = $true }
        Assert-True 'brak git rzuca' $threwNoGit ''
    }
    finally {
        $env:PATH = $origPath
    }
    $gitOk = $null -ne (Get-Command git -CommandType Application -ErrorAction SilentlyContinue)
    if (-not $gitOk) {
        Assert-True 'git dostepny (reszta testow migawek wymaga git)' $false 'git nie znaleziony w PATH'
    }
    else {
        $plainDir = Join-Path $testRoot 'nie-repo'
        New-Item -ItemType Directory -Force -Path $plainDir | Out-Null
        Assert-True 'nie-repo null' ($null -eq (Get-RepoSnapshot -Repo $plainDir)) ''
        Assert-True 'brak katalogu null' ($null -eq (Get-RepoSnapshot -Repo (Join-Path $testRoot 'nie-ma'))) ''

        # --- 10. Migawki Before/After na tymczasowym repo ----------------------
        $repo = Join-Path $testRoot 'repo'
        New-Item -ItemType Directory -Force -Path $repo | Out-Null
        Invoke-TestGit $repo @('init', '-q')
        Invoke-TestGit $repo @('config', 'user.email', 'test@example.com')
        Invoke-TestGit $repo @('config', 'user.name', 'Test')
        Invoke-TestGit $repo @('config', 'commit.gpgsign', 'false')
        foreach ($f in @('A.txt', 'B.txt', 'D.txt', 'E.txt', 'F.txt', 'G.txt')) {
            [System.IO.File]::WriteAllText((Join-Path $repo $f), "v1 $f", $utf8NoBom)
        }
        Invoke-TestGit $repo @('add', '-A')
        Invoke-TestGit $repo @('commit', '-q', '-m', 'init')

        $cleanSnap = Get-RepoSnapshot -Repo $repo
        Assert-True 'czyste nie null' ($null -ne $cleanSnap) ''
        Assert-Equal 'czyste count' 0 $cleanSnap.Count

        # Zmiany PRZED migawka Before: A (potem nietkniety), E (potem
        # przywrocony), F (potem zmieniony znowu).
        [System.IO.File]::WriteAllText((Join-Path $repo 'A.txt'), 'v1 A.txt +przed', $utf8NoBom)
        [System.IO.File]::WriteAllText((Join-Path $repo 'E.txt'), 'v1 E.txt +przed', $utf8NoBom)
        [System.IO.File]::WriteAllText((Join-Path $repo 'F.txt'), 'v1 F.txt +przed', $utf8NoBom)
        $before = Get-RepoSnapshot -Repo $repo
        Assert-Equal 'before count' 3 $before.Count
        Assert-True 'before klucze' ($before.ContainsKey('A.txt') -and $before.ContainsKey('E.txt') -and $before.ContainsKey('F.txt')) ($before.Keys -join ',')
        Assert-True 'before hash hex' ($before['A.txt'].Hash -match '^[0-9a-f]{64}$') $before['A.txt'].Hash
        Assert-Equal 'before status XY' ' M' $before['A.txt'].Status

        # Zmiany PO migawce Before: B (czysty->brudny), C (nowy), D (usuniety),
        # E (przywrocony), F (nowy hash), G (rename przez git mv).
        [System.IO.File]::WriteAllText((Join-Path $repo 'B.txt'), 'v1 B.txt +po', $utf8NoBom)
        [System.IO.File]::WriteAllText((Join-Path $repo 'C.txt'), 'nowy C', $utf8NoBom)
        Remove-Item -LiteralPath (Join-Path $repo 'D.txt') -Force
        Invoke-TestGit $repo @('restore', 'E.txt')
        [System.IO.File]::WriteAllText((Join-Path $repo 'F.txt'), 'v1 F.txt +po', $utf8NoBom)
        Invoke-TestGit $repo @('mv', 'G.txt', 'G2.txt')
        $after = Get-RepoSnapshot -Repo $repo
        Assert-True 'after D usuniety' ($after['D.txt'].Hash -eq '<usuniety>') $after['D.txt'].Hash
        Assert-Equal 'after D status' ' D' $after['D.txt'].Status
        Assert-True 'after rename obie' ($after.ContainsKey('G2.txt') -and $after.ContainsKey('G.txt')) ($after.Keys -join ',')
        Assert-True 'after stara rename usunieta' ($after['G.txt'].Hash -eq '<usuniety>') $after['G.txt'].Hash
        Assert-Equal 'after C status' '??' $after['C.txt'].Status
        Assert-Equal 'after G2 status' 'R ' $after['G2.txt'].Status
        Assert-True 'after E brak' (-not $after.ContainsKey('E.txt')) ($after.Keys -join ',')
        Assert-True 'after C hash' ($after['C.txt'].Hash -match '^[0-9a-f]{64}$') $after['C.txt'].Hash

        $c = Compare-RepoSnapshot -Before $before -After $after
        $expected = @('zmieniony B.txt', 'nowy C.txt', 'usuniety D.txt', 'usuniety G.txt', 'nowy G2.txt', 'zmieniony F.txt', 'wrocil do HEAD E.txt') | Sort-Object
        Assert-Equal 'diff calosc' ($expected -join '|') ($c -join '|')
        Assert-Equal 'diff liczba' 7 $c.Count
        Assert-True 'diff bez A' (($c -join '|') -notlike '*A.txt*') ($c -join '|')
        Assert-True 'git mv cel nowy' ($c -contains 'nowy G2.txt') ($c -join '|')
        Assert-True 'git mv zrodlo usuniete' ($c -contains 'usuniety G.txt') ($c -join '|')

        # --- 10b. Etykiety: osobny przypadek na kazdy wiersz tabeli ------------
        $repo2 = Join-Path $testRoot 'repo-etykiety'
        New-Item -ItemType Directory -Force -Path $repo2 | Out-Null
        Invoke-TestGit $repo2 @('init', '-q')
        Invoke-TestGit $repo2 @('config', 'user.email', 'test@example.com')
        Invoke-TestGit $repo2 @('config', 'user.name', 'Test')
        Invoke-TestGit $repo2 @('config', 'commit.gpgsign', 'false')
        foreach ($f in @('mod-clean.txt', 'mod-twice.txt', 'mod-then-del.txt', 'mod-then-restore.txt', 'del-during.txt')) {
            [System.IO.File]::WriteAllText((Join-Path $repo2 $f), "v1 $f", $utf8NoBom)
        }
        Invoke-TestGit $repo2 @('add', '-A')
        Invoke-TestGit $repo2 @('commit', '-q', '-m', 'init')
        [System.IO.File]::WriteAllText((Join-Path $repo2 'mod-twice.txt'), 'v-przed', $utf8NoBom)
        [System.IO.File]::WriteAllText((Join-Path $repo2 'mod-then-del.txt'), 'v-przed', $utf8NoBom)
        [System.IO.File]::WriteAllText((Join-Path $repo2 'mod-then-restore.txt'), 'v-przed', $utf8NoBom)
        $before2 = Get-RepoSnapshot -Repo $repo2
        Assert-Equal 'etykiety before count' 3 $before2.Count
        [System.IO.File]::WriteAllText((Join-Path $repo2 'mod-clean.txt'), 'v-po', $utf8NoBom)
        [System.IO.File]::WriteAllText((Join-Path $repo2 'untracked-new.txt'), 'nowy nieindexowany', $utf8NoBom)
        [System.IO.File]::WriteAllText((Join-Path $repo2 'staged-new.txt'), 'nowy do indexu', $utf8NoBom)
        Invoke-TestGit $repo2 @('add', 'staged-new.txt')
        Remove-Item -LiteralPath (Join-Path $repo2 'del-during.txt') -Force
        [System.IO.File]::WriteAllText((Join-Path $repo2 'mod-twice.txt'), 'v-po', $utf8NoBom)
        Remove-Item -LiteralPath (Join-Path $repo2 'mod-then-del.txt') -Force
        Invoke-TestGit $repo2 @('restore', 'mod-then-restore.txt')
        $after2 = Get-RepoSnapshot -Repo $repo2
        Assert-Equal 'etykiety status ??' '??' $after2['untracked-new.txt'].Status
        Assert-Equal 'etykiety status A' 'A ' $after2['staged-new.txt'].Status
        $c2 = Compare-RepoSnapshot -Before $before2 -After $after2
        Assert-True 'etykieta nowy ??' ($c2 -contains 'nowy untracked-new.txt') ($c2 -join '|')
        Assert-True 'etykieta nowy A' ($c2 -contains 'nowy staged-new.txt') ($c2 -join '|')
        Assert-True 'etykieta usuniety tylko-after' ($c2 -contains 'usuniety del-during.txt') ($c2 -join '|')
        Assert-True 'etykieta zmieniony czysty-przed' ($c2 -contains 'zmieniony mod-clean.txt') ($c2 -join '|')
        Assert-True 'etykieta zmieniony oba' ($c2 -contains 'zmieniony mod-twice.txt') ($c2 -join '|')
        Assert-True 'etykieta usuniety oba' ($c2 -contains 'usuniety mod-then-del.txt') ($c2 -join '|')
        Assert-True 'etykieta wrocil do HEAD' ($c2 -contains 'wrocil do HEAD mod-then-restore.txt') ($c2 -join '|')
        $expected2 = @('nowy untracked-new.txt', 'nowy staged-new.txt', 'usuniety del-during.txt', 'zmieniony mod-clean.txt', 'zmieniony mod-twice.txt', 'usuniety mod-then-del.txt', 'wrocil do HEAD mod-then-restore.txt') | Sort-Object
        Assert-Equal 'etykiety calosc' ($expected2 -join '|') ($c2 -join '|')
        Assert-Equal 'etykiety liczba' 7 $c2.Count

        # --- 11. Compare: $null -> $null; puste -> pusta lista -----------------
        Assert-True 'compare null null' ($null -eq (Compare-RepoSnapshot -Before $null -After $null)) ''
        Assert-True 'compare dict null' ($null -eq (Compare-RepoSnapshot -Before @{} -After $null)) ''
        Assert-True 'compare null dict' ($null -eq (Compare-RepoSnapshot -Before $null -After @{})) ''
        $emptyChanges = Compare-RepoSnapshot -Before @{} -After @{}
        Assert-True 'compare puste nie null' ($null -ne $emptyChanges) ''
        Assert-Equal 'compare puste count' 0 $emptyChanges.Count
        $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('s') -Changes $emptyChanges -LogPath 'L'
        Assert-True 'compare puste naglowek 0' ($r -contains 'worker-run: --- zmiany w repo w trakcie przebiegu: 0 ---') ($r -join '|')
    }

    # --- 12. DryRun: codex summary/full/dowolny + review + spark + blad --------
    $brief = Join-Path $testRoot 'brief.md'
    [System.IO.File]::WriteAllText($brief, 'Test brief.', $utf8NoBom)
    $repoDir = Join-Path $testRoot 'repo-dry'
    New-Item -ItemType Directory -Force -Path $repoDir | Out-Null

    $r = Invoke-Worker @('-Engine', 'codex', '-Title', 'T', '-BriefFile', $brief, '-Repo', $repoDir, '-Console', 'summary', '-DryRun')
    Assert-Equal 'codex summary exit' 0 $r.ExitCode
    Assert-True 'codex summary flaga' ($r.Output.Contains('--output-last-message')) $r.Output
    Assert-True 'codex summary console' ($r.Output.Contains('DRYRUN console=summary')) $r.Output
    $vals = Get-DryRunArgValues -Output $r.Output
    $flagIdx = $vals.IndexOf('--output-last-message')
    $flagVal = if ($flagIdx -ge 0 -and ($flagIdx + 1) -lt $vals.Count) { $vals[$flagIdx + 1] } else { '<brak>' }
    Assert-True 'codex summary wartosc last' ($flagVal.EndsWith('.last.txt')) $flagVal

    $r = Invoke-Worker @('-Engine', 'codex', '-Title', 'T', '-BriefFile', $brief, '-Repo', $repoDir, '-DryRun')
    Assert-Equal 'codex domyslne exit' 0 $r.ExitCode
    Assert-True 'codex domyslne console' ($r.Output.Contains('DRYRUN console=summary')) $r.Output
    Assert-True 'codex domyslne flaga' ($r.Output.Contains('--output-last-message')) $r.Output

    $r = Invoke-Worker @('-Engine', 'codex', '-Title', 'T', '-BriefFile', $brief, '-Repo', $repoDir, '-Console', 'full', '-DryRun')
    Assert-Equal 'codex full exit' 0 $r.ExitCode
    Assert-True 'codex full flaga' ($r.Output.Contains('--output-last-message')) $r.Output
    Assert-True 'codex full console' ($r.Output.Contains('DRYRUN console=full')) $r.Output

    $r = Invoke-Worker @('-Engine', 'codex', '-Mode', 'review', '-Repo', $repoDir, '-DryRun')
    Assert-Equal 'review exit' 0 $r.ExitCode
    Assert-True 'review flaga' ($r.Output.Contains('--output-last-message')) $r.Output
    $vals = Get-DryRunArgValues -Output $r.Output
    Assert-True 'review flaga za review' ($vals.IndexOf('--output-last-message') -gt $vals.IndexOf('review')) ($vals -join ' ')

    $r = Invoke-Worker @('-Engine', 'spark', '-Title', 'T', '-BriefFile', $brief, '-Repo', $repoDir, '-DryRun')
    Assert-Equal 'spark exit' 0 $r.ExitCode
    Assert-True 'spark bez flagi' (-not $r.Output.Contains('--output-last-message')) $r.Output
    Assert-True 'spark console' ($r.Output.Contains('DRYRUN console=summary')) $r.Output

    $r = Invoke-Worker @('-Engine', 'codex', '-Title', 'T', '-BriefFile', $brief, '-Repo', $repoDir, '-Console', 'bogus', '-DryRun')
    Assert-Equal 'bogus exit' 1 $r.ExitCode
    Assert-True 'bogus komunikat' ($r.Output.Contains('Console')) $r.Output

    # --- 13. Format: ogon strumienia przy nieudanym przebiegu ------------------
    # 32 niepuste linie (w tym dwie z '[stderr]') + puste -> ogon = ostatnie 20.
    $streamTail = @('[stderr] start')
    $streamTail += 1..30 | ForEach-Object { "s$_" }
    $streamTail += @('', '   ', '[stderr] blad krytyczny')
    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines $streamTail -LastMessageText "raport1`nraport2" -Changes $null -LogPath 'L' -RunStatus failed
    $tailIdx = [array]::IndexOf($r, 'worker-run: ostatnie linie strumienia (przebieg nieudany):')
    Assert-Equal 'failed codex naglowek' 'worker-run: --- raport workera (ostatnia wiadomosc) ---' $r[0]
    Assert-True 'failed codex ogon jest' ($tailIdx -ge 0) ($r -join '|')
    $expectedTail = ((12..30 | ForEach-Object { "s$_" }) + @('[stderr] blad krytyczny')) -join '|'
    $actualTail = ($r[($tailIdx + 1)..($r.Count - 2)] -join '|')
    Assert-Equal 'failed codex ogon 20' $expectedTail $actualTail
    Assert-Equal 'failed codex stopka' 'worker-run: pelny log: L' $r[$r.Count - 1]
    Assert-Equal 'failed codex liczba' 25 $r.Count

    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines @('s1') -LastMessageText 'mm' -Changes $null -LogPath 'L' -RunStatus done
    Assert-Equal 'done bez ogona' 'worker-run: --- raport workera (ostatnia wiadomosc) ---|mm|worker-run: pelny log: L' ($r -join '|')

    $r = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('a', '', '[stderr] e', 'b') -Changes $null -LogPath 'L' -RunStatus failed
    Assert-Equal 'failed strumien calosc' 'worker-run: --- raport workera (strumien, 3 linii) ---|a|[stderr] e|b|worker-run: pelny log: L' ($r -join '|')
    Assert-Equal 'failed strumien bez ogona' 0 (@($r | Where-Object { $_ -like '*ostatnie linie strumienia*' }).Count)

    $r = Format-WorkerConsoleSummary -Engine gemini -Access read -Lines @('g1', 'g2') -ResultText 'wynik-m' -Changes $null -LogPath 'L' -RunStatus failed
    Assert-Equal 'failed gemini calosc' 'worker-run: --- raport workera (wynik) ---|wynik-m|worker-run: ostatnie linie strumienia (przebieg nieudany):|g1|g2|worker-run: pelny log: L' ($r -join '|')
    $r = Format-WorkerConsoleSummary -Engine gemini -Access read -Lines @('g1') -Changes $null -LogPath 'L' -RunStatus failed
    Assert-True 'failed gemini fallback bez ogona' ($r -notcontains 'worker-run: ostatnie linie strumienia (przebieg nieudany):') ($r -join '|')

    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines @() -Changes $null -LogPath 'L' -RunStatus failed
    Assert-Equal 'failed brak bez ogona' 'worker-run: (brak wyjscia workera)|worker-run: pelny log: L' ($r -join '|')

    $r = Format-WorkerConsoleSummary -Engine codex -Access write -Lines @('k1') -LastMessageText 'km' -Changes $null -LogPath 'L' -RunStatus killed
    Assert-True 'killed ogon jest' ($r -contains 'worker-run: ostatnie linie strumienia (przebieg nieudany):') ($r -join '|')

    # --- 14. Compare: X = R/C syntetycznie (bez gita) --------------------------
    $beforeEmpty = @{}
    $cR = Compare-RepoSnapshot -Before $beforeEmpty -After @{ 'cel.txt' = [pscustomobject]@{ Hash = ('a' * 64); Status = 'R ' } }
    Assert-Equal 'syntetyk R nowy' 'nowy cel.txt' ($cR -join '|')
    $cRDel = Compare-RepoSnapshot -Before $beforeEmpty -After @{ 'stara.txt' = [pscustomobject]@{ Hash = '<usuniety>'; Status = 'R ' } }
    Assert-Equal 'syntetyk R usuniety' 'usuniety stara.txt' ($cRDel -join '|')
    $cC = Compare-RepoSnapshot -Before $beforeEmpty -After @{ 'kopia.txt' = [pscustomobject]@{ Hash = ('b' * 64); Status = 'C ' } }
    Assert-Equal 'syntetyk C nowy' 'nowy kopia.txt' ($cC -join '|')

    # --- 15. Write-WorkerConsoleSummary: sciezka ok + wyjatek -------------------
    $fmtExpected = Format-WorkerConsoleSummary -Engine spark -Access write -Lines @('w1', 'w2') -Changes $null -LogPath 'L-norm'
    $hostOut = @((Write-WorkerConsoleSummary -Engine spark -Access write -Lines @('w1', 'w2') -Changes $null -LogPath 'L-norm') *>&1) -join '|'
    Assert-Equal 'wrapper sciezka ok' ($fmtExpected -join '|') $hostOut
    $pipeOut = @(Write-WorkerConsoleSummary -Engine spark -Access write -Lines @('q') -Changes $null -LogPath 'L-pipe' 6>$null)
    Assert-Equal 'wrapper pusty potok' 0 $pipeOut.Count
    $w0 = @((Write-WorkerConsoleSummary -Engine spark -Access write -Lines @('s') -Changes @() -LogPath 'L0') *>&1) -join '|'
    Assert-True 'wrapper zmiany 0' ($w0 -like '*zmiany w repo w trakcie przebiegu: 0*') $w0

    function Format-WorkerConsoleSummary {
        param($Engine, $Access, $Lines, $LastMessageText, $ResultText, $Changes, $LogPath, $MaxReportLines, $MaxChangeLines, $RunStatus)
        throw 'boom-testowy'
    }
    $wrapperThrew = $false
    $wrapperErr = ''
    try {
        $wrapperErr = @((Write-WorkerConsoleSummary -Engine spark -Access write -Lines @('s') -Changes $null -LogPath 'L-err') *>&1) -join '|'
    }
    catch {
        $wrapperThrew = $true
        $wrapperErr = "RZUCILO: $($_.Exception.Message)"
    }
    Assert-True 'wrapper wyjatek nie rzuca' (-not $wrapperThrew) $wrapperErr
    Assert-Equal 'wrapper linia bledu' 'worker-run: (blad podsumowania konsoli: boom-testowy; pelny log: L-err)' $wrapperErr
    . (Join-Path $PSScriptRoot 'worker-console.ps1')
}
finally {
    $env:USERPROFILE = $origUserProfile
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -LiteralPath $testRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

if ($script:failures.Count -gt 0) {
    foreach ($f in $script:failures) { Write-Host "BLAD: $f" }
    Write-Host "BLAD $($script:failures.Count) z $($script:total)"
    exit 1
}
Write-Host "OK $($script:passed)/$($script:total)"
exit 0
