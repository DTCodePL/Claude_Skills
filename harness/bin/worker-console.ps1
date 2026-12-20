# Zwiezla konsola worker-run.ps1 (-Console summary|full) - dot-sourcowany przez
# worker-run.ps1 tak samo jak worker-wonder-cap.ps1. Przewaznie czyste funkcje:
# migawki repo (wylacznie odczyt gita), porownanie migawek i skladanie raportu
# koncowego. Nie pisza na konsole ani do logu - zwracaja dane. Wyjatkiem jest
# Write-WorkerConsoleSummary, ktora wypisuje raport (Write-Host) i nigdy nie
# rzuca - blad formatowania zamienia w jedna linie z komunikatem.

# --- Pomocnicza: SHA-256 zawartosci pliku albo '<usuniety>' -------------------
# $RelPath to sciezka wzgledna (separatory '/' jak z git status). Brak pliku,
# katalog zamiast pliku albo blad odczytu (np. blokada) daje '<usuniety>' -
# migawka ma byc calkowita i nigdy nie rzucac na pojedynczym pliku.
function Get-RepoSnapshotFileHash {
    param(
        [Parameter(Mandatory)]
        [string]$Repo,

        [Parameter(Mandatory)]
        [string]$RelPath
    )

    try {
        $fullPath = Join-Path $Repo $RelPath
        if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
            return '<usuniety>'
        }
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try {
            $stream = [System.IO.File]::OpenRead($fullPath)
            try {
                $hashBytes = $sha.ComputeHash($stream)
            }
            finally {
                $stream.Close()
            }
        }
        finally {
            $sha.Dispose()
        }
        return ([System.BitConverter]::ToString($hashBytes) -replace '-', '').ToLowerInvariant()
    }
    catch {
        return '<usuniety>'
    }
}

# --- Migawka brudnych plikow repo --------------------------------------------
# Zwraca $null, gdy $Repo nie jest repozytorium git (nie blad - wrapper chodzi
# tez poza gitem). W przeciwnym razie slownik: sciezka wzgledna -> obiekt
# o polach Hash (SHA-256 zawartosci albo '<usuniety>') i Status (dwuznakowy
# status XY z 'git status --porcelain=v1', np. ' M', '??', 'A '). Sciezki
# wylacznie z 'git status --porcelain=v1 -z --untracked-files=all' (samo
# status jest odczytem; hashe liczone z plikow na dysku). Przy zmianie nazwy
# (R, takze C przy status.renames=copies - ten sam ksztalt -z) uwzglednia
# obie sciezki: nowa i dawna (osobne pole za wpisem), kazda hashowana z dysku
# (dawnej zwykle juz nie ma -> '<usuniety>'); dawna dostaje ten sam Status
# co wpis zmiany nazwy. Rzuca tylko, gdy gita nie ma w PATH - wywolujacy
# lapie to jako blad migawki (ostrzezenie, Changes = $null).
function Get-RepoSnapshot {
    param(
        [Parameter(Mandatory)]
        [string]$Repo
    )

    $gitCommand = Get-Command git -CommandType Application -ErrorAction SilentlyContinue
    if ($null -eq $gitCommand) {
        throw 'git nie jest dostepny w PATH'
    }

    $rawOutput = & git -C $Repo status --porcelain=v1 -z --untracked-files=all 2>$null
    if ($LASTEXITCODE -ne 0) {
        return $null
    }
    $statusText = if ($null -eq $rawOutput) { '' } else { [string]::Join("`n", @($rawOutput)) }

    $snapshot = @{}
    $fields = $statusText -split "`0"
    $fieldIndex = 0
    while ($fieldIndex -lt $fields.Count) {
        $entry = $fields[$fieldIndex]
        $fieldIndex++
        if ([string]::IsNullOrEmpty($entry) -or $entry.Length -lt 4) {
            continue
        }
        $relPath = $entry.Substring(3)
        if ([string]::IsNullOrEmpty($relPath)) {
            continue
        }
        $xyStatus = $entry.Substring(0, 2)
        $snapshot[$relPath] = [pscustomobject]@{
            Hash   = Get-RepoSnapshotFileHash -Repo $Repo -RelPath $relPath
            Status = $xyStatus
        }
        $xStatus = $entry[0]
        $yStatus = $entry[1]
        if ($xStatus -eq 'R' -or $yStatus -eq 'R' -or $xStatus -eq 'C' -or $yStatus -eq 'C') {
            # Zmiana nazwy: po wpisie idzie osobne pole z dawna sciezka.
            if ($fieldIndex -lt $fields.Count) {
                $oldPath = $fields[$fieldIndex]
                $fieldIndex++
                if (-not [string]::IsNullOrEmpty($oldPath)) {
                    $snapshot[$oldPath] = [pscustomobject]@{
                        Hash   = Get-RepoSnapshotFileHash -Repo $Repo -RelPath $oldPath
                        Status = $xyStatus
                    }
                }
            }
        }
    }
    return $snapshot
}

# --- Pomocnicze: odczyt pol wpisu migawki ------------------------------------
# Wpis to obiekt { Hash, Status } z Get-RepoSnapshot; zwykly string jest
# traktowany jak sam Hash bez znanego statusu (zgodnosc wstecz).
function Get-WorkerSnapshotHash {
    param($Entry)

    if ($Entry -is [string]) {
        return $Entry
    }
    return [string]$Entry.Hash
}
function Get-WorkerSnapshotStatus {
    param($Entry)

    if ($Entry -is [string]) {
        return ''
    }
    return [string]$Entry.Status
}

# --- Porownanie migawek -------------------------------------------------------
# Zwraca posortowana liste wpisow: 'nowy <sciezka>' (tylko w After i status
# '??' albo X = 'A', 'R' albo 'C' - cel zmiany nazwy/kopii; dawna sciezka
# zmiany nazwy dziedziczy ten sam status, ale ze wzgledu na hash '<usuniety>'
# lapie sie na 'usuniety'), 'usuniety <sciezka>' (tylko w After albo w obu,
# ale After ma hash '<usuniety>'), 'zmieniony <sciezka>' (tylko w After
# w kazdym innym razie - plik sledzony, czysty przed startem - albo w obu
# przy innym hashu) i 'wrocil do HEAD <sciezka>' (tylko w Before).
# Gdy ktorys argument to $null, zwraca $null (brak migawki -> brak bloku
# zmian). Brak roznic to pusta (nie-$null) lista - naglowek z N=0.
function Compare-RepoSnapshot {
    param(
        $Before,

        $After
    )

    if ($null -eq $Before -or $null -eq $After) {
        return $null
    }

    $entries = [System.Collections.Generic.List[string]]::new()
    foreach ($afterKey in $After.Keys) {
        if (-not $Before.ContainsKey($afterKey)) {
            $afterStatus = Get-WorkerSnapshotStatus $After[$afterKey]
            $afterHash = Get-WorkerSnapshotHash $After[$afterKey]
            # Cel zmiany nazwy/kopii (X = 'R'/'C') to nowa sciezka w repo.
            # Warunek na hash: dawna sciezka zmiany nazwy (osobny wpis
            # z Get-RepoSnapshot) ma ten sam status, ale plik juz nie
            # istnieje - ona ma zostac 'usuniety' (galaz ponizej).
            $afterIsRenameTarget = ($afterStatus.StartsWith('R') -or $afterStatus.StartsWith('C')) -and $afterHash -ne '<usuniety>'
            if ($afterStatus -eq '??' -or $afterStatus.StartsWith('A') -or $afterIsRenameTarget) {
                $entries.Add("nowy $afterKey")
            }
            elseif ($afterHash -eq '<usuniety>') {
                $entries.Add("usuniety $afterKey")
            }
            else {
                $entries.Add("zmieniony $afterKey")
            }
        }
        elseif ((Get-WorkerSnapshotHash $Before[$afterKey]) -ne (Get-WorkerSnapshotHash $After[$afterKey])) {
            if ((Get-WorkerSnapshotHash $After[$afterKey]) -eq '<usuniety>') {
                $entries.Add("usuniety $afterKey")
            }
            else {
                $entries.Add("zmieniony $afterKey")
            }
        }
    }
    foreach ($beforeKey in $Before.Keys) {
        if (-not $After.ContainsKey($beforeKey)) {
            $entries.Add("wrocil do HEAD $beforeKey")
        }
    }

    # Przecinek: zwraca liste jako jeden obiekt (bez niego pusta lista
    # zapadlaby sie do $null u wywolujacego i zniklby naglowek z N=0).
    $sortedEntries = [System.Collections.Generic.List[string]]::new()
    foreach ($sortedEntry in ($entries | Sort-Object)) {
        $sortedEntries.Add($sortedEntry)
    }
    return ,$sortedEntries
}

# --- Pomocnicza: wiersze wiadomosci (bez koncowych pustych) ------------------
function Split-WorkerMessageLines {
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Text
    )

    $splitLines = @($Text -split '\r?\n')
    $endIndex = $splitLines.Count
    while ($endIndex -gt 0 -and [string]::IsNullOrWhiteSpace($splitLines[$endIndex - 1])) {
        $endIndex--
    }
    if ($endIndex -le 0) {
        return @()
    }
    return @($splitLines[0..($endIndex - 1)])
}

# --- Raport koncowy na konsole (tryb 'summary') -------------------------------
# Zwraca string[]: naglowek raportu, tresc, blok zmian (gdy Changes znane)
# i stopke z logiem. Zrodlo raportu: codex bierze -LastMessageText
# ('ostatnia wiadomosc'), gemini bierze -ResultText (tekst 'response' ze
# zdarzenia 'result', wyciagniety przez wywolujacego - Get-LastGeminiResultEvent
# zostaje w worker-run.ps1 razem z logika retry/sesji; tu trafia gotowy tekst),
# w pozostalych przypadkach niepuste linie strumienia ('strumien, N linii').
# Raport dluzszy niz MaxReportLines (domyslnie 200) jest ucinany ze srodka:
# pierwsze linie, wiersz '(pominieto K ...)' i ostatnie linie (przy 200 jest
# to 160 + 40). Puste wyjscie daje wiersz '(brak ...)'. -RunStatus (domyslnie
# 'done') to status z linii koncowej worker-run ('done', 'failed', ...).
# Gdy jest inny niz 'done', a raport pochodzi z ostatniej wiadomosci albo
# wyniku (nie ze strumienia), za raportem dopisywany jest ogon strumienia:
# naglowek 'ostatnie linie strumienia (przebieg nieudany):' i do 20 ostatnich
# niepustych linii -Lines (wlacznie z '[stderr] ...'). Raport ze strumienia
# ani status 'done' ogona nie dodaja. Blok zmian: ostrzezenie dla -Access
# read przy niepustej liscie, naglowek z N, do MaxChangeLines pozycji
# i wiersz '(+M kolejnych ...)'.
function Format-WorkerConsoleSummary {
    param(
        [Parameter(Mandatory)]
        [string]$Engine,

        [Parameter(Mandatory)]
        [string]$Access,

        [string[]]$Lines,

        [string]$LastMessageText,

        [string]$ResultText,

        $Changes,

        [Parameter(Mandatory)]
        [string]$LogPath,

        [int]$MaxReportLines = 200,

        [int]$MaxChangeLines = 30,

        [string]$RunStatus = 'done'
    )

    $output = [System.Collections.Generic.List[string]]::new()

    $reportLines = @()
    $reportSource = $null
    if ($Engine -eq 'codex' -and -not [string]::IsNullOrWhiteSpace($LastMessageText)) {
        $reportSource = 'ostatnia wiadomosc'
        $reportLines = @(Split-WorkerMessageLines -Text $LastMessageText)
    }
    elseif ($Engine -eq 'gemini' -and -not [string]::IsNullOrWhiteSpace($ResultText)) {
        $reportSource = 'wynik'
        $reportLines = @(Split-WorkerMessageLines -Text $ResultText)
    }
    else {
        $streamLines = @($Lines | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        if ($streamLines.Count -gt 0) {
            $reportSource = "strumien, $($streamLines.Count) linii"
            $reportLines = $streamLines
        }
    }

    if ($null -eq $reportSource) {
        $output.Add('worker-run: (brak wyjscia workera)')
    }
    else {
        $output.Add("worker-run: --- raport workera ($reportSource) ---")
        $shownReport = @($reportLines)
        if ($reportLines.Count -gt $MaxReportLines) {
            # Uciecie ze srodka: poczatek raportu (tam stoja znaleziska) plus
            # ogon. Podzial glowa:ogon 4:1 (przy domyslnych 200 daje 160+40);
            # ogon najwyzej 40 linii i co najmniej 1.
            $cutCount = $reportLines.Count - $MaxReportLines
            $tailCount = [Math]::Min(40, [Math]::Max(1, [int][Math]::Floor($MaxReportLines / 5)))
            if ($tailCount -gt $MaxReportLines) {
                $tailCount = $MaxReportLines
            }
            $headCount = $MaxReportLines - $tailCount
            $shownReport = @()
            if ($headCount -gt 0) {
                $shownReport += @($reportLines | Select-Object -First $headCount)
            }
            $shownReport += "worker-run: (pominieto $cutCount linii ze srodka raportu; pelny log: $LogPath)"
            if ($tailCount -gt 0) {
                $shownReport += @($reportLines | Select-Object -Last $tailCount)
            }
        }
        foreach ($reportLine in $shownReport) {
            $output.Add($reportLine)
        }
    }

    if ($RunStatus -ne 'done' -and ($reportSource -eq 'ostatnia wiadomosc' -or $reportSource -eq 'wynik')) {
        # Przebieg nieudany, a raport nie pochodzi ze strumienia - dopisz
        # jego ogon (tam zwykle stoi powod porazki). Raport ze strumienia
        # juz strumien pokazuje (bez dublowania); '(brak wyjscia)' oznacza
        # pusty strumien, wiec ogon nie ma sensu.
        $output.Add('worker-run: ostatnie linie strumienia (przebieg nieudany):')
        $tailLines = @($Lines | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Last 20)
        foreach ($tailLine in $tailLines) {
            $output.Add($tailLine)
        }
    }

    # Jawnie podana pusta lista (@() albo pusta z Compare-RepoSnapshot) tez
    # pokazuje blok (N=0); $null i brak parametru go pomijaja. Samo
    # '$null -ne $Changes' nie odrozni @() od $null, stad test na ICollection.
    $changesKnown = $PSBoundParameters.ContainsKey('Changes') -and (($null -ne $Changes) -or ($Changes -is [System.Collections.ICollection]))
    if ($changesKnown) {
        $changeItems = @($Changes)
        if ($Access -eq 'read' -and $changeItems.Count -gt 0) {
            $output.Add('worker-run: UWAGA: przebieg tylko do odczytu, a pliki w repo sie zmienily (moze to byc praca innego procesu)')
        }
        $output.Add("worker-run: --- zmiany w repo w trakcie przebiegu: $($changeItems.Count) ---")
        $shownChanges = @($changeItems | Select-Object -First $MaxChangeLines)
        foreach ($changeEntry in $shownChanges) {
            $output.Add("worker-run: $changeEntry")
        }
        if ($changeItems.Count -gt $MaxChangeLines) {
            $moreCount = $changeItems.Count - $MaxChangeLines
            $output.Add("worker-run: (+$moreCount kolejnych, pelna lista w logu)")
        }
    }

    $output.Add("worker-run: pelny log: $LogPath")
    return $output.ToArray()
}

# --- Wypisanie raportu koncowego (tryb 'summary') ------------------------------
# Wola Format-WorkerConsoleSummary z tymi samymi parametrami i wypisuje
# wynik na konsole (Write-Host, wiersz po wierszu). Nigdy nie rzuca: blad
# formatowania albo wypisywania zamienia w jedna linie
# 'worker-run: (blad podsumowania konsoli: <komunikat>; pelny log: <LogPath>)',
# zeby awaria podsumowania nie przerwala worker-run.ps1 przed linia koncowa
# ani nie zmienila kodu wyjscia. Nic nie zwraca (sukces leci na konsole,
# nie do potoku).
function Write-WorkerConsoleSummary {
    param(
        [Parameter(Mandatory)]
        [string]$Engine,

        [Parameter(Mandatory)]
        [string]$Access,

        [string[]]$Lines,

        [string]$LastMessageText,

        [string]$ResultText,

        $Changes,

        [Parameter(Mandatory)]
        [string]$LogPath,

        [int]$MaxReportLines = 200,

        [int]$MaxChangeLines = 30,

        [string]$RunStatus = 'done'
    )

    try {
        $formatParams = @{
            Engine          = $Engine
            Access          = $Access
            Lines           = $Lines
            LastMessageText = $LastMessageText
            ResultText      = $ResultText
            LogPath         = $LogPath
            MaxReportLines  = $MaxReportLines
            MaxChangeLines  = $MaxChangeLines
            RunStatus       = $RunStatus
        }
        # Format rozroznia jawnie podane -Changes (takze @()) od
        # pominietego - przekaz je tylko, gdy wywolujacy je podal.
        if ($PSBoundParameters.ContainsKey('Changes')) {
            $formatParams['Changes'] = $Changes
        }
        $summaryLines = Format-WorkerConsoleSummary @formatParams
        foreach ($summaryLine in $summaryLines) {
            Write-Host $summaryLine
        }
    }
    catch {
        $summaryError = if ($_.Exception) { $_.Exception.Message } else { [string]$_ }
        try {
            Write-Host "worker-run: (blad podsumowania konsoli: $summaryError; pelny log: $LogPath)"
        }
        catch { }
    }
}
