# Limit przebiegow modelu Wonder (Muse) - dot-sourcowany przez worker-run.ps1.
# Tylko odczyt plikow stanu; zadnych innych efektow ubocznych. Funkcje nie wolaja
# Get-Date - "teraz" dostaja jako -NowUtc (testowalnosc).
#
# Zrodlo limitow: regula 8 globalnego CLAUDE.md (2026-11-01). Przebieg Wondera
# zuzywa ok. 5 % tygodniowej puli Muse (Spark ok. 0,07 %); limit istnial tylko
# w prozie i Wonder wyczerpywal tydzien w 2-3 dni.
$WonderWeekLimit = 10
$WonderDayLimit = 3

# Zlicza przebiegi Wondera zapisane w katalogu stanu: pliki spark-*.json, ktorych
# 'model' zawiera 'wonder' (bez wzgledu na wielkosc liter) - KAZDY status
# (running/done/failed/killed; 429 tez zuzywa pule).
#   Tydzien: startedAt >= poniedzialek 00:00:00 UTC biezacego tygodnia (reset puli
#            Muse to poniedzialek 00:00 UTC).
#   Dzien:   startedAt >= polnoc czasu lokalnego (strefa systemu) dnia, w ktorym
#            wypada NowUtc po konwersji na czas lokalny.
# Plik nieczytelny / bez startedAt / bez model -> pomijany i liczony w Skipped.
function Get-WonderRunCount {
    param(
        [Parameter(Mandatory)]
        [string]$StateDir,

        [Parameter(Mandatory)]
        [datetime]$NowUtc
    )

    if ($NowUtc.Kind -eq [System.DateTimeKind]::Unspecified) {
        $NowUtc = [System.DateTime]::SpecifyKind($NowUtc, [System.DateTimeKind]::Utc)
    }
    $nowU = $NowUtc.ToUniversalTime()

    # Poniedzialek 00:00 UTC: DayOfWeek Monday=1 ... Sunday=0 -> dni od poniedzialku.
    $daysSinceMonday = ([int]$nowU.DayOfWeek + 6) % 7
    $weekStartUtc = [System.DateTime]::SpecifyKind($nowU.Date.AddDays(-$daysSinceMonday), [System.DateTimeKind]::Utc)
    $nextWeekResetUtc = $weekStartUtc.AddDays(7)

    $nowLocal = $nowU.ToLocalTime()
    $dayStartLocal = $nowLocal.Date
    $dayStartUtc = $dayStartLocal.ToUniversalTime()
    $nextDayResetLocal = $dayStartLocal.AddDays(1)

    $week = 0
    $day = 0
    $skipped = 0

    if (Test-Path -LiteralPath $StateDir -PathType Container) {
        $files = Get-ChildItem -LiteralPath $StateDir -Filter 'spark-*.json' -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -ieq '.json' }
        foreach ($file in $files) {
            try {
                $record = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop | ConvertFrom-Json -DateKind String -ErrorAction Stop
                $startedProp = $record.PSObject.Properties['startedAt']
                $modelProp = $record.PSObject.Properties['model']
                if ($null -eq $startedProp -or $null -eq $modelProp) { $skipped++; continue }
                $startedText = [string]$startedProp.Value
                $modelText = [string]$modelProp.Value
                if ([string]::IsNullOrWhiteSpace($startedText) -or [string]::IsNullOrWhiteSpace($modelText)) { $skipped++; continue }

                $startedUtc = [System.DateTime]::MinValue
                $styles = [System.Globalization.DateTimeStyles]::AssumeUniversal -bor [System.Globalization.DateTimeStyles]::AdjustToUniversal
                if (-not [System.DateTime]::TryParse($startedText, [System.Globalization.CultureInfo]::InvariantCulture, $styles, [ref]$startedUtc)) {
                    $skipped++
                    continue
                }
            }
            catch {
                $skipped++
                continue
            }

            if ($modelText -notmatch '(?i)wonder') { continue }
            if ($startedUtc -ge $weekStartUtc) { $week++ }
            if ($startedUtc -ge $dayStartUtc) { $day++ }
        }
    }

    return [pscustomobject]@{
        Week              = $week
        Day               = $day
        Skipped           = $skipped
        WeekStartUtc      = $weekStartUtc
        NextWeekResetUtc  = $nextWeekResetUtc
        DayStartLocal     = $dayStartLocal
        NextDayResetLocal = $nextDayResetLocal
    }
}

# Odmowa, gdy ZAPISANYCH przebiegow jest juz Week >= WeekLimit albo Day >= DayLimit
# (start 11. w tygodniu albo 4. w dniu jest odmowiony; 10. i 3. przechodza).
# Reason zawsze niesie liczniki i terminy resetu (czas lokalny), ASCII.
function Test-WonderCap {
    param(
        [Parameter(Mandatory)]
        $Count,

        [int]$WeekLimit = $WonderWeekLimit,

        [int]$DayLimit = $WonderDayLimit
    )

    $weekReset = $Count.NextWeekResetUtc.ToLocalTime().ToString('dd.MM HH:mm', [System.Globalization.CultureInfo]::InvariantCulture)
    $dayReset = $Count.NextDayResetLocal.ToString('dd.MM HH:mm', [System.Globalization.CultureInfo]::InvariantCulture)
    $reason = "tydzien $($Count.Week)/$WeekLimit (reset pon. $weekReset czasu lokalnego), dzien $($Count.Day)/$DayLimit (reset $dayReset)"
    $allowed = ($Count.Week -lt $WeekLimit) -and ($Count.Day -lt $DayLimit)

    return [pscustomobject]@{
        Allowed = $allowed
        Reason  = $reason
    }
}
