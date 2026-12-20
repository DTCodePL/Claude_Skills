# Testy -GeminiHost (konto Gemini B w WSL) dla worker-run.ps1 - samodzielny
# skrypt pwsh, bez Pestera.
# Uruchomienie: pwsh -NoProfile -File worker-run-gemini-host.tests.ps1
# Wrapper jest uruchamiany jako proces potomny z USERPROFILE ustawionym na swiezy
# katalog w $env:TEMP (rekordy stanu nie trafiaja do prawdziwego ~/.claude),
# katalog jest sprzatany na koncu. NIE uruchamia prawdziwego wsl.exe ani agy -
# tylko -DryRun i hak WORKER_RUN_GEMINI_WSL_EXE.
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

# Wartosci 'DRYRUN arg[N]=...' w kolejnosci.
function Get-DryRunArgValues {
    param([string]$Output)
    $values = [System.Collections.Generic.List[string]]::new()
    foreach ($line in ($Output -split "`r?`n")) {
        if ($line -match 'DRYRUN arg\[\d+\]=(.*)$') { $values.Add($Matches[1]) }
    }
    return $values
}

$testRoot = Join-Path $env:TEMP ('gemini-host-tests-' + [Guid]::NewGuid().ToString('N'))
$origUserProfile = $env:USERPROFILE
$origAgyExe = $env:WORKER_RUN_AGY_EXE
$origWslExe = $env:WORKER_RUN_GEMINI_WSL_EXE
$origArgsFile = $env:FAKE_WSL_ARGS_FILE
$origConvId = $env:FAKE_CONVERSATION_ID
$origStdinFile = $env:FAKE_WSL_STDIN_FILE

try {
    New-Item -ItemType Directory -Force -Path $testRoot | Out-Null
    $env:USERPROFILE = $testRoot
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)

    $briefOk = Join-Path $testRoot 'brief-ok.md'
    [System.IO.File]::WriteAllText($briefOk, "Przeczytaj /mnt/d/projects/DTCode/ZebraniFE/AGENTS.md i napisz recenzje.`n", $utf8NoBom)
    $briefWin = Join-Path $testRoot 'brief-win.md'
    [System.IO.File]::WriteAllText($briefWin, "Przeczytaj D:\projects\DTCode\ZebraniFE\AGENTS.md i napisz recenzje.`n", $utf8NoBom)
    # Wklejony JSON niesie zdublowane ukosniki - w cudzyslowie pojedynczym sa doslowne.
    $briefDouble = Join-Path $testRoot 'brief-double.md'
    [System.IO.File]::WriteAllText($briefDouble, 'Przeczytaj D:\\projects\\DTCode\\ZebraniFE\\AGENTS.md i napisz recenzje.', $utf8NoBom)

    $repo = 'D:\projects\DTCode\ZebraniFE'
    # Celowo nieistniejaca sciezka: dowodzi, ze host wsl w ogole nie rozwiazuje
    # binarki Windows agy (gdyby rozwiazywal, kazdy taki przebieg padlby tutaj).
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 1. DryRun wsl: wsl.exe i pelna lista argumentow, bez flagi zapisu -----
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'wsl dryrun exit' 0 $r.ExitCode
    Assert-True 'wsl dryrun FileName' ($r.Output.Contains('DRYRUN FileName=wsl.exe')) $r.Output
    $vals = Get-DryRunArgValues -Output $r.Output
    $head = ($vals | Select-Object -First 9) -join ' '
    Assert-Equal 'wsl dryrun args' '-d Ubuntu -u gemini2 --cd /mnt/d/projects/DTCode/ZebraniFE -e /home/gemini2/.local/bin/agy -p=' $head
    # Ogon idzie kolejno tymi wartosciami; model domyslny, bo wywolanie nie podaje -Model.
    $tail = ($vals | Select-Object -Skip 9) -join ' '
    Assert-Equal 'wsl dryrun ogon' '--input-format stream-json --output-format stream-json --model gemini-helium-low --print-timeout 30m' $tail
    Assert-True 'wsl dryrun bez flagi zapisu' (-not $r.Output.Contains('--dangerously-skip-permissions')) $r.Output

    # --- 2. Repo inna wielkoscia liter: kanoniczny prefiks, reszta bez zmian ----
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', 'd:\PROJECTS\dtcode\ZebraniFE', '-DryRun')
    Assert-Equal 'wsl case exit' 0 $r.ExitCode
    $vals = Get-DryRunArgValues -Output $r.Output
    $cdIndex = $vals.IndexOf('--cd')
    $cdValue = if ($cdIndex -ge 0 -and ($cdIndex + 1) -lt $vals.Count) { $vals[$cdIndex + 1] } else { '<brak>' }
    Assert-Equal 'wsl case cd' '/mnt/d/projects/DTCode/ZebraniFE' $cdValue

    # --- 3. -Access write na koncie B: odmowa przed startem ----------------------
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'write',
        '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'wsl write exit' 1 $r.ExitCode
    Assert-True 'wsl write komunikat' ($r.Output.Contains('jest wylacznie do odczytu; zapis tylko -GeminiHost windows')) $r.Output

    # --- 4. Flaga zapisu w -Passthru: ta sama odmowa (tez wielkimi literami) ----
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Passthru', '--dangerously-skip-permissions', '-DryRun')
    Assert-Equal 'wsl passthru exit' 1 $r.ExitCode
    Assert-True 'wsl passthru komunikat' ($r.Output.Contains('jest wylacznie do odczytu; zapis tylko -GeminiHost windows')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl',
        '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Passthru', '--DANGEROUSLY-SKIP-PERMISSIONS', '-DryRun')
    Assert-Equal 'wsl passthru case exit' 1 $r.ExitCode
    Assert-True 'wsl passthru case komunikat' ($r.Output.Contains('jest wylacznie do odczytu')) $r.Output

    # --- 5. Repo poza DTCode: odmowa ---------------------------------------------
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', 'C:\Users', '-DryRun')
    Assert-Equal 'wsl repo exit' 1 $r.ExitCode
    Assert-True 'wsl repo komunikat' ($r.Output.Contains('konto Gemini B czyta tylko D:\projects\DTCode')) $r.Output

    # --- 5b. Granica segmentu: 'DTCode2-*' obok DTCode to nie DTCode ------------
    # Wrapper wymaga istniejacego -Repo, wiec test tworzy tymczasowe rodzenstwo
    # DTCode (nie wnetrze) i sprzata je we wlasnym finally.
    $segDir = Join-Path 'D:\projects' ('DTCode2-test-' + [Guid]::NewGuid().ToString('N'))
    try {
        New-Item -ItemType Directory -Force -Path $segDir | Out-Null
        $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
            '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', $segDir, '-DryRun')
        Assert-Equal 'wsl seg exit' 1 $r.ExitCode
        Assert-True 'wsl seg komunikat' ($r.Output.Contains('czyta tylko D:\projects\DTCode')) $r.Output
    }
    finally {
        # Bez -Recurse: usuwa tylko ten jeden pusty katalog, nic wiecej w D:\projects.
        if (Test-Path -LiteralPath $segDir) { Remove-Item -LiteralPath $segDir -ErrorAction SilentlyContinue }
    }

    # --- 6. Sciezki Windows w briefie: TLUMACZENIE (C/D), nie odmowa ------------
    # (Swiadoma zmiana: wczesniej kazda sciezka D:\... w briefie dla wsl dawala
    # exit 1; od 2026-11-02 poprawne sciezki sa tlumaczone na /mnt/d/....)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl', '-BriefFile', $briefWin, '-Repo', $repo, '-DryRun')
    Assert-Equal 'wsl brief-win exit' 0 $r.ExitCode
    Assert-True 'wsl brief-win tlumaczenie' ($r.Output.Contains('DRYRUN geminiHost=wsl geminiPathsTranslated=1')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'wsl brief-mnt exit' 0 $r.ExitCode

    # --- 6b. Brief z podwojnymi ukosnikami (wklejony JSON): tlumaczenie ----------
    # (Swiadoma zmiana: wczesniej odmowa, teraz tlumaczenie podwojnych \\ na /.)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl', '-BriefFile', $briefDouble, '-Repo', $repo, '-DryRun')
    Assert-Equal 'wsl brief-double exit' 0 $r.ExitCode
    Assert-True 'wsl brief-double tlumaczenie' ($r.Output.Contains('DRYRUN geminiHost=wsl geminiPathsTranslated=1')) $r.Output

    # --- 7. Domyslny host zalezy od -Access (A): read -> wsl, write -> windows --
    # (Swiadoma zmiana: wczesniej domyslnie zawsze windows; od 2026-11-02 odczyt
    # idzie domyslnie na konto B.)
    $dummyAgyDir = Join-Path $testRoot 'dummy-agy'
    New-Item -ItemType Directory -Force -Path $dummyAgyDir | Out-Null
    $dummyAgy = Join-Path $dummyAgyDir 'agy.exe'
    [System.IO.File]::WriteAllText($dummyAgy, 'dummy', $utf8NoBom)
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test domyslny odczyt', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'domyslny read exit' 0 $r.ExitCode
    Assert-True 'domyslny read wsl.exe' ($r.Output.Contains('wsl.exe')) $r.Output
    Assert-True 'domyslny read gemini2' ($r.Output.Contains('gemini2')) $r.Output
    Assert-True 'domyslny read DryRun host' ($r.Output.Contains('DRYRUN geminiHost=wsl ')) $r.Output
    $env:WORKER_RUN_AGY_EXE = $dummyAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'write',
        '-Title', 'Test domyslny zapis', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'domyslny write exit' 0 $r.ExitCode
    Assert-True 'domyslny write bez wsl.exe' (-not $r.Output.Contains('wsl.exe')) $r.Output
    Assert-True 'domyslny write bez gemini2' (-not $r.Output.Contains('gemini2')) $r.Output
    Assert-True 'domyslny write DryRun host' ($r.Output.Contains('DRYRUN geminiHost=windows')) $r.Output
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 8. -GeminiHost przy innym silniku: ostrzezenie, przebieg dalej ---------
    $r = Invoke-Worker @('-Engine', 'spark', '-MuseHost', 'windows', '-GeminiHost', 'wsl',
        '-Title', 'Test spark', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'spark ignore exit' 0 $r.ExitCode
    Assert-True 'spark ignore ostrzezenie' ($r.Output.Contains('-GeminiHost jest ignorowany (dotyczy tylko -Engine gemini)')) $r.Output

    # --- 9. Prawdziwy przebieg przez hak WORKER_RUN_GEMINI_WSL_EXE ---------------
    # Falszywe wsl.exe: zapisuje argumenty, czyta stdin do konca, wypisuje zdarzenia
    # 'init' i 'result' w ksztalcie czytanym przez Get-LastGeminiResultEvent
    # (result.status/result.response/result.conversation_id/num_turns).
    $conversationId = [Guid]::NewGuid().ToString()
    $argsFile = Join-Path $testRoot 'wsl-args.txt'
    $fakeWsl = Join-Path $testRoot 'fake-wsl.ps1'
    $fakeLines = @(
        'Set-StrictMode -Version Latest',
        '$ErrorActionPreference = ''Stop''',
        '[System.IO.File]::WriteAllText($env:FAKE_WSL_ARGS_FILE, ($args -join '' ''), [System.Text.UTF8Encoding]::new($false))',
        '$stdinText = [Console]::In.ReadToEnd()',
        '$cid = $env:FAKE_CONVERSATION_ID',
        'Write-Output (''{"event":"init","conversation_id":"'' + $cid + ''"}'')',
        'Write-Output (''{"event":"result","result":{"status":"SUCCESS","response":"recenzja OK","conversation_id":"'' + $cid + ''","num_turns":1}}'')',
        'exit 0'
    )
    [System.IO.File]::WriteAllText($fakeWsl, ($fakeLines -join "`n") + "`n", $utf8NoBom)
    $env:FAKE_WSL_ARGS_FILE = $argsFile
    $env:FAKE_CONVERSATION_ID = $conversationId
    $env:WORKER_RUN_GEMINI_WSL_EXE = $fakeWsl
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test wsl live', '-BriefFile', $briefOk, '-Repo', $repo)
    Assert-Equal 'wsl live exit' 0 $r.ExitCode
    $argsText = if (Test-Path -LiteralPath $argsFile -PathType Leaf) { [System.IO.File]::ReadAllText($argsFile) } else { '' }
    Assert-True 'wsl live args' ($argsText.StartsWith('-d Ubuntu -u gemini2 --cd')) $argsText
    $stateDir = Join-Path $testRoot '.claude\worker-status'
    $records = @(Get-ChildItem -LiteralPath $stateDir -Filter 'gemini-*.json' -ErrorAction SilentlyContinue)
    Assert-Equal 'wsl live liczba rekordow' 1 $records.Count
    if ($records.Count -eq 1) {
        $state = Get-Content -LiteralPath $records[0].FullName -Raw | ConvertFrom-Json
        Assert-Equal 'wsl live geminiHost' 'wsl' $state.geminiHost
        Assert-Equal 'wsl live status' 'done' $state.status
        Assert-Equal 'wsl live workerSessionId' $conversationId $state.workerSessionId
    }

    # --- 10. -GeminiHost windows + odczyt wymaga -GeminiPowod (B) ---------------
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test powod', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'powod brak exit' 1 $r.ExitCode
    Assert-True 'powod brak komunikat' ($r.Output.Contains('odczyt Gemini idzie domyslnie na konto B')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test powod', '-BriefFile', $briefOk, '-Repo', $repo, '-GeminiPowod', '12345', '-DryRun')
    Assert-Equal 'powod krotki exit' 1 $r.ExitCode
    Assert-True 'powod krotki komunikat' ($r.Output.Contains('odczyt Gemini idzie domyslnie na konto B')) $r.Output
    $env:WORKER_RUN_AGY_EXE = $dummyAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test powod', '-BriefFile', $briefOk, '-Repo', $repo, '-GeminiPowod', 'B zablokowane testowo', '-DryRun')
    Assert-Equal 'powod ok exit' 0 $r.ExitCode
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 11. Przebieg windows + powod przez hak WORKER_RUN_AGY_EXE --------------
    $convAgy = [Guid]::NewGuid().ToString()
    $fakeAgy = Join-Path $testRoot 'fake-agy.ps1'
    $fakeAgyLines = @(
        'Set-StrictMode -Version Latest',
        '$ErrorActionPreference = ''Stop''',
        '$stdinText = [Console]::In.ReadToEnd()',
        '$cid = $env:FAKE_CONVERSATION_ID',
        'Write-Output (''{"event":"init","conversation_id":"'' + $cid + ''"}'')',
        'Write-Output (''{"event":"result","result":{"status":"SUCCESS","response":"odczyt OK","conversation_id":"'' + $cid + ''","num_turns":1}}'')',
        'exit 0'
    )
    [System.IO.File]::WriteAllText($fakeAgy, ($fakeAgyLines -join "`n") + "`n", $utf8NoBom)
    $env:FAKE_CONVERSATION_ID = $convAgy
    $env:WORKER_RUN_AGY_EXE = $fakeAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test A live', '-BriefFile', $briefOk, '-Repo', $repo, '-GeminiPowod', '  B zablokowane testowo  ')
    Assert-Equal 'agy live exit' 0 $r.ExitCode
    $afterAgy = @(Get-ChildItem -LiteralPath $stateDir -Filter 'gemini-*.json' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    Assert-True 'agy live rekord' ($afterAgy.Count -ge 2) ("rekordow: " + $afterAgy.Count)
    if ($afterAgy.Count -ge 1) {
        $stateA = Get-Content -LiteralPath $afterAgy[0].FullName -Raw | ConvertFrom-Json
        Assert-Equal 'agy live geminiHost' 'windows' $stateA.geminiHost
        Assert-Equal 'agy live status' 'done' $stateA.status
        Assert-Equal 'agy live geminiPowod' 'B zablokowane testowo' $stateA.geminiPowod
        Assert-True 'agy live paths null' ($null -eq $stateA.geminiPathsTranslated) ("geminiPathsTranslated: " + $stateA.geminiPathsTranslated)
    }
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 12. Tlumaczenie sciezek przez stdin falszywego wsl (C) ------------------
    $briefTrans = Join-Path $testRoot 'brief-trans.md'
    $transLines = @(
        'Przeczytaj D:\projects\DTCode\ZebraniFE\AGENTS.md i napisz recenzje.',
        'Sciezka JSON D:\\projects\\DTCode\\ZebraniFE\\plik.txt do sprawdzenia.',
        'Plik `D:\projects\DTCode\Zebrani Docs\plik.txt` w backtickach.',
        'Raport D:\projects\DTCode\ZebraniFE\raport.md, potem dalej.',
        '```diff',
        '--- D:\projects\DTCode\ZebraniFE\stary.txt',
        '+++ D:\projects\DTCode\ZebraniFE\nowy.txt',
        '```',
        'Koniec.'
    )
    [System.IO.File]::WriteAllText($briefTrans, ($transLines -join "`n") + "`n", $utf8NoBom)
    $stdinFile = Join-Path $testRoot 'wsl-stdin.txt'
    $fakeWslStdin = Join-Path $testRoot 'fake-wsl-stdin.ps1'
    $fakeStdinLines = @(
        'Set-StrictMode -Version Latest',
        '$ErrorActionPreference = ''Stop''',
        '[System.IO.File]::WriteAllText($env:FAKE_WSL_ARGS_FILE, ($args -join '' ''), [System.Text.UTF8Encoding]::new($false))',
        '$stdinText = [Console]::In.ReadToEnd()',
        '[System.IO.File]::WriteAllText($env:FAKE_WSL_STDIN_FILE, $stdinText, [System.Text.UTF8Encoding]::new($false))',
        '$cid = $env:FAKE_CONVERSATION_ID',
        'Write-Output (''{"event":"init","conversation_id":"'' + $cid + ''"}'')',
        'Write-Output (''{"event":"result","result":{"status":"SUCCESS","response":"ok","conversation_id":"'' + $cid + ''","num_turns":1}}'')',
        'exit 0'
    )
    [System.IO.File]::WriteAllText($fakeWslStdin, ($fakeStdinLines -join "`n") + "`n", $utf8NoBom)
    $convTrans = [Guid]::NewGuid().ToString()
    $env:FAKE_WSL_STDIN_FILE = $stdinFile
    $env:FAKE_CONVERSATION_ID = $convTrans
    $env:WORKER_RUN_GEMINI_WSL_EXE = $fakeWslStdin
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test tlumaczenie', '-BriefFile', $briefTrans, '-Repo', $repo)
    Assert-Equal 'trans live exit' 0 $r.ExitCode
    $stdinRaw = if (Test-Path -LiteralPath $stdinFile -PathType Leaf) { [System.IO.File]::ReadAllText($stdinFile) } else { '' }
    $sentText = ''
    try {
        $nd = $stdinRaw | ConvertFrom-Json -ErrorAction Stop
        $sentText = $nd.message.content[0].text
    }
    catch {
        $sentText = '<blad parsowania stdin>'
    }
    Assert-True 'trans zwykla' ($sentText.Contains('/mnt/d/projects/DTCode/ZebraniFE/AGENTS.md')) $sentText
    Assert-True 'trans podwojne' ($sentText.Contains('/mnt/d/projects/DTCode/ZebraniFE/plik.txt')) $sentText
    Assert-True 'trans spacja w backtickach' ($sentText.Contains('`/mnt/d/projects/DTCode/Zebrani Docs/plik.txt`')) $sentText
    Assert-True 'trans przecinek' ($sentText.Contains('/mnt/d/projects/DTCode/ZebraniFE/raport.md,')) $sentText
    Assert-True 'trans blok nietkniety' ($sentText.Contains('D:\projects\DTCode\ZebraniFE\stary.txt')) $sentText
    $afterTrans = @(Get-ChildItem -LiteralPath $stateDir -Filter 'gemini-*.json' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    if ($afterTrans.Count -ge 1) {
        $stateT = Get-Content -LiteralPath $afterTrans[0].FullName -Raw | ConvertFrom-Json
        Assert-Equal 'trans paths Translated' 4 $stateT.geminiPathsTranslated
    }
    else {
        Assert-True 'trans rekord istnieje' $false 'brak rekordow'
    }

    # --- 13. Odmowy: linia niejednoznaczna, inny dysk, DTCode2 (D) ---------------
    $briefAmb = Join-Path $testRoot 'brief-amb.md'
    [System.IO.File]::WriteAllText($briefAmb, ("Linia pierwsza bez sciezki.`n" + 'Przeczytaj D:\projects\DTCode\My File\test.txt prosze.' + "`n"), $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test amb', '-BriefFile', $briefAmb, '-Repo', $repo, '-DryRun')
    Assert-Equal 'amb exit' 1 $r.ExitCode
    Assert-True 'amb komunikat' ($r.Output.Contains('linia 2') -and $r.Output.Contains('sciezka ze spacja poza backtickami')) $r.Output
    $briefC = Join-Path $testRoot 'brief-c.md'
    [System.IO.File]::WriteAllText($briefC, 'Przeczytaj C:\projects\DTCode\x i dalej.', $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test C', '-BriefFile', $briefC, '-Repo', $repo, '-DryRun')
    Assert-Equal 'dysk C exit' 1 $r.ExitCode
    Assert-True 'dysk C komunikat' ($r.Output.Contains('ktorej nie da sie przetlumaczyc')) $r.Output
    $briefDt2 = Join-Path $testRoot 'brief-dt2.md'
    [System.IO.File]::WriteAllText($briefDt2, 'Przeczytaj D:\projects\DTCode2\x i dalej.', $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test DT2', '-BriefFile', $briefDt2, '-Repo', $repo, '-DryRun')
    Assert-Equal 'dtcode2 exit' 1 $r.ExitCode
    Assert-True 'dtcode2 komunikat' ($r.Output.Contains('ktorej nie da sie przetlumaczyc')) $r.Output

    # --- 14. 429 przez falszywy wsl: blokada B, potem odmowa (E) -----------------
    $conv429 = [Guid]::NewGuid().ToString()
    $fake429 = Join-Path $testRoot 'fake-wsl-429.ps1'
    $fake429Lines = @(
        'Set-StrictMode -Version Latest',
        '$ErrorActionPreference = ''Stop''',
        '$stdinText = [Console]::In.ReadToEnd()',
        '$cid = $env:FAKE_CONVERSATION_ID',
        'Write-Output (''{"event":"init","conversation_id":"'' + $cid + ''"}'')',
        'Write-Output (''{"event":"result","result":{"conversation_id":"'' + $cid + ''","status":"ERROR","response":"","error":"Individual quota reached. Please upgrade your subscription to increase your limits. Resets in 1h2m3s.","duration_seconds":0,"num_turns":1,"finished_reason":"error"}}'')',
        '[Console]::Error.WriteLine(''error: Individual quota reached. Resets in 1h2m3s.'')',
        '[Console]::Error.WriteLine(''AGY_ERROR: {"short_error":"RESOURCE_EXHAUSTED (code 429)","status":"RESOURCE_EXHAUSTED","error_code":429}'')',
        'exit 0'
    )
    [System.IO.File]::WriteAllText($fake429, ($fake429Lines -join "`n") + "`n", $utf8NoBom)
    $env:FAKE_CONVERSATION_ID = $conv429
    $env:WORKER_RUN_GEMINI_WSL_EXE = $fake429
    $before429 = [DateTime]::UtcNow
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test 429', '-BriefFile', $briefOk, '-Repo', $repo)
    Assert-Equal '429 exit' 3 $r.ExitCode
    Assert-True '429 komunikat konsoli' ($r.Output.Contains('konto Gemini B: 429, blokada do')) $r.Output
    $kontaPath = Join-Path $testRoot '.claude\limity\gemini-konta.json'
    $konta429 = $null
    try {
        $konta429 = Get-Content -LiteralPath $kontaPath -Raw -ErrorAction Stop | ConvertFrom-Json -DateKind String -ErrorAction Stop
    }
    catch {
        $konta429 = $null
    }
    Assert-True '429 plik istnieje' ($null -ne $konta429) ("sciezka: " + $kontaPath)
    if ($null -ne $konta429) {
        $wslSec = $konta429.wsl
        $blockedOk = $false
        try {
            $rawBlocked = $wslSec.blockedUntil
            if ($rawBlocked -is [DateTime]) {
                $actualDt = $rawBlocked
            }
            else {
                $actualDt = [DateTime]::Parse([string]$rawBlocked, $null, [System.Globalization.DateTimeStyles]::RoundtripKind)
            }
            $expectedDt = $before429.AddHours(1).AddMinutes(2).AddSeconds(3)
            $diffMin = [Math]::Abs(($actualDt.ToUniversalTime() - $expectedDt.ToUniversalTime()).TotalMinutes)
            $blockedOk = ($diffMin -lt 2)
        }
        catch {
            $blockedOk = $false
        }
        Assert-True '429 blockedUntil ok' $blockedOk ("blockedUntil: " + $wslSec.blockedUntil)
        Assert-True '429 message' (([string]$wslSec.blockedMessage).Contains('Individual quota reached')) ([string]$wslSec.blockedMessage)
    }
    $after429 = @(Get-ChildItem -LiteralPath $stateDir -Filter 'gemini-*.json' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    if ($after429.Count -ge 1) {
        $state429 = Get-Content -LiteralPath $after429[0].FullName -Raw | ConvertFrom-Json
        Assert-Equal '429 status' 'failed' $state429.status
    }
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test blokada B', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'blokada B exit' 1 $r.ExitCode
    Assert-True 'blokada B komunikat' ($r.Output.Contains('konto Gemini B zablokowane do') -and $r.Output.Contains('Odczyt na koncie A: -GeminiHost windows -GeminiPowod')) $r.Output
    $env:WORKER_RUN_AGY_EXE = $dummyAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test A mimo B', '-BriefFile', $briefOk, '-Repo', $repo, '-GeminiPowod', 'B zablokowane testowo', '-DryRun')
    Assert-Equal 'A mimo B exit' 0 $r.ExitCode
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 15. Sukces wsl czysci blokade, sekcja windows nietknieta (E) ------------
    $kontaDir = Split-Path -Parent $kontaPath
    New-Item -ItemType Directory -Force -Path $kontaDir | Out-Null
    $manualWindows = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = '2026-11-01T10:00:00.000Z'; lastRunId = 'manual-test' }
    $manualWsl = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = $null; lastRunId = $null }
    $manualData = [ordered]@{ schemaVersion = 1; windows = $manualWindows; wsl = $manualWsl }
    [System.IO.File]::WriteAllText($kontaPath, ($manualData | ConvertTo-Json -Depth 6), $utf8NoBom)
    $convOk2 = [Guid]::NewGuid().ToString()
    $env:FAKE_CONVERSATION_ID = $convOk2
    $env:WORKER_RUN_GEMINI_WSL_EXE = $fakeWsl
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test sukces po recznym', '-BriefFile', $briefOk, '-Repo', $repo)
    Assert-Equal 'sukces exit' 0 $r.ExitCode
    $kontaOk = Get-Content -LiteralPath $kontaPath -Raw | ConvertFrom-Json -DateKind String
    Assert-True 'sukces wsl odblokowane' ($null -eq $kontaOk.wsl.blockedUntil) ("blockedUntil: " + $kontaOk.wsl.blockedUntil)
    $lastOkRecent = $false
    try {
        $rawOk = $kontaOk.wsl.lastOkAt
        if ($rawOk -is [DateTime]) {
            $okDt = $rawOk
        }
        else {
            $okDt = [DateTime]::Parse([string]$rawOk, $null, [System.Globalization.DateTimeStyles]::RoundtripKind)
        }
        $lastOkRecent = ([Math]::Abs(($okDt.ToUniversalTime() - [DateTime]::UtcNow).TotalMinutes) -lt 5)
    }
    catch {
        $lastOkRecent = $false
    }
    Assert-True 'sukces lastOkAt' $lastOkRecent ("lastOkAt: " + $kontaOk.wsl.lastOkAt)
    Assert-Equal 'windows lastOkAt nietkniete' '2026-11-01T10:00:00.000Z' ([string]$kontaOk.windows.lastOkAt)
    Assert-Equal 'windows lastRunId nietkniete' 'manual-test' $kontaOk.windows.lastRunId

    # --- 16. Blokada A recznie: -Access write odmawia (E) ------------------------
    $blockUntilA = ([DateTime]::UtcNow.AddHours(1)).ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
    $recordedA = ([DateTime]::UtcNow).ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
    $secA = [ordered]@{ blockedUntil = $blockUntilA; blockedMessage = 'test A'; blockedRecordedAt = $recordedA; lastOkAt = $null; lastRunId = 'manual-A' }
    $secB = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = $null; lastRunId = $null }
    $dataA = [ordered]@{ schemaVersion = 1; windows = $secA; wsl = $secB }
    [System.IO.File]::WriteAllText($kontaPath, ($dataA | ConvertTo-Json -Depth 6), $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'write',
        '-Title', 'Test blokada A', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'blokada A exit' 1 $r.ExitCode
    Assert-True 'blokada A komunikat' ($r.Output.Contains('konto Gemini A zablokowane do') -and $r.Output.Contains('zakwalifikuj brief ponownie')) $r.Output

    # --- 17. Nowa regula niejednoznacznosci: dwie sciezki i span przechodza,
    # ciag dalszy z '\' daje odmowe --------------------------------------------
    $briefTwo = Join-Path $testRoot 'brief-two.md'
    [System.IO.File]::WriteAllText($briefTwo, 'Pliki: D:\projects\DTCode\a.ts, D:\projects\DTCode\b.ts', $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test dwie', '-BriefFile', $briefTwo, '-Repo', $repo, '-DryRun')
    Assert-Equal 'dwie exit' 0 $r.ExitCode
    Assert-True 'dwie tlumaczenie' ($r.Output.Contains('DRYRUN geminiHost=wsl geminiPathsTranslated=2')) $r.Output
    $briefSpanTail = Join-Path $testRoot 'brief-spantail.md'
    [System.IO.File]::WriteAllText($briefSpanTail, 'Porownaj D:\projects\DTCode\ZebraniFE `src\index.ts`', $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test span', '-BriefFile', $briefSpanTail, '-Repo', $repo, '-DryRun')
    Assert-Equal 'span exit' 0 $r.ExitCode
    Assert-True 'span tlumaczenie' ($r.Output.Contains('DRYRUN geminiHost=wsl geminiPathsTranslated=1')) $r.Output
    $briefCont = Join-Path $testRoot 'brief-cont.md'
    [System.IO.File]::WriteAllText($briefCont, 'Czytaj D:\projects\DTCode\Claude_Skills\Implement ADO Feature – Zebrani\SKILL.md', $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test ciag', '-BriefFile', $briefCont, '-Repo', $repo, '-DryRun')
    Assert-Equal 'ciag exit' 1 $r.ExitCode
    Assert-True 'ciag komunikat' ($r.Output.Contains('linia 1') -and $r.Output.Contains('sciezka ze spacja poza backtickami')) $r.Output

    # --- 18. Granice prefiksu: kropka za sciezka, .bak odmowa (D.2) ------------
    $briefDot = Join-Path $testRoot 'brief-dot.md'
    [System.IO.File]::WriteAllText($briefDot, 'Repozytorium w D:\projects\DTCode.', $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test kropka', '-BriefFile', $briefDot, '-Repo', $repo, '-DryRun')
    Assert-Equal 'kropka exit' 0 $r.ExitCode
    Assert-True 'kropka tlumaczenie' ($r.Output.Contains('DRYRUN geminiHost=wsl geminiPathsTranslated=1')) $r.Output
    $briefBak = Join-Path $testRoot 'brief-bak.md'
    [System.IO.File]::WriteAllText($briefBak, 'Zle D:\projects\DTCode.bak\x', $utf8NoBom)
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test bak', '-BriefFile', $briefBak, '-Repo', $repo, '-DryRun')
    Assert-Equal 'bak exit' 1 $r.ExitCode
    Assert-True 'bak komunikat' ($r.Output.Contains('ktorej nie da sie przetlumaczyc')) $r.Output

    # --- 19. Stdin falszywego wsl: kropka, old:, interpunkcja, blok ~~~ --------
    $briefEdge = Join-Path $testRoot 'brief-edge.md'
    $edgeLines = @(
        'Repozytorium w D:\projects\DTCode.',
        'Stare old:\projects\dtcode zostaje.',
        'A D:\projects\DTCode\ZebraniFE\a.md.',
        'B D:\projects\DTCode\ZebraniFE\b.md;',
        'C D:\projects\DTCode\ZebraniFE\c.md:',
        '~~~',
        'D:\projects\DTCode\sekret.txt',
        '~~~',
        'Koniec.'
    )
    [System.IO.File]::WriteAllText($briefEdge, ($edgeLines -join "`n") + "`n", $utf8NoBom)
    $stdinEdge = Join-Path $testRoot 'wsl-stdin-edge.txt'
    $convEdge = [Guid]::NewGuid().ToString()
    $env:FAKE_WSL_STDIN_FILE = $stdinEdge
    $env:FAKE_CONVERSATION_ID = $convEdge
    $env:WORKER_RUN_GEMINI_WSL_EXE = $fakeWslStdin
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test brzegi', '-BriefFile', $briefEdge, '-Repo', $repo)
    Assert-Equal 'brzegi live exit' 0 $r.ExitCode
    $stdinEdgeRaw = if (Test-Path -LiteralPath $stdinEdge -PathType Leaf) { [System.IO.File]::ReadAllText($stdinEdge) } else { '' }
    $sentEdge = ''
    try {
        $ndEdge = $stdinEdgeRaw | ConvertFrom-Json -ErrorAction Stop
        $sentEdge = $ndEdge.message.content[0].text
    }
    catch {
        $sentEdge = '<blad parsowania stdin>'
    }
    Assert-True 'brzegi kropka' ($sentEdge.Contains('/mnt/d/projects/DTCode.')) $sentEdge
    Assert-True 'brzegi old' ($sentEdge.Contains('old:\projects\dtcode')) $sentEdge
    Assert-True 'brzegi kropka-podkat' ($sentEdge.Contains('/mnt/d/projects/DTCode/ZebraniFE/a.md.')) $sentEdge
    Assert-True 'brzegi srednik' ($sentEdge.Contains('/mnt/d/projects/DTCode/ZebraniFE/b.md;')) $sentEdge
    Assert-True 'brzegi dwukropek' ($sentEdge.Contains('/mnt/d/projects/DTCode/ZebraniFE/c.md:')) $sentEdge
    Assert-True 'brzegi tyldy' ($sentEdge.Contains('D:\projects\DTCode\sekret.txt')) $sentEdge
    $afterEdge = @(Get-ChildItem -LiteralPath $stateDir -Filter 'gemini-*.json' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    if ($afterEdge.Count -ge 1) {
        $stateE = Get-Content -LiteralPath $afterEdge[0].FullName -Raw | ConvertFrom-Json
        Assert-Equal 'brzegi pathsTranslated' 4 $stateE.geminiPathsTranslated
    }
    else {
        Assert-True 'brzegi rekord istnieje' $false 'brak rekordow'
    }

    # --- 20. 429 na koncie A: blokada windows, sekcja wsl nietknieta -----------
    $markWsl = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = '2026-11-01T08:00:00.000Z'; lastRunId = 'marker-wsl' }
    $markWin = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = $null; lastRunId = $null }
    [System.IO.File]::WriteAllText($kontaPath, ([ordered]@{ schemaVersion = 1; windows = $markWin; wsl = $markWsl } | ConvertTo-Json -Depth 6), $utf8NoBom)
    $convA429 = [Guid]::NewGuid().ToString()
    $fakeAgy429 = Join-Path $testRoot 'fake-agy-429.ps1'
    $fakeAgy429Lines = @(
        'Set-StrictMode -Version Latest',
        '$ErrorActionPreference = ''Stop''',
        '$stdinText = [Console]::In.ReadToEnd()',
        '$cid = $env:FAKE_CONVERSATION_ID',
        'Write-Output (''{"event":"init","conversation_id":"'' + $cid + ''"}'')',
        'Write-Output (''{"event":"result","result":{"conversation_id":"'' + $cid + ''","status":"ERROR","response":"","error":"Individual quota reached. Resets in 2h.","duration_seconds":0,"num_turns":1,"finished_reason":"error"}}'')',
        '[Console]::Error.WriteLine(''AGY_ERROR: {"short_error":"RESOURCE_EXHAUSTED (code 429)","status":"RESOURCE_EXHAUSTED","error_code":429}'')',
        'exit 0'
    )
    [System.IO.File]::WriteAllText($fakeAgy429, ($fakeAgy429Lines -join "`n") + "`n", $utf8NoBom)
    $env:FAKE_CONVERSATION_ID = $convA429
    $env:WORKER_RUN_AGY_EXE = $fakeAgy429
    $beforeA429 = [DateTime]::UtcNow
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test 429 A', '-BriefFile', $briefOk, '-Repo', $repo, '-GeminiPowod', 'test 429 konto A')
    Assert-Equal '429A exit' 3 $r.ExitCode
    Assert-True '429A komunikat konsoli' ($r.Output.Contains('konto Gemini A: 429, blokada do')) $r.Output
    $kontaA = Get-Content -LiteralPath $kontaPath -Raw | ConvertFrom-Json -DateKind String
    $blockedAOk = $false
    try {
        $rawA = $kontaA.windows.blockedUntil
        if ($rawA -is [DateTime]) {
            $actualA = $rawA
        }
        else {
            $actualA = [DateTime]::Parse([string]$rawA, $null, [System.Globalization.DateTimeStyles]::RoundtripKind)
        }
        $diffA = [Math]::Abs(($actualA.ToUniversalTime() - $beforeA429.AddHours(2).ToUniversalTime()).TotalMinutes)
        $blockedAOk = ($diffA -lt 2)
    }
    catch {
        $blockedAOk = $false
    }
    Assert-True '429A blockedUntil' $blockedAOk ("blockedUntil: " + $kontaA.windows.blockedUntil)
    Assert-Equal '429A wsl lastOkAt' '2026-11-01T08:00:00.000Z' ([string]$kontaA.wsl.lastOkAt)
    Assert-Equal '429A wsl lastRunId' 'marker-wsl' $kontaA.wsl.lastRunId
    Assert-True '429A wsl bez blokady' ($null -eq $kontaA.wsl.blockedUntil) ("blockedUntil: " + $kontaA.wsl.blockedUntil)
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 21. Cytat 429 w response/stdout: brak blokady --------------------------
    $cytatWin = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = '2026-11-01T07:00:00.000Z'; lastRunId = 'marker-cytat' }
    $cytatWsl = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = $null; lastRunId = $null }
    $cytatData = [ordered]@{ schemaVersion = 1; windows = $cytatWin; wsl = $cytatWsl }
    [System.IO.File]::WriteAllText($kontaPath, ($cytatData | ConvertTo-Json -Depth 6), $utf8NoBom)
    $beforeCytat = [System.IO.File]::ReadAllText($kontaPath)
    $convCytat = [Guid]::NewGuid().ToString()
    $fakeCytat = Join-Path $testRoot 'fake-agy-cytat.ps1'
    $fakeCytatLines = @(
        'Set-StrictMode -Version Latest',
        '$ErrorActionPreference = ''Stop''',
        '$stdinText = [Console]::In.ReadToEnd()',
        '$cid = $env:FAKE_CONVERSATION_ID',
        'Write-Output (''{"event":"init","conversation_id":"'' + $cid + ''"}'')',
        'Write-Output (''{"event":"result","result":{"conversation_id":"'' + $cid + ''","status":"ERROR","response":"Model pisze: Individual quota reached. Resets in 2h. Koniec cytatu.","error":"","num_turns":1,"finished_reason":"error"}}'')',
        'exit 1'
    )
    [System.IO.File]::WriteAllText($fakeCytat, ($fakeCytatLines -join "`n") + "`n", $utf8NoBom)
    $env:FAKE_CONVERSATION_ID = $convCytat
    $env:WORKER_RUN_AGY_EXE = $fakeCytat
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test cytat', '-BriefFile', $briefOk, '-Repo', $repo, '-GeminiPowod', 'test cytat 429 stdout')
    Assert-Equal 'cytat exit' 1 $r.ExitCode
    Assert-True 'cytat bez komunikatu 429' (-not $r.Output.Contains('429, blokada do')) $r.Output
    $afterCytat = [System.IO.File]::ReadAllText($kontaPath)
    Assert-Equal 'cytat plik nietkniety' $beforeCytat $afterCytat
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 22. Domyslny odczyt bez -GeminiHost nadal idzie na B (wsl) -------------
    $freeWin22 = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = $null; lastRunId = $null }
    $freeWsl22 = [ordered]@{ blockedUntil = $null; blockedMessage = $null; blockedRecordedAt = $null; lastOkAt = $null; lastRunId = $null }
    [System.IO.File]::WriteAllText($kontaPath, ([ordered]@{ schemaVersion = 1; windows = $freeWin22; wsl = $freeWsl22 } | ConvertTo-Json -Depth 6), $utf8NoBom)
    # Hak WORKER_RUN_GEMINI_WSL_EXE z sekcji 12/19 podstawia wsl.exe - na czas DryRun go zdejmujemy.
    Remove-Item Env:\WORKER_RUN_GEMINI_WSL_EXE -ErrorAction SilentlyContinue
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test domyslny odczyt 2', '-BriefFile', $briefOk, '-Repo', $repo, '-DryRun')
    Assert-Equal 'domyslny read2 exit' 0 $r.ExitCode
    Assert-True 'domyslny read2 wsl' ($r.Output.Contains('DRYRUN geminiHost=wsl ')) $r.Output
    Assert-True 'domyslny read2 gemini2' ($r.Output.Contains('gemini2')) $r.Output

    # --- 23. Model tylko-A: domyslnie konto A takze dla odczytu, bez powodu ---
    $env:WORKER_RUN_AGY_EXE = $dummyAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test tylko-A', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-carbon-high', '-DryRun')
    Assert-Equal 'tylko-A read exit' 0 $r.ExitCode
    Assert-True 'tylko-A read windows' ($r.Output.Contains('DRYRUN geminiHost=windows ')) $r.Output
    Assert-True 'tylko-A read bez bledu powodu' (-not $r.Output.Contains('odczyt Gemini idzie domyslnie na konto B')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test tylko-A sonnet', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'claude-sonnet-5-5-high', '-DryRun')
    Assert-Equal 'tylko-A sonnet exit' 0 $r.ExitCode
    Assert-True 'tylko-A sonnet windows' ($r.Output.Contains('DRYRUN geminiHost=windows ')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'write',
        '-Title', 'Test tylko-A write', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-carbon-high', '-DryRun')
    Assert-Equal 'tylko-A write exit' 0 $r.ExitCode
    Assert-True 'tylko-A write windows' ($r.Output.Contains('DRYRUN geminiHost=windows')) $r.Output
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 24. Model tylko-A na koncie B: odmowa przed startem -------------------
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test tylko-A wsl', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-carbon-high', '-DryRun')
    Assert-Equal 'tylko-A wsl exit' 1 $r.ExitCode
    Assert-True 'tylko-A wsl komunikat' ($r.Output.Contains("model 'gemini-4-carbon-high' jest tylko na koncie Gemini A - uzyj -GeminiHost windows (albo pomin -GeminiHost).")) $r.Output

    # --- 25. Sufiks -xhigh w nazwie modelu ------------------------------------
    $env:WORKER_RUN_AGY_EXE = $dummyAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test xhigh', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-carbon-xhigh', '-DryRun')
    Assert-Equal 'xhigh exit' 0 $r.ExitCode
    Assert-True 'xhigh effort' ($r.Output.Contains('effort=xhigh')) $r.Output
    Assert-True 'xhigh windows' ($r.Output.Contains('DRYRUN geminiHost=windows ')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test xhigh zgodny', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-carbon-xhigh', '-Effort', 'xhigh', '-DryRun')
    Assert-Equal 'xhigh zgodny exit' 0 $r.ExitCode
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test xhigh sprzeczny', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-carbon-xhigh', '-Effort', 'high', '-DryRun')
    Assert-Equal 'xhigh sprzeczny exit' 1 $r.ExitCode
    Assert-True 'xhigh sprzeczny komunikat' ($r.Output.Contains("ma efort zakodowany w nazwie ('xhigh')")) $r.Output
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 26. Zwykly model bez zmian: B domyslnie, A wymaga powodu -------------
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test zwykly read', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-3.8-flash-high', '-DryRun')
    Assert-Equal 'zwykly read exit' 0 $r.ExitCode
    Assert-True 'zwykly read wsl' ($r.Output.Contains('DRYRUN geminiHost=wsl ')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test zwykly powod', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-3.8-flash-high', '-DryRun')
    Assert-Equal 'zwykly powod exit' 1 $r.ExitCode
    Assert-True 'zwykly powod komunikat' ($r.Output.Contains('odczyt Gemini idzie domyslnie na konto B')) $r.Output

    # --- 27. Model tylko-A bez -GeminiHost: konto A, krotki powod w rekordzie --
    $convOnlyA = [Guid]::NewGuid().ToString()
    $env:FAKE_CONVERSATION_ID = $convOnlyA
    $env:WORKER_RUN_AGY_EXE = $fakeAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test tylko-A powod', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-carbon-high', '-GeminiPowod', '  krotki  ')
    Assert-Equal 'tylko-A powod exit' 0 $r.ExitCode
    $afterOnlyA = @(Get-ChildItem -LiteralPath $stateDir -Filter 'gemini-*.json' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    if ($afterOnlyA.Count -ge 1) {
        $stateOnlyA = Get-Content -LiteralPath $afterOnlyA[0].FullName -Raw | ConvertFrom-Json
        Assert-Equal 'tylko-A powod rekord' 'krotki' $stateOnlyA.geminiPowod
        Assert-Equal 'tylko-A powod host' 'windows' $stateOnlyA.geminiHost
    }
    else {
        Assert-True 'tylko-A powod rekord istnieje' $false 'brak rekordow'
    }
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'

    # --- 28. Helium i Hydrogen sa na A i B: odczyt domyslnie na B -------------
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test helium read', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-helium-high', '-DryRun')
    Assert-Equal 'helium read exit' 0 $r.ExitCode
    Assert-True 'helium read domyslnie B' ($r.Output.Contains('DRYRUN geminiHost=wsl ')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test hydrogen read', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-hydrogen-xhigh', '-DryRun')
    Assert-Equal 'hydrogen read exit' 0 $r.ExitCode
    Assert-True 'hydrogen read domyslnie B' ($r.Output.Contains('DRYRUN geminiHost=wsl ')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test hydrogen wsl', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-hydrogen-high', '-DryRun')
    Assert-Equal 'hydrogen wsl exit' 0 $r.ExitCode
    Assert-True 'hydrogen wsl konto B' ($r.Output.Contains('DRYRUN geminiHost=wsl ')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'windows', '-Access', 'read',
        '-Title', 'Test hydrogen A bez powodu', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-hydrogen-high', '-DryRun')
    Assert-Equal 'hydrogen A bez powodu exit' 1 $r.ExitCode
    Assert-True 'hydrogen A bez powodu komunikat' ($r.Output.Contains('odczyt Gemini idzie domyslnie na konto B')) $r.Output

    # --- 29. Neon jest tylko na A: odczyt bez -GeminiHost idzie na A --------------
    $env:WORKER_RUN_AGY_EXE = $fakeAgy
    $r = Invoke-Worker @('-Engine', 'gemini', '-Access', 'read',
        '-Title', 'Test neon read', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-neon-high', '-DryRun')
    $env:WORKER_RUN_AGY_EXE = Join-Path $testRoot 'nie-ma-agy.exe'
    Assert-Equal 'neon read exit' 0 $r.ExitCode
    Assert-True 'neon read na A' ($r.Output.Contains('DRYRUN geminiHost=windows ')) $r.Output
    $r = Invoke-Worker @('-Engine', 'gemini', '-GeminiHost', 'wsl', '-Access', 'read',
        '-Title', 'Test neon wsl', '-BriefFile', $briefOk, '-Repo', $repo,
        '-Model', 'gemini-4-neon-high', '-DryRun')
    Assert-Equal 'neon wsl exit' 1 $r.ExitCode
    Assert-True 'neon wsl odmowa' ($r.Output.Contains("model 'gemini-4-neon-high' jest tylko na koncie Gemini A")) $r.Output
}
finally {
    $env:USERPROFILE = $origUserProfile
    if ($null -eq $origAgyExe) { Remove-Item Env:\WORKER_RUN_AGY_EXE -ErrorAction SilentlyContinue } else { $env:WORKER_RUN_AGY_EXE = $origAgyExe }
    if ($null -eq $origWslExe) { Remove-Item Env:\WORKER_RUN_GEMINI_WSL_EXE -ErrorAction SilentlyContinue } else { $env:WORKER_RUN_GEMINI_WSL_EXE = $origWslExe }
    if ($null -eq $origArgsFile) { Remove-Item Env:\FAKE_WSL_ARGS_FILE -ErrorAction SilentlyContinue } else { $env:FAKE_WSL_ARGS_FILE = $origArgsFile }
    if ($null -eq $origConvId) { Remove-Item Env:\FAKE_CONVERSATION_ID -ErrorAction SilentlyContinue } else { $env:FAKE_CONVERSATION_ID = $origConvId }
    if ($null -eq $origStdinFile) { Remove-Item Env:\FAKE_WSL_STDIN_FILE -ErrorAction SilentlyContinue } else { $env:FAKE_WSL_STDIN_FILE = $origStdinFile }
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
