# Testy Gemini w worker-run.ps1 - samodzielny skrypt pwsh, bez Pestera.
# Uruchomienie: pwsh -NoProfile -File worker-run-gemini.tests.ps1
# USERPROFILE wskazuje na katalog tymczasowy, a WORKER_RUN_AGY_EXE na skrypt
# testowy. Pozwala to sprawdzic proces potomny i rekordy bez prawdziwego agy.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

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

# Uruchomienie wrappera jako procesu potomnego; zwraca obiekt z ExitCode i Output
# (stdout+stderr+warnings jako jeden tekst). '*>&1' lapie tez strumien ostrzezen.
function Invoke-Worker {
    param([string[]]$WorkerArgs)
    $out = & pwsh -NoProfile -File $workerRun @WorkerArgs *>&1 | Out-String
    return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = $out }
}

$testRoot = [System.IO.Directory]::CreateTempSubdirectory('gemini-tests-').FullName
$origUserProfile = $env:USERPROFILE
$origAgyExe = $env:WORKER_RUN_AGY_EXE
$origConvId = $env:FAKE_CONVERSATION_ID

try {
    $env:USERPROFILE = $testRoot
    $repo = Join-Path $testRoot 'repo'
    New-Item -ItemType Directory -Path $repo | Out-Null
    $brief = Join-Path $testRoot 'brief.md'
    $briefText = 'Przeczytaj D:\test\plik.md i napisz recenzje.'
    [System.IO.File]::WriteAllText($brief, $briefText)
    $workerArgs = @('-Engine', 'gemini', '-BriefFile', $brief, '-Repo', $repo)
    $stateDir = Join-Path $testRoot '.claude\worker-status'
    $kontaDir = Join-Path $testRoot '.claude\limity'
    $kontaPath = Join-Path $kontaDir 'gemini-konta.json'

    $fakeAgy = Join-Path $testRoot 'fake-agy.ps1'
    $fakeAgySource = @(
        '$ErrorActionPreference = "Stop"',
        '$event = [Console]::In.ReadLine() | ConvertFrom-Json',
        'if ($event.message.content[0].text -ne "Przeczytaj D:\test\plik.md i napisz recenzje.") { exit 1 }',
        'if ($args -contains "--dangerously-skip-permissions") { exit 1 }',
        '$cid = $env:FAKE_CONVERSATION_ID',
        'Write-Output (''{"event":"init","conversation_id":"'' + $cid + ''"}'')',
        'Write-Output (''{"event":"result","result":{"status":"SUCCESS","response":"odczyt OK","conversation_id":"'' + $cid + ''","num_turns":1}}'')',
        'exit 0'
    )
    Set-Content -LiteralPath $fakeAgy -Value $fakeAgySource
    $env:WORKER_RUN_AGY_EXE = $fakeAgy

    # Odczyt na koncie A uruchamia podstawione agy i zapisuje done.
    $env:FAKE_CONVERSATION_ID = [Guid]::NewGuid().ToString()
    $r = Invoke-Worker ($workerArgs + @('-Title', 'Jawny odczyt', '-Access', 'read', '-GeminiHost', 'windows', '-GeminiPowod', 'test jawnego odczytu na A'))

    Assert-Equal 'jawny odczyt konczy sie sukcesem' 0 $r.ExitCode
    $records = @(Get-ChildItem -LiteralPath $stateDir -Filter 'gemini-*.json' -ErrorAction SilentlyContinue)
    Assert-Equal 'jawny odczyt zapisuje jeden rekord' 1 $records.Count
    if ($records.Count -eq 1) {
        $state = Get-Content -LiteralPath $records[0].FullName -Raw | ConvertFrom-Json -DateKind String
        Assert-Equal 'jawny odczyt ma status done' 'done' $state.status
        Assert-Equal 'identyfikator pochodzi z podstawionego agy' $env:FAKE_CONVERSATION_ID $state.workerSessionId
        Assert-Equal 'jawny odczyt niesie host A' 'windows' $state.geminiHost
        Assert-Equal 'jawny odczyt niesie powod' 'test jawnego odczytu na A' $state.geminiPowod
        Assert-True 'jawny odczyt nie tlumaczy sciezek' ($null -eq $state.geminiPathsTranslated)
        $quota = Get-Content -LiteralPath $kontaPath -Raw | ConvertFrom-Json -DateKind String
        Assert-Equal 'sukces zapisuje ID przebiegu w sekcji windows' $state.id $quota.windows.lastRunId
        Assert-Equal 'sukces zapisuje czas przebiegu w sekcji windows' $state.finishedAt $quota.windows.lastOkAt
    }

    # Bez -Access wrapper nadal uruchamia agy z uprawnieniami odczytu (konto A
    # jawnie, bo domyslny odczyt idzie na konto B).
    $env:FAKE_CONVERSATION_ID = [Guid]::NewGuid().ToString()
    $r = Invoke-Worker ($workerArgs + @('-Title', 'Domyslny odczyt', '-GeminiHost', 'windows', '-GeminiPowod', 'test domyslnego odczytu na A'))

    Assert-Equal 'domyslny odczyt konczy sie sukcesem' 0 $r.ExitCode
    Assert-True 'domyslny odczyt uruchamia podstawione agy' ($r.Output.Contains($env:FAKE_CONVERSATION_ID)) $r.Output

    # Dostep write wybiera binarke Windows i dodaje flage zapisu.
    $dummyAgy = Join-Path $testRoot 'agy.exe'
    [System.IO.File]::WriteAllText($dummyAgy, 'dummy')
    $env:WORKER_RUN_AGY_EXE = $dummyAgy
    $r = Invoke-Worker ($workerArgs + @('-Title', 'Zapis', '-Access', 'write', '-DryRun'))

    Assert-Equal 'suchy przebieg zapisu konczy sie sukcesem' 0 $r.ExitCode
    Assert-True 'zapis wybiera podstawiona binarke Windows' ($r.Output.Contains("DRYRUN FileName=$dummyAgy")) $r.Output
    Assert-True 'zapis dodaje flage zapisu' ($r.Output -match 'DRYRUN arg\[\d+\]=--dangerously-skip-permissions') $r.Output

    # Sufiks xhigh ustala efort. Jawny -Effort musi miec te sama wartosc.
    $modelArgs = $workerArgs + @('-Access', 'read', '-Model', 'gemini-4-neon-xhigh', '-GeminiHost', 'windows', '-GeminiPowod', 'test efortu z sufiksu na A', '-DryRun')
    $r = Invoke-Worker ($modelArgs + @('-Title', 'Efort z sufiksu'))

    Assert-Equal 'model z sufiksem xhigh przechodzi walidacje' 0 $r.ExitCode
    Assert-True 'sufiks ustala xhigh' ($r.Output.Contains('effort=xhigh')) $r.Output

    $r = Invoke-Worker ($modelArgs + @('-Title', 'Efort zgodny z sufiksem', '-Effort', 'xhigh'))

    Assert-Equal 'efort zgodny z sufiksem przechodzi walidacje' 0 $r.ExitCode

    $r = Invoke-Worker ($modelArgs + @('-Title', 'Efort sprzeczny z sufiksem', '-Effort', 'high'))

    Assert-Equal 'efort sprzeczny z sufiksem jest odrzucany' 1 $r.ExitCode
    Assert-True 'odmowa wskazuje efort z nazwy modelu' ($r.Output.Contains("ma efort zakodowany w nazwie ('xhigh')")) $r.Output

    # Blad 429 z resetem za dwie godziny zapisuje blokade w sekcji windows.
    $fakeAgy429 = Join-Path $testRoot 'fake-agy-429.ps1'
    $fakeAgy429Source = @(
        '$null = [Console]::In.ReadToEnd()',
        'Write-Output ''{"event":"result","result":{"status":"ERROR","response":"","error":"Individual quota reached. Resets in 2h.","num_turns":1,"finished_reason":"error"}}''',
        '[Console]::Error.WriteLine(''AGY_ERROR: {"short_error":"RESOURCE_EXHAUSTED (code 429)","status":"RESOURCE_EXHAUSTED","error_code":429}'')',
        'exit 0'
    )
    Set-Content -LiteralPath $fakeAgy429 -Value $fakeAgy429Source
    $env:WORKER_RUN_AGY_EXE = $fakeAgy429
    $before429 = [DateTime]::UtcNow
    $r = Invoke-Worker ($workerArgs + @('-Title', 'Odpowiedz 429', '-Access', 'read', '-GeminiHost', 'windows', '-GeminiPowod', 'test blokady 429 na A'))

    Assert-Equal 'odpowiedz 429 konczy sie kodem bledu' 3 $r.ExitCode
    Assert-True 'odpowiedz 429 podaje czas blokady' ($r.Output.Contains('konto Gemini A: 429, blokada do')) $r.Output
    if (Test-Path -LiteralPath $kontaPath) {
        $blockedQuota = Get-Content -LiteralPath $kontaPath -Raw | ConvertFrom-Json -DateKind Utc
        $expectedReset = $before429.AddHours(2)
        $resetIsValid = $blockedQuota.windows.blockedUntil -is [DateTime] -and
            [Math]::Abs(($blockedQuota.windows.blockedUntil - $expectedReset).TotalMinutes) -lt 2
        Assert-True 'sekcja windows ma reset za dwie godziny' $resetIsValid ("blockedUntil: " + $blockedQuota.windows.blockedUntil)
    }
    else {
        Assert-True 'odpowiedz 429 tworzy plik limitow' $false
    }

    # Aktywna blokada konta A odmawia zapisu i odczytu przed startem agy.
    New-Item -ItemType Directory -Path $kontaDir -Force | Out-Null
    $futureQuota = @{ schemaVersion = 1; windows = @{ blockedUntil = [DateTime]::UtcNow.AddHours(1).ToString('o') } }
    $futureQuota | ConvertTo-Json | Set-Content -LiteralPath $kontaPath
    $env:WORKER_RUN_AGY_EXE = $fakeAgy
    foreach ($access in @('write', 'read')) {
        $blockArgs = $workerArgs + @('-Title', 'Aktywna blokada', '-Access', $access, '-GeminiHost', 'windows', '-DryRun')
        if ($access -eq 'read') { $blockArgs += @('-GeminiPowod', 'test aktywnej blokady A') }
        $r = Invoke-Worker $blockArgs

        Assert-Equal "aktywna blokada odrzuca $access" 1 $r.ExitCode
        Assert-True "odmowa $access podaje czas i konto A" (
            $r.Output.Contains('konto Gemini A zablokowane do') -and
            $r.Output.Contains('zakwalifikuj brief ponownie')
        ) $r.Output
    }

    # Cytat z komunikatu 429 w odpowiedzi modelu nie ustanawia blokady.
    $freeQuota = @{ schemaVersion = 1; windows = @{ lastOkAt = '2026-11-01T07:00:00.000Z' } }
    $freeQuota | ConvertTo-Json | Set-Content -LiteralPath $kontaPath
    $beforeQuote = [System.IO.File]::ReadAllText($kontaPath)
    $fakeAgyQuote = Join-Path $testRoot 'fake-agy-cytat.ps1'
    $fakeAgyQuoteSource = @(
        '$null = [Console]::In.ReadToEnd()',
        'Write-Output ''{"event":"result","result":{"status":"ERROR","response":"Model pisze: Individual quota reached. Resets in 2h. Koniec cytatu.","error":"","num_turns":1,"finished_reason":"error"}}''',
        'exit 1'
    )
    Set-Content -LiteralPath $fakeAgyQuote -Value $fakeAgyQuoteSource
    $env:WORKER_RUN_AGY_EXE = $fakeAgyQuote
    $r = Invoke-Worker ($workerArgs + @('-Title', 'Cytat bledu 429', '-Access', 'read', '-GeminiHost', 'windows', '-GeminiPowod', 'test cytatu 429 na A'))

    Assert-Equal 'cytat nie zmienia kodu wyjscia agy' 1 $r.ExitCode
    Assert-True 'cytat nie powoduje komunikatu o blokadzie' (-not $r.Output.Contains('429, blokada do')) $r.Output
    Assert-Equal 'cytat pozostawia stan limitu' $beforeQuote ([System.IO.File]::ReadAllText($kontaPath))
}
finally {
    $env:USERPROFILE = $origUserProfile
    if ($null -eq $origAgyExe) {
        Remove-Item Env:\WORKER_RUN_AGY_EXE -ErrorAction SilentlyContinue
    }
    else {
        $env:WORKER_RUN_AGY_EXE = $origAgyExe
    }
    $env:FAKE_CONVERSATION_ID = $origConvId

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
