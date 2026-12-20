# Testy worker-wonder-cap.ps1 - samodzielny skrypt pwsh, bez Pestera.
# Uruchomienie: pwsh -NoProfile -File worker-wonder-cap.tests.ps1
# Tworzy katalog w $env:TEMP z syntetycznymi rekordami i go sprzata. Nie dotyka
# prawdziwego katalogu stanu.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'worker-wonder-cap.ps1')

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

$testRoot = Join-Path $env:TEMP ("wonder-cap-tests-" + [Guid]::NewGuid().ToString('N'))
$counter = 0

function New-CaseDir {
    $script:counter++
    $dir = Join-Path $testRoot "case$($script:counter)"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    return $dir
}

function Add-Record {
    param(
        [string]$Dir,
        [datetime]$StartedUtc,
        [string]$Model = 'muse-wonder-full-1.0-contributor',
        [string]$Status = 'done',
        [string]$Prefix = 'spark'
    )
    $script:counter++
    $record = [ordered]@{
        schemaVersion = 1
        id            = "$Prefix-test-$($script:counter)"
        engine        = 'spark'
        model         = $Model
        status        = $Status
        startedAt     = $StartedUtc.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
    }
    $path = Join-Path $Dir "$Prefix-test-$($script:counter).json"
    [System.IO.File]::WriteAllText($path, ($record | ConvertTo-Json), [System.Text.UTF8Encoding]::new($false))
}

try {
    New-Item -ItemType Directory -Force -Path $testRoot | Out-Null
    $utc = [System.DateTimeKind]::Utc

    # --- Tydzien: now = niedziela 2026-11-08 12:00 UTC, tydzien od pon. 2026-11-02 ---
    # Rekordy pon.-pt. (00:30 i 06:00 UTC) - na pewno przed lokalna polnoca niedzieli
    # w kazdej strefie, wiec nie wpadaja w limit dzienny.
    $nowWeek = [datetime]::new(2026, 11, 8, 12, 0, 0, $utc)
    $weekSlots = foreach ($d in 2..6) {
        [datetime]::new(2026, 11, $d, 0, 30, 0, $utc)
        [datetime]::new(2026, 11, $d, 6, 0, 0, $utc)
    }
    foreach ($n in 9, 10, 11) {
        $dir = New-CaseDir
        $slots = @($weekSlots)
        for ($i = 0; $i -lt $n; $i++) {
            $slot = if ($i -lt $slots.Count) { $slots[$i] } else { [datetime]::new(2026, 11, 7, 3, 0, 0, $utc) }
            Add-Record -Dir $dir -StartedUtc $slot
        }
        $count = Get-WonderRunCount -StateDir $dir -NowUtc $nowWeek
        $cap = Test-WonderCap -Count $count
        Assert-Equal "tydzien n=$n Week" $n $count.Week
        Assert-Equal "tydzien n=$n Day" 0 $count.Day
        Assert-Equal "tydzien n=$n Allowed" ($n -lt 10) $cap.Allowed
    }

    # --- Dzien: now = sroda 2026-11-04 12:00 UTC ---------------------------------
    $nowDay = [datetime]::new(2026, 11, 4, 12, 0, 0, $utc)
    $dayProbe = Get-WonderRunCount -StateDir (New-CaseDir) -NowUtc $nowDay
    $dayStartUtc = $dayProbe.DayStartLocal.ToUniversalTime()
    foreach ($n in 2, 3, 4) {
        $dir = New-CaseDir
        for ($i = 0; $i -lt $n; $i++) {
            Add-Record -Dir $dir -StartedUtc $dayStartUtc.AddMinutes(1 + $i)
        }
        $count = Get-WonderRunCount -StateDir $dir -NowUtc $nowDay
        $cap = Test-WonderCap -Count $count
        Assert-Equal "dzien n=$n Day" $n $count.Day
        Assert-Equal "dzien n=$n Allowed" ($n -lt 3) $cap.Allowed
    }

    # --- Rekord sprzed lokalnej polnocy nie liczy sie do Day (liczy do Week) -------
    $dir = New-CaseDir
    Add-Record -Dir $dir -StartedUtc $dayStartUtc.AddSeconds(-1)
    Add-Record -Dir $dir -StartedUtc $dayStartUtc.AddSeconds(1)
    $count = Get-WonderRunCount -StateDir $dir -NowUtc $nowDay
    Assert-Equal 'polnoc: Day' 1 $count.Day
    Assert-Equal 'polnoc: Week' 2 $count.Week

    # --- Statusy, model Spark, plik uszkodzony ----------------------------------
    $dir = New-CaseDir
    $base = [datetime]::new(2026, 11, 3, 6, 0, 0, $utc)
    foreach ($status in 'running', 'done', 'failed', 'killed') {
        Add-Record -Dir $dir -StartedUtc $base -Status $status
    }
    Add-Record -Dir $dir -StartedUtc $base -Model 'muse-spark-1.3-contributor'
    Add-Record -Dir $dir -StartedUtc $base -Model 'muse-wonder-1.0' -Status 'failed'
    Add-Record -Dir $dir -StartedUtc $base -Model 'MUSE-WONDER-1.0-CONTRIBUTOR'
    Add-Record -Dir $dir -StartedUtc $base -Prefix 'codex' -Model 'gpt-6.1-sol'
    $count = Get-WonderRunCount -StateDir $dir -NowUtc $nowWeek
    Assert-Equal 'statusy+modele Week' 6 $count.Week
    Assert-Equal 'statusy+modele Skipped' 0 $count.Skipped

    [System.IO.File]::WriteAllText((Join-Path $dir 'spark-uszkodzony.json'), '{ to nie jest json', [System.Text.UTF8Encoding]::new($false))
    [System.IO.File]::WriteAllText((Join-Path $dir 'spark-bez-pola.json'), '{"model":"muse-wonder-1.0"}', [System.Text.UTF8Encoding]::new($false))
    $threw = $false
    try { $count = Get-WonderRunCount -StateDir $dir -NowUtc $nowWeek } catch { $threw = $true }
    Assert-Equal 'uszkodzony: brak wyjatku' $false $threw
    Assert-Equal 'uszkodzony: Skipped' 2 $count.Skipped
    Assert-Equal 'uszkodzony: Week bez zmian' 6 $count.Week

    # --- Granica tygodnia: pon. 00:00:30 UTC, rekord z niedzieli 23:59:59 UTC ------
    $dir = New-CaseDir
    Add-Record -Dir $dir -StartedUtc ([datetime]::new(2026, 11, 8, 23, 59, 59, $utc))
    $nowMonday = [datetime]::new(2026, 11, 9, 0, 0, 30, $utc)
    $count = Get-WonderRunCount -StateDir $dir -NowUtc $nowMonday
    Assert-Equal 'granica tygodnia: Week' 0 $count.Week
    Assert-Equal 'granica tygodnia: WeekStartUtc' ([datetime]::new(2026, 11, 9, 0, 0, 0, $utc)) $count.WeekStartUtc
    Assert-Equal 'granica tygodnia: NextWeekResetUtc' ([datetime]::new(2026, 11, 16, 0, 0, 0, $utc)) $count.NextWeekResetUtc
    Add-Record -Dir $dir -StartedUtc ([datetime]::new(2026, 11, 9, 0, 0, 0, $utc))
    $count = Get-WonderRunCount -StateDir $dir -NowUtc $nowMonday
    Assert-Equal 'granica tygodnia: rekord o 00:00:00 liczy sie' 1 $count.Week

    # --- Brak katalogu stanu ------------------------------------------------------
    $count = Get-WonderRunCount -StateDir (Join-Path $testRoot 'nie-ma') -NowUtc $nowWeek
    Assert-Equal 'brak katalogu: Week' 0 $count.Week
}
finally {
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
