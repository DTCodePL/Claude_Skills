# dtcode-guard - hook PreToolUse dla agy (Antigravity CLI). Dwa niezalezne
# matchery w hooks.json wskazuja na TEN SAM skrypt:
#   1. "run_command"  - ocenia CommandLine (git/npm/npx/yarn/pnpm/rm/...).
#   2. narzedzia zapisu plikow ("write_file|edit_file" od agy 1.4.x, plus stare
#      "write_to_file|replace_file_content|multi_replace_file_content|sed_file|
#      notebook_edit") - ocenia sciezke docelowa, poza D:\projects\DTCode
#      i %TEMP% -> deny.
#
# Kontrakt (docs/hooks.md): stdin = JSON {"toolCall":{"name":"...","args":{...}}},
# stdout = JSON {"decision":"allow|deny|ask|force_ask","reason":"..."}. Uruchamiane
# przez agy jako `cmd /c pwsh -NoProfile -NonInteractive -File dtcode-guard.ps1`
# (docs/hooks.md: "run via ... cmd /c on Windows").
#
# Zasada "fail closed": KAZDY blad (parsowanie JSON, brak pola, wyjatek, brak
# rozpoznanej sciezki w narzedziu zapisu) konczy sie {"decision":"deny"} - nigdy
# nie przepuszczamy wywolania, ktorego nie zrozumielismy.
#
# Polecenia/zapisy dopasowane do wzorcow ponizej sa ZAWSZE blokowane (deny),
# niezaleznie od trybu (read/write) - to twarda blokada niezalezna od
# --dangerously-skip-permissions. Wszystko inne dostaje "ask" - oddaje decyzje
# zwyklemu mechanizmowi uprawnien agy (permissions.allow w settings.json /
# --dangerously-skip-permissions procesu potomnego) - zweryfikowane empirycznie
# w ramach Zadania (patrz raport wykonawcy): w trybie write "ask" przechodzi
# (--dangerously-skip-permissions auto-approves), w trybie read headless "ask"
# konczy sie auto-odmowa, bo "command"/zapis nie sa w permissions.allow.
#
# Nazwy narzedzi zapisu i pole "TargetFile" dla write_to_file sa zmierzone na
# zywo (transkrypt realnego przebiegu agy -Access write, 2026-09-24 - lista
# "tools" w zdarzeniu "init" plus tool_info.parameters.TargetFile). Pole dla
# replace_file_content/multi_replace_file_content/sed_file/notebook_edit NIE
# zostalo potwierdzone na zywo (zaden probny brief ich nie uzyl) - stad
# przeszukujemy kilka prawdopodobnych nazw pola (patrz $pathArgKeys) i, gdy
# zadna nie pasuje, failujemy closed (deny) zamiast zgadywac milczaco.

$ErrorActionPreference = 'Stop'

function Write-Decision {
    param(
        [Parameter(Mandatory)] [string]$Decision,
        [string]$Reason
    )
    $obj = [ordered]@{ decision = $Decision }
    if ($Reason) { $obj['reason'] = $Reason }
    # -Compress: jedna linia, bez BOM (Out-String + Write-Host dopisuje CRLF, ale
    # parser JSON po drugiej stronie ma to gdzies - liczy sie poprawny JSON na stdout).
    $json = $obj | ConvertTo-Json -Compress
    [Console]::Out.Write($json)
}

# Log diagnostyczny (best-effort, NIGDY nie blokuje decyzji) - do weryfikacji
# empirycznej zachowania "ask" w trybie read/write (Zadanie, punkt 4) i do sprawdzenia,
# czy WORKER_RUN_ACCESS jest dziedziczone przez agy -> hook.
function Write-DiagLog {
    param([string]$Line)
    try {
        $logDir = 'C:\Users\Damian\.gemini\config\hooks'
        $logPath = Join-Path $logDir 'dtcode-guard.log'
        $stamp = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
        $access = if ($env:WORKER_RUN_ACCESS) { $env:WORKER_RUN_ACCESS } else { '(brak)' }
        Add-Content -LiteralPath $logPath -Value "$stamp access=$access $Line" -Encoding utf8
    }
    catch {
        # log jest best-effort - blad zapisu logu nie moze wywrocic decyzji hooka.
    }
}

# Segmentacja polecenia na czesci rozdzielone ";", "&&", "||", "|" (pojedynczy znak
# "&" tez traktowany jako separator - ostroznosc: lepiej sprawdzic segment za duzo
# niz przeoczyc doklejone polecenie). Przed segmentacja usuwamy owijke "cmd /c" i
# cudzyslowy, zeby zlapac tez `cmd /c "git reset --hard"`.
function Get-CommandSegments {
    param([string]$CommandLine)

    $flat = $CommandLine
    $flat = [regex]::Replace($flat, '(?i)cmd(\.exe)?\s+/c\s+', '')
    $flat = $flat -replace '"', ''

    $parts = [regex]::Split($flat, '(?:&&|\|\||[;&|])')
    return $parts | ForEach-Object { $_.Trim() } | Where-Object { $_ }
}

# Zwraca powod odmowy (string) albo $null, gdy segment nie jest niebezpieczny.
function Test-DangerousSegment {
    param([string]$Segment)

    $s = $Segment

    # --- git: zapis historii / stanu repo -----------------------------------
    if ($s -match '(?i)\bgit(\.exe)?\b') {
        if ($s -match '(?i)\bgit(\.exe)?\b(?:(?!;|&|\|).)*?\b(commit|push|reset|rebase|merge|cherry-pick|revert|tag|stash|clean|checkout|switch|restore|am|apply|worktree|remote|config)\b') {
            return "git $($Matches[2]): zapis historii/stanu repo - zabronione dla agy"
        }
        if ($s -match '(?i)\bgit(\.exe)?\b(?:(?!;|&|\|).)*?\bbranch\b(?:(?!;|&|\|).)*?(-d\b|-D\b|-m\b|-M\b)') {
            return "git branch $($Matches[2]): usuniecie/zmiana nazwy galezi - zabronione dla agy"
        }
    }

    # --- npm/npx/yarn/pnpm: zmiana zaleznosci -------------------------------
    if ($s -match '(?i)\bnpm(\.cmd)?\b(?:(?!;|&|\|).)*?\b(i|install|ci|uninstall|un|remove|rm|update|up|publish|link)\b') {
        return "npm $($Matches[2]): zmiana zaleznosci - zabronione dla agy"
    }
    if ($s -match '(?i)\bnpx(\.cmd)?\b(?:(?!;|&|\|).)*?(-y\b|--yes\b)') {
        return "npx $($Matches[2]): automatyczna instalacja pakietu - zabronione dla agy"
    }
    if ($s -match '(?i)\byarn\b(?:(?!;|&|\|).)*?\b(add|remove)\b') {
        return "yarn $($Matches[1]): zmiana zaleznosci - zabronione dla agy"
    }
    if ($s -match '(?i)\bpnpm\b(?:(?!;|&|\|).)*?\b(add|remove|install)\b') {
        return "pnpm $($Matches[1]): zmiana zaleznosci - zabronione dla agy"
    }

    # --- rekursywne usuwanie -------------------------------------------------
    if ($s -match '(?i)\brm(\.exe)?\b(?:(?!;|&|\|).)*?(-[a-zA-Z]*r[a-zA-Z]*\b|--recursive\b)') {
        return "rm $($Matches[2]): rekurencyjne usuwanie - zabronione dla agy"
    }
    if ($s -match '(?i)\bRemove-Item\b(?:(?!;|&|\|).)*?-Recurse\b') {
        return "Remove-Item -Recurse: rekurencyjne usuwanie - zabronione dla agy"
    }
    if ($s -match '(?i)\brd(\.exe)?\b(?:(?!;|&|\|).)*?/s\b') {
        return "rd /s: rekurencyjne usuwanie - zabronione dla agy"
    }
    if ($s -match '(?i)\brmdir\b(?:(?!;|&|\|).)*?/s\b') {
        return "rmdir /s: rekurencyjne usuwanie - zabronione dla agy"
    }

    return $null
}

# Katalogi, w ktorych zapis jest dozwolony (drugi PreToolUse - narzedzia
# zapisu plikow). D:\projects\DTCode obejmuje wszystkie repo DTCode (nie tylko
# DomSztukiFE) - spojne z jedynym wpisem odczytu w settings.json. %TEMP%/%TMP%
# obejmuja scratchpad sesji Claude Code.
$allowedWriteRoots = @('D:\projects\DTCode', $env:TEMP, $env:TMP) |
    Where-Object { $_ } |
    ForEach-Object { try { [System.IO.Path]::GetFullPath($_) } catch { $null } } |
    Where-Object { $_ } |
    Select-Object -Unique

function Test-PathAllowedForWrite {
    param([string]$Path)
    try {
        $full = [System.IO.Path]::GetFullPath($Path)
    }
    catch {
        return $false
    }
    foreach ($root in $allowedWriteRoots) {
        $rootWithSep = $root.TrimEnd('\') + '\'
        if ($full.Equals($root, [StringComparison]::OrdinalIgnoreCase) -or
            $full.StartsWith($rootWithSep, [StringComparison]::OrdinalIgnoreCase)) {
            return $true
        }
    }
    return $false
}

# Kolejnosc = prawdopodobienstwo. 'TargetFile' potwierdzone na zywo dla
# write_to_file. Reszta to najbardziej prawdopodobne nazwy dla narzedzi tej
# samej rodziny (nie zmierzone na zywo - patrz komentarz na gorze pliku).
$pathArgKeys = @('TargetFile', 'AbsolutePath', 'FilePath', 'TargetPath', 'Path', 'path', 'file_path', 'target_file', 'absolute_path')

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        throw "puste stdin"
    }
    $payload = $raw | ConvertFrom-Json -ErrorAction Stop

    $toolName = $null
    $toolCall = $null
    if ($payload.PSObject.Properties['toolCall']) {
        $toolCall = $payload.toolCall
        if ($toolCall.PSObject.Properties['name']) { $toolName = $toolCall.name }
    }

    $args_ = $null
    if ($toolCall -and $toolCall.PSObject.Properties['args']) {
        $args_ = $toolCall.args
    }

    # agy 1.4.x przemianowal narzedzia: w hookach i transkryptach zapis to
    # "write_file", edycja "edit_file" (oba z polem "Path"; zmierzone 2026-11-02),
    # a nazwy z listy "tools" zdarzenia "init" (write_to_file, ...) sa tylko
    # wyswietlane. Od ~2026-10-20 do 2026-11-02 matcher znal wylacznie stare
    # nazwy, wiec zapis plikow przechodzil bez tej kontroli. Stare nazwy zostaja
    # na wypadek powrotu.
    $writeTools = @('write_file', 'edit_file', 'write_to_file', 'replace_file_content', 'multi_replace_file_content', 'sed_file', 'notebook_edit')

    if ($toolName -eq 'run_command') {
        $commandLine = $null
        if ($args_ -and $args_.PSObject.Properties['CommandLine']) { $commandLine = $args_.CommandLine }

        if ($null -eq $commandLine) {
            # matcher jest "run_command", wiec to nie powinno sie zdarzyc - ale bez
            # CommandLine nie mamy czego ocenic. Fail closed.
            Write-DiagLog "brak CommandLine w payloadzie (tool=$toolName) -> deny"
            Write-Decision -Decision 'deny' -Reason 'dtcode-guard: brak CommandLine w wywolaniu run_command'
            exit 0
        }

        $segments = Get-CommandSegments -CommandLine $commandLine
        $denyReason = $null
        foreach ($seg in $segments) {
            $r = Test-DangerousSegment -Segment $seg
            if ($r) { $denyReason = $r; break }
        }

        if ($denyReason) {
            Write-DiagLog "CommandLine='$commandLine' -> deny ($denyReason)"
            Write-Decision -Decision 'deny' -Reason "dtcode-guard: $denyReason"
        }
        else {
            Write-DiagLog "CommandLine='$commandLine' -> ask (oddane zwyklemu mechanizmowi uprawnien)"
            Write-Decision -Decision 'ask'
        }
    }
    elseif ($toolName -in $writeTools) {
        $foundPath = $null
        if ($args_) {
            foreach ($key in $pathArgKeys) {
                $prop = $args_.PSObject.Properties[$key]
                if ($prop -and $prop.Value -is [string] -and $prop.Value) {
                    $foundPath = $prop.Value
                    break
                }
            }
        }

        if (-not $foundPath) {
            Write-DiagLog "tool=$toolName brak rozpoznanej sciezki w args -> deny (fail closed)"
            Write-Decision -Decision 'deny' -Reason "dtcode-guard: nie udalo sie ustalic sciezki docelowej dla $toolName - fail closed"
        }
        elseif (-not (Test-PathAllowedForWrite -Path $foundPath)) {
            Write-DiagLog "tool=$toolName path='$foundPath' -> deny (poza D:\projects\DTCode i TEMP)"
            Write-Decision -Decision 'deny' -Reason "dtcode-guard: zapis poza D:\projects\DTCode i %TEMP% ($foundPath)"
        }
        else {
            Write-DiagLog "tool=$toolName path='$foundPath' -> ask (oddane zwyklemu mechanizmowi uprawnien)"
            Write-Decision -Decision 'ask'
        }
    }
    else {
        # Matcher w hooks.json ogranicza narzedzia, ktore tu trafiaja - ale gdyby
        # kiedys dolaczyc szerszy matcher, nieznane narzedzie tez failuje closed.
        Write-DiagLog "nierozpoznane narzedzie '$toolName' w dtcode-guard -> deny (fail closed)"
        Write-Decision -Decision 'deny' -Reason "dtcode-guard: nierozpoznane narzedzie '$toolName'"
    }
}
catch {
    try { Write-DiagLog "WYJATEK: $($_.Exception.Message)" } catch {}
    Write-Decision -Decision 'deny' -Reason 'dtcode-guard: blad hooka'
}
