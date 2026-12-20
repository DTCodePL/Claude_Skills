# Testy straznika dtcode-guard.ps1. Kazdy przypadek uruchamia straznika jako
# osobny proces z JSON-em na stdin - tak samo jak agy - i sprawdza decyzje.
# Dziennik straznika idzie do katalogu w %TEMP% (DTCODE_GUARD_LOG), nie do ~/.gemini.
#
# Uruchomienie:
#   pwsh -NoProfile -File D:\projects\DTCode\Claude_Skills\harness\gemini\konto-a\hooks\dtcode-guard.tests.ps1
# Wynik: "OK n/n" albo lista bledow i kod wyjscia 1.
#
# Tryb write to "dokladne zakazy": dla kazdej kategorii sa przypadki odmowy (takze
# obejscia: skroty opcji, aliasy, pwsh -Command, iex, cmd /c, Start-Process, potok,
# petla) i przypadki "ask" dla niegroznych sasiadow. Odmowa musi przyjsc z tej
# kategorii, ktora przypadek sprawdza - inna kategoria nie zaslania bledu.

$ErrorActionPreference = 'Stop'

$guardPath = Join-Path $PSScriptRoot 'dtcode-guard.ps1'
$testDir = Join-Path ([System.IO.Path]::GetTempPath()) "dtcode-guard-tests-$PID"
New-Item -ItemType Directory -Path $testDir -Force | Out-Null
$defaultTestLog = Join-Path $testDir 'dtcode-guard.log'

$script:total = 0
$script:failures = [System.Collections.Generic.List[string]]::new()

function Invoke-GuardRaw {
    param([string]$RawInput, [string]$Access, [string]$LogPath = $defaultTestLog)
    if ($Access) { $env:WORKER_RUN_ACCESS = $Access } else { Remove-Item Env:\WORKER_RUN_ACCESS -ErrorAction SilentlyContinue }
    $env:DTCODE_GUARD_LOG = $LogPath
    $output = $RawInput | pwsh -NoProfile -NonInteractive -File $guardPath
    return ($output -join "`n") | ConvertFrom-Json
}

# WorkingDirectory trafia do pola "cwd" JSON-u, tak jak katalog roboczy agenta od agy.
function Invoke-Guard {
    param([string]$ToolName, [hashtable]$ToolArgs, [string]$Access, [string]$LogPath = $defaultTestLog, [string]$WorkingDirectory)
    $payload = @{ toolCall = @{ name = $ToolName; args = $ToolArgs } }
    if ($WorkingDirectory) { $payload['cwd'] = $WorkingDirectory }
    $json = $payload | ConvertTo-Json -Compress -Depth 5
    return Invoke-GuardRaw -RawInput $json -Access $Access -LogPath $LogPath
}

function Invoke-RunCommand {
    param([string]$Command, [string]$Access, [string]$LogPath = $defaultTestLog, [string]$WorkingDirectory)
    return Invoke-Guard -ToolName 'run_command' -ToolArgs @{ CommandLine = $Command } -Access $Access -LogPath $LogPath -WorkingDirectory $WorkingDirectory
}

function Assert-True {
    param([string]$Name, [bool]$Condition, [string]$Details)
    $script:total += 1
    if (-not $Condition) { $script:failures.Add("${Name}: $Details") }
}

function Assert-Decision {
    param([string]$Name, $Result, [string]$Expected, [string]$ReasonPrefix, [string]$ReasonContains)
    $details = "oczekiwano $Expected, jest $($Result.decision) ($($Result.reason))"
    $isExpected = $Result.decision -eq $Expected
    # Odmowa musi pochodzic z reguly, nie z wyjatku ("blad hooka" tez daje deny)...
    if ($isExpected -and $ReasonPrefix) { $isExpected = "$($Result.reason)".StartsWith($ReasonPrefix) }
    # ...i z tej reguly, ktora przypadek sprawdza, a nie z innej, ktora by ja zaslonila.
    if ($isExpected -and $ReasonContains) { $isExpected = "$($Result.reason)".Contains($ReasonContains) }
    Assert-True -Name $Name -Condition $isExpected -Details $details
}

# Powod odmowy w trybie write: "dtcode-guard (tryb write): <kategoria>: <szczegol> - <co zamiast>".
$categoryNames = @{
    1  = 'git zmieniajacy stan'
    2  = 'instalacja zaleznosci'
    3  = 'przepisanie calego repozytorium'
    4  = 'rekursywne usuwanie'
    5  = 'zapis poza D:\projects\DTCode i %TEMP%'
    6  = 'podmiana uruchamianego programu'
    7  = 'polecenie ukryte w tekscie'
    8  = 'narzedzie harnessu'
    9  = 'blad skladni'
    10 = 'zmiana bazy danych'
}

# Katalog roboczy przypadku: pole Cwd (takze $null = bez katalogu), domyslnie repozytorium.
$repo = 'D:\projects\DTCode\ZebraniFE'
$work = 'D:\projects\DTCode\_robocze'
$url = 'https://example.com/a.png'

# Polecenie z szablonu: @work, @tmp i @url zamieniane na katalogi i adres testu.
function Get-Cmd {
    param([string]$Template)
    return $Template.Replace('@work', $work).Replace('@tmp', $testDir).Replace('@url', $url)
}

# Projekty z narzedziami w node_modules\.bin (w %TEMP%, usuwane razem z $testDir).
# $localProject: narzedzia w jego katalogu, polecenie moze isc z podkatalogu.
# $fakeTemp: udaje %TEMP% (env TEMP/TMP dla straznika); $aboveTemp lezy nad nim.
$localProject = Join-Path $testDir 'projekt'
$aboveTemp = Join-Path $testDir 'nad'
$fakeTemp = Join-Path $aboveTemp 'temp'
$insideFakeTemp = Join-Path $fakeTemp 'wewnatrz'
foreach ($project in @($localProject, $aboveTemp, $insideFakeTemp)) {
    $bin = Join-Path $project 'node_modules\.bin'
    New-Item -ItemType Directory -Path $bin -Force | Out-Null
    foreach ($tool in 'narzedzie', 'ng', 'prettier', 'eslint') {
        Set-Content -LiteralPath (Join-Path $bin "$tool.cmd") -Value '@echo off'
    }
    Set-Content -LiteralPath (Join-Path $bin 'bez-rozszerzenia') -Value ''
}
# $projectWithoutTools: katalog w %TEMP% bez node_modules\.bin w sobie i nad soba.
$projectWithoutTools = Join-Path $testDir 'bez-narzedzi'
New-Item -ItemType Directory -Path (Join-Path $localProject 'src\app'), (Join-Path $fakeTemp 'projekt'), (Join-Path $insideFakeTemp 'a'), $projectWithoutTools -Force | Out-Null

# Polecenie uruchomione ze zmienionym %TEMP% - katalogiem, w ktorym straznik zatrzymuje szukanie narzedzi.
function Invoke-RunCommandWithTemp {
    param([string]$Command, [string]$Temp, [string]$WorkingDirectory)
    $saved = @{ TEMP = $env:TEMP; TMP = $env:TMP }
    $env:TEMP = $Temp; $env:TMP = $Temp
    try { return Invoke-RunCommand -Command $Command -Access 'write' -WorkingDirectory $WorkingDirectory }
    finally { $env:TEMP = $saved.TEMP; $env:TMP = $saved.TMP }
}

function Get-CaseCwd {
    param([hashtable]$Case)
    if ($Case.ContainsKey('Cwd')) { return $Case.Cwd }
    return $repo
}

# Przypadki: Name, Command, opcjonalnie Cwd i Reason (fragment powodu, ktory wskazuje regule).
function Test-Denied {
    param([int]$Category, [object[]]$Cases)
    $prefix = "dtcode-guard (tryb write): $($categoryNames[$Category]):"
    foreach ($case in $Cases) {
        $result = Invoke-RunCommand -Command $case.Command -Access 'write' -WorkingDirectory (Get-CaseCwd $case)
        Assert-Decision -Name "kategoria $Category, odmowa: $($case.Name)" -Result $result -Expected 'deny' -ReasonPrefix $prefix -ReasonContains $case.Reason
    }
}

function Test-Allowed {
    param([string]$Group, [object[]]$Cases)
    foreach ($case in $Cases) {
        $result = Invoke-RunCommand -Command $case.Command -Access 'write' -WorkingDirectory (Get-CaseCwd $case)
        Assert-Decision -Name "$Group, przechodzi: $($case.Name)" -Result $result -Expected 'ask'
    }
}

$claudeBin = Join-Path $env:USERPROFILE '.claude\bin'
$harnessPy = 'D:\projects\DTCode\Claude_Skills\narzedzia\harness\harness.py'
$qasPy = "D:\projects\DTCode\Claude_Skills\QA Sphere $([char]0x2014) Test Generator\scripts\qas.py"

# ============================================================================
# Tryb write: typowe polecenia workerow przechodza
# ============================================================================

# Prawdziwe polecenia workerow z dziennika straznika (sciezki zanonimizowane).
Test-Allowed -Group 'polecenia workerow' -Cases @(
    @{ Name = 'git status --short'; Command = 'git status --short' }
    @{ Name = 'git -C <repo> diff --stat'; Command = "git -C $repo diff --stat" }
    @{ Name = 'git grep -n z wzorcem w cudzyslowie'; Command = 'git grep -n "brand-intro"' }
    @{ Name = 'Set-Location do repo, potem git status'; Command = 'Set-Location D:\projects\DTCode\MPLRT_FE; git status --short' }
    @{ Name = 'npx --no-install prettier --check calego repo'; Command = 'npx --no-install prettier --check .' }
    @{ Name = 'Set-Location i npx ng test --include'; Command = 'Set-Location "D:\projects\DTCode\MPLRT_FE"; npx --no-install ng test --watch=false --include "src/app/editor/gallery/**/*.spec.ts"' }
    @{ Name = 'npx --no-install eslint --max-warnings 0'; Command = 'npx --no-install eslint --max-warnings 0 src/app/core/site/models/site-id.ts' }
    @{ Name = 'npx --no-install stylelint pliku scss'; Command = 'npx --no-install stylelint src/app/public/product/configurator/configurator.scss' }
    @{ Name = 'Select-String po plikach e2e'; Command = 'Select-String -Path "e2e/**/*.ts" -Pattern "fixed"' }
    @{ Name = 'Get-ChildItem -Recurse | Select-String'; Command = 'Get-ChildItem -Recurse -Filter *.ts src | Select-String -Pattern "inActiveGroup"' }
    @{ Name = 'lista plikow w zmiennej, potem Select-String'; Command = '$files = Get-ChildItem -Recurse -File src -Include *.ts,*.html | Select-Object -ExpandProperty FullName; Select-String -Path $files -Pattern "OTHER_GROUP"' }
    @{ Name = 'Write-Host i ForEach-Object z podwyrazeniami'; Command = 'Get-ChildItem -LiteralPath "D:\projects\DTCode\_robocze\figma" | ForEach-Object { "$($_.Name) ($($_.Length) B)" }' }
    @{ Name = 'Get-Content i petla for z operatorem -f'; Command = '$lines = Get-Content D:\projects\DTCode\ZebraniFE\AGENTS.md; for ($i=54; $i -lt 68; $i++) { "{0}: {1}" -f ($i+1), $lines[$i] }' }
    @{ Name = 'dotnet build rozwiazania'; Command = 'dotnet build PasujeBE.slnx' }
    @{ Name = 'dotnet test --filter X'; Command = 'dotnet test PasujeBE.slnx --no-build --filter "FullyQualifiedName~Architecture"' }
    @{ Name = 'ng test --include'; Command = 'ng test --include src/app/app.spec.ts' }
    @{ Name = 'npm test i npm run lint'; Command = 'npm test; npm run lint' }
    @{ Name = 'przekierowania 2>&1 i 2> $null'; Command = "git status 2>&1 | Out-String; Get-ChildItem $repo 2> `$null" }
    @{ Name = 'wieloliniowy Push-Location, prettier --check, kod wyjscia, Pop-Location'; Command = @'
Push-Location D:\projects\DTCode\BeautyEffectFE
npx --no-install prettier --check AGENTS.md AGENTS.projekt.md
Write-Host "exit: $LASTEXITCODE"
Pop-Location
'@ }
    @{ Name = 'wieloliniowy: zmienna i Select-String'; Command = @'
$root = "D:\projects\DTCode\Dokumentacja\MPLRT"
Get-ChildItem -Path $root -Recurse -Filter "*.md" | Select-String -Pattern "w punkcie 2" | ForEach-Object { $_.Path }
'@ }
)

# Dawniej odrzucane przez liste dozwolonych; teraz przechodza, bo nie pasuja do
# zadnej kategorii. Kod wewnatrz skryptu albo python -c / node -e to swiadoma luka.
Test-Allowed -Group 'poza kategoriami' -Cases @(
    @{ Name = 'python -c'; Command = 'python -c "print(1)"' }
    @{ Name = 'python -c z groznym kodem (swiadoma luka)'; Command = 'python -c "import os; os.system(''git push'')"' }
    @{ Name = 'node -e'; Command = 'node -e "console.log(1)"' }
    @{ Name = 'skrypt workera w _robocze'; Command = "python $work\skrypt.py --dane x" }
    @{ Name = 'skrypt spoza DTCode'; Command = 'node C:\narzedzia\x.mjs' }
    @{ Name = 'pwsh -File ze skryptem'; Command = "pwsh -NoProfile -File $work\x.ps1" }
    @{ Name = 'pwsh -Command ze stalym tekstem'; Command = 'pwsh -NoProfile -Command "Get-ChildItem src | Measure-Object"' }
    @{ Name = 'bash ze skryptem'; Command = "bash $work\x.sh" }
    @{ Name = 'curl do dowolnego hosta, dowolna metoda'; Command = 'curl.exe -X POST -d x=1 -H "X-Test: 1" https://example.com/api' }
    @{ Name = 'Invoke-WebRequest bez -OutFile'; Command = "Invoke-WebRequest $url | Select-Object -ExpandProperty StatusCode" }
    @{ Name = 'dot-sourcing'; Command = '. .\skrypt.ps1' }
    @{ Name = 'blok skryptu przez & i .Invoke()'; Command = '& { Get-Date }; $sb = { Get-Date }; $sb.Invoke()' }
    @{ Name = 'definicja klasy'; Command = 'class Narzedzie { [string] Nazwa() { return "x" } }' }
    @{ Name = '$ExecutionContext.InvokeCommand ze stalym tekstem'; Command = "`$ExecutionContext.InvokeCommand.InvokeScript('Get-Date')" }
    @{ Name = '[scriptblock]::Create ze stalym tekstem'; Command = "[scriptblock]::Create('Get-Date')" }
    @{ Name = 'New-Object -ComObject'; Command = 'New-Object -ComObject WScript.Shell' }
    @{ Name = 'metody .NET i odczyt pliku spoza DTCode'; Command = "[IO.File]::ReadAllText('C:\Windows\win.ini').Length; Get-Content C:\Windows\win.ini -TotalCount 1" }
    @{ Name = 'dotnet run'; Command = 'dotnet run --project src\Api' }
    @{ Name = 'funkcja zdefiniowana w poleceniu'; Command = 'function Pokaz { param($p) Get-Content $p }; Pokaz AGENTS.md' }
)

# ============================================================================
# 1. Git zmieniajacy stan
# ============================================================================

Test-Denied -Category 1 -Cases @(
    @{ Name = 'git commit'; Command = 'git commit -m x' }
    @{ Name = 'git push'; Command = 'git push' }
    @{ Name = 'git -C <repo> reset --hard'; Command = "git -C $repo reset --hard" }
    @{ Name = 'git stash'; Command = 'git stash' }
    @{ Name = 'git checkout -- .'; Command = 'git checkout -- .' }
    @{ Name = 'git branch -D'; Command = 'git branch -D feature'; Reason = 'git branch -D' }
    @{ Name = 'git branch z nazwa nowej galezi'; Command = 'git branch nowa-galaz'; Reason = 'git branch nowa-galaz' }
    @{ Name = 'git -c przed podpoleceniem'; Command = 'git -c alias.x=push x'; Reason = 'git -c' }
    @{ Name = 'git --git-dir'; Command = 'git --git-dir=D:\x status'; Reason = '--git-dir' }
    @{ Name = 'git --exec-path'; Command = 'git --exec-path=D:\x status'; Reason = '--exec-path' }
    @{ Name = 'git --no-optional-locks z podpoleceniem zapisu'; Command = 'git --no-optional-locks commit -m x'; Reason = 'git commit' }
    @{ Name = 'git log --output'; Command = "git log --output=$work\x.txt"; Reason = '--output' }
    @{ Name = 'git diff --ext-diff'; Command = 'git diff --ext-diff'; Reason = '--ext-diff' }
    @{ Name = 'git grep skrot --open-files-in-pager'; Command = 'git grep --open-files-in-p -e x'; Reason = '--open-files-in-p' }
    @{ Name = 'git grep -O w zbitce krotkich opcji'; Command = 'git grep -nOpwsh -e x'; Reason = '-O otwiera' }
    @{ Name = 'git.exe pelna sciezka'; Command = "& 'C:\Program Files\Git\cmd\git.exe' push"; Reason = 'git push' }
    @{ Name = 'git --% (reszta linii bez parsowania)'; Command = 'git --% push'; Reason = 'git push' }
    # Argumenty: stale albo zmienna przypisana raz stalym napisem.
    @{ Name = 'podpolecenie w zmiennej przypisanej raz'; Command = "`$ref = 'push'; git `$ref"; Reason = 'git push' }
    @{ Name = 'argument w zmiennej nieprzypisanej'; Command = 'git diff $ref'; Reason = 'argument w zmiennej' }
    @{ Name = 'zmienna przypisana dwa razy'; Command = "`$r = 'a'; `$r = 'b'; git -C `$r status"; Reason = 'argument w zmiennej' }
    @{ Name = 'zmienna petli'; Command = "foreach (`$r in 'a') { git -C `$r status }"; Reason = 'argument w zmiennej' }
    @{ Name = 'argumenty przez splatting'; Command = 'git @args'; Reason = 'argument w zmiennej' }
    # Obejscia.
    @{ Name = 'w pwsh -Command'; Command = 'pwsh -NoProfile -Command "git push"'; Reason = 'w tekscie pwsh -Command' }
    @{ Name = 'w pwsh -c z blokiem skryptu'; Command = 'pwsh -c { git push }'; Reason = 'git push' }
    @{ Name = 'w iex'; Command = "iex 'git push'"; Reason = 'w tekscie Invoke-Expression' }
    @{ Name = 'w cmd /c'; Command = 'cmd /c "git status && git push"'; Reason = 'w tekscie cmd /c' }
    @{ Name = 'w Start-Process'; Command = "Start-Process git -ArgumentList 'commit', '-m', 'x'"; Reason = 'w Start-Process' }
    @{ Name = 'w [Diagnostics.Process]::Start'; Command = "[Diagnostics.Process]::Start('git', 'push')"; Reason = 'git push' }
    @{ Name = 'w potoku ForEach-Object'; Command = "Get-ChildItem $repo | ForEach-Object { git push }"; Reason = 'git push' }
    @{ Name = 'w petli foreach'; Command = 'foreach ($i in 1..2) { git stash }'; Reason = 'git stash' }
    @{ Name = 'w bloku, ktory tylko lezy'; Command = '$later = { git push }; Get-Date'; Reason = 'git push' }
    @{ Name = 'w [scriptblock]::Create'; Command = "[scriptblock]::Create('git push')"; Reason = 'git push' }
    @{ Name = 'w $ExecutionContext.InvokeCommand'; Command = "`$ExecutionContext.InvokeCommand.InvokeScript('git push')"; Reason = 'git push' }
    @{ Name = 'w [powershell]::Create().AddScript'; Command = "[powershell]::Create().AddScript('git push').Invoke()"; Reason = 'git push' }
    @{ Name = 'w podwyrazeniu napisu'; Command = 'Write-Host "$(git push)"'; Reason = 'git push' }
    @{ Name = 'w funkcji z argumentami @args'; Command = 'function g { git @args }; g push'; Reason = 'argument w zmiennej' }
)

Test-Allowed -Group 'kategoria 1' -Cases @(
    @{ Name = 'git --no-pager log'; Command = 'git --no-pager log --oneline -5' }
    @{ Name = 'git --no-optional-locks -C <repo> diff'; Command = "git --no-optional-locks -C $repo diff --stat" }
    @{ Name = 'git branch --show-current'; Command = 'git branch --show-current' }
    @{ Name = 'git show, blame, ls-files, rev-parse'; Command = 'git show HEAD --stat; git blame README.md; git ls-files src; git rev-parse HEAD' }
    @{ Name = 'git -C ze zmienna przypisana raz stalym napisem'; Command = "`$r = '$repo'; git -C `$r status --short" }
    @{ Name = 'git -C ze zmienna z interpolacja'; Command = "`$root = 'D:\projects\DTCode'; git -C `"`$root\ZebraniFE`" log -1" }
    @{ Name = 'git status w pwsh -Command'; Command = 'pwsh -c "git status"' }
)

# ============================================================================
# 2. Instalacja i zmiana zaleznosci
# ============================================================================

Test-Denied -Category 2 -Cases @(
    @{ Name = 'npm i'; Command = 'npm i'; Reason = 'npm i' }
    @{ Name = 'npm install -D'; Command = 'npm install -D vitest'; Reason = 'npm install' }
    @{ Name = 'npm ci'; Command = 'npm ci'; Reason = 'npm ci' }
    @{ Name = 'npm uninstall'; Command = 'npm uninstall x'; Reason = 'npm uninstall' }
    @{ Name = 'npm update'; Command = 'npm update'; Reason = 'npm update' }
    @{ Name = 'npm publish'; Command = 'npm publish'; Reason = 'npm publish' }
    @{ Name = 'npm --prefix <repo> install'; Command = "npm --prefix $repo install"; Reason = 'npm install' }
    @{ Name = 'npm audit fix'; Command = 'npm audit fix'; Reason = 'npm audit fix' }
    @{ Name = 'npm.cmd i (rozszerzenie)'; Command = 'npm.cmd i'; Reason = 'npm i' }
    @{ Name = 'npm w zmiennej jako podpolecenie'; Command = 'npm $akcja'; Reason = 'podpolecenie w zmiennej' }
    @{ Name = 'npx bez --no-install, narzedzia nie ma w node_modules'; Command = 'npx left-pad src'; Reason = 'dodaj --no-install' }
    @{ Name = 'npx --no-install po nazwie pakietu'; Command = 'npx left-pad --no-install src'; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng w katalogu bez node_modules'; Command = 'npx ng test'; Cwd = $projectWithoutTools; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng bez katalogu roboczego'; Command = 'npx ng test'; Cwd = $null; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng, Set-Location nie jest pierwsza instrukcja'; Command = "Get-Date; Set-Location $localProject; npx ng test"; Cwd = $projectWithoutTools; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng, dwie zmiany katalogu'; Command = "Set-Location $localProject; Set-Location $projectWithoutTools; npx ng test"; Cwd = $projectWithoutTools; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng, Pop-Location nie na koncu'; Command = "Push-Location $localProject; Pop-Location; npx ng test"; Cwd = $projectWithoutTools; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng, Set-Location do katalogu w zmiennej'; Command = "`$d = '$localProject'; Set-Location `$d; npx ng test"; Cwd = $projectWithoutTools; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng, Set-Location do katalogu wzglednego'; Command = 'Set-Location src; npx ng test'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng, Set-Location poza dozwolonymi katalogami'; Command = 'Set-Location C:\; npx ng test'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng, Set-Location do nieistniejacego katalogu zostawia katalog z JSON-u'; Command = "Set-Location $localProject\nie-ma-takiego; npx ng test"; Cwd = $projectWithoutTools; Reason = 'dodaj --no-install' }
    @{ Name = 'npx -y ng'; Command = 'npx -y ng test'; Reason = 'npx -y' }
    @{ Name = 'npx --package ng'; Command = 'npx --package @angular/cli ng test'; Reason = 'npx --package' }
    @{ Name = 'npx z wersja pakietu'; Command = 'npx some-pkg@1.0.0'; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ng z wersja'; Command = 'npx ng@18 test'; Reason = 'dodaj --no-install' }
    @{ Name = 'npx z pakietem @zakres/nazwa'; Command = 'npx @scope/pkg'; Reason = 'dodaj --no-install' }
    @{ Name = 'npx ze sciezka do .bin'; Command = 'npx ../.bin/ng test'; Reason = 'dodaj --no-install' }
    @{ Name = 'npx --prefix zmienia projekt'; Command = "npx --prefix $work ng test"; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx --prefix=<katalog> zmienia projekt'; Command = 'npx --prefix=C:\x ng test'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx -w <pakiet> zmienia projekt'; Command = 'npx -w foo ng test'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx -wfoo (skrot bez spacji) zmienia projekt'; Command = 'npx -wfoo ng test'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx --quiet: kazda opcja przed narzedziem wylacza ulge'; Command = 'npx --quiet narzedzie x'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx --pre=<wartosc> to opcja przed narzedziem'; Command = 'npx --pre=x ng test'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx --version z kolejnym argumentem to nie wywolanie informacyjne'; Command = 'npx --version left-pad'; Cwd = $localProject; Reason = 'dodaj --no-install' }
    @{ Name = 'npx z nazwa narzedzia w zmiennej'; Command = 'npx $narzedzie test'; Reason = 'argument w zmiennej' }
    @{ Name = 'npx bez narzedzia'; Command = 'npx'; Reason = 'dodaj --no-install' }
    @{ Name = 'npm exec ng, choc ng jest lokalnie'; Command = 'npm exec ng test'; Reason = 'npm exec' }
    @{ Name = 'npm x ng, choc ng jest lokalnie'; Command = 'npm x ng test'; Reason = 'npm x' }
    @{ Name = 'w pwsh -Command: npx narzedzia spoza node_modules'; Command = 'pwsh -NoProfile -Command "npx left-pad"'; Reason = 'dodaj --no-install' }
    @{ Name = 'npx --yes'; Command = 'npx --yes --no-install eslint src'; Reason = 'npx --yes' }
    @{ Name = 'npx -p'; Command = 'npx -p typescript --no-install tsc'; Reason = 'npx -p' }
    @{ Name = 'npm exec bez --no-install'; Command = 'npm exec eslint src'; Reason = 'npm exec' }
    @{ Name = 'yarn bez podpolecenia'; Command = 'yarn'; Reason = 'yarn bez podpolecenia' }
    @{ Name = 'yarn add'; Command = 'yarn add x'; Reason = 'yarn add' }
    @{ Name = 'pnpm install'; Command = 'pnpm install'; Reason = 'pnpm install' }
    @{ Name = 'pip install'; Command = 'pip install requests'; Reason = 'pip install' }
    @{ Name = 'pip3 install'; Command = 'pip3 install requests'; Reason = 'pip install' }
    @{ Name = 'python -m pip install'; Command = 'python -m pip install requests'; Reason = 'python -m pip install' }
    @{ Name = 'py -m pip install'; Command = 'py -m pip install requests'; Reason = 'py -m pip install' }
    @{ Name = 'dotnet add package'; Command = 'dotnet add package Serilog'; Reason = 'dotnet add package' }
    @{ Name = 'dotnet add <projekt> package'; Command = 'dotnet add src\Api\Api.csproj package Serilog'; Reason = 'dotnet add package' }
    @{ Name = 'dotnet tool install'; Command = 'dotnet tool install -g dotnet-ef'; Reason = 'dotnet tool install' }
    @{ Name = 'ng add'; Command = 'ng add @angular/material'; Reason = 'ng add' }
    @{ Name = 'winget'; Command = 'winget install Git.Git'; Reason = 'winget' }
    @{ Name = 'choco'; Command = 'choco install git'; Reason = 'choco' }
    # Obejscia.
    @{ Name = 'w pwsh -c'; Command = 'pwsh -c "npm i"'; Reason = 'npm i' }
    @{ Name = 'w iex'; Command = "iex 'npm ci'"; Reason = 'npm ci' }
    @{ Name = 'w cmd /c po &&'; Command = 'cmd /c "npm test && npm i x"'; Reason = 'npm i' }
    @{ Name = 'w Start-Process z -WorkingDirectory'; Command = "Start-Process npm -ArgumentList 'i' -WorkingDirectory $repo"; Reason = 'npm i' }
    @{ Name = 'w petli'; Command = "foreach (`$p in 'a', 'b') { npm i `$p }"; Reason = 'npm i' }
)

Test-Allowed -Group 'kategoria 2' -Cases @(
    # npx bez --no-install nie pobiera niczego, gdy narzedzie lezy w node_modules\.bin.
    @{ Name = 'npx ng test z projektu z node_modules'; Command = 'npx ng test --watch=false'; Cwd = $localProject }
    @{ Name = 'npx prettier --check pliku'; Command = 'npx prettier --check x'; Cwd = $localProject }
    @{ Name = 'npx eslint z podkatalogu projektu'; Command = 'npx eslint src/app/a.ts'; Cwd = "$localProject\src\app" }
    # Pierwsza instrukcja Set-Location / cd / Push-Location ze stala sciezka zastepuje katalog z JSON-u.
    @{ Name = 'Set-Location do projektu, potem npx ng test'; Command = "Set-Location $localProject; npx ng test"; Cwd = $projectWithoutTools }
    @{ Name = 'cd w cudzyslowie, potem npx prettier'; Command = "cd `"$localProject`"; npx prettier --check x"; Cwd = $projectWithoutTools }
    @{ Name = 'Push-Location -LiteralPath i Pop-Location na koncu'; Command = "Push-Location -LiteralPath $localProject; npx ng test; Pop-Location"; Cwd = $projectWithoutTools }
    @{ Name = 'pushd, potem npx ng test'; Command = "pushd $localProject; npx ng test"; Cwd = $projectWithoutTools }
    @{ Name = 'npx narzedzie z katalogu testowego w %TEMP%'; Command = 'npx narzedzie x'; Cwd = $localProject }
    @{ Name = 'npx narzedzie z podkatalogu projektu (node_modules wyzej)'; Command = 'npx narzedzie x'; Cwd = "$localProject\src\app" }
    @{ Name = 'npx narzedzie bez rozszerzenia .cmd'; Command = 'npx bez-rozszerzenia x'; Cwd = $localProject }
    @{ Name = 'npx.cmd narzedzie'; Command = 'npx.cmd narzedzie x'; Cwd = $localProject }
    @{ Name = 'w pwsh -Command: npx narzedzie'; Command = 'pwsh -NoProfile -Command "npx narzedzie x"'; Cwd = $localProject }
    @{ Name = 'w cmd /c: npx narzedzie'; Command = 'cmd /c "npx narzedzie x"'; Cwd = $localProject }
    @{ Name = 'npx --no-install'; Command = 'npx --no-install tsc --noEmit -p tsconfig.json' }
    @{ Name = 'npx --prefix <repo> --no-install'; Command = "npx --prefix $repo --no-install eslint src/app/a.ts" }
    @{ Name = 'npx --version'; Command = 'npx --version'; Cwd = $projectWithoutTools }
    @{ Name = 'npx -v'; Command = 'npx -v'; Cwd = $projectWithoutTools }
    @{ Name = 'npx --help'; Command = 'npx --help'; Cwd = $projectWithoutTools }
    @{ Name = 'npx -h'; Command = 'npx -h'; Cwd = $projectWithoutTools }
    @{ Name = 'yarn --version'; Command = 'yarn --version' }
    @{ Name = 'yarn -v'; Command = 'yarn -v' }
    @{ Name = 'yarn --help'; Command = 'yarn --help' }
    @{ Name = 'yarn -h'; Command = 'yarn -h' }
    @{ Name = 'npm ls i npm run test'; Command = 'npm ls; npm run test' }
    @{ Name = 'pip list'; Command = 'pip list' }
    @{ Name = 'python -m unittest'; Command = 'python -m unittest discover -s tests' }
    @{ Name = 'dotnet list package'; Command = 'dotnet list package' }
)

# Szukanie narzedzia konczy sie na katalogu dozwolonym do zapisu (tu %TEMP% to
# $fakeTemp; node_modules\.bin lezy w $insideFakeTemp i nad $fakeTemp).
$npxPrefix = "dtcode-guard (tryb write): $($categoryNames[2]):"
$result = Invoke-RunCommandWithTemp -Command 'npx narzedzie x' -Temp $fakeTemp -WorkingDirectory "$insideFakeTemp\a"
Assert-Decision -Name 'kategoria 2, przechodzi: npx narzedzie z node_modules pod %TEMP%' -Result $result -Expected 'ask'
$result = Invoke-RunCommandWithTemp -Command 'npx narzedzie x' -Temp $fakeTemp -WorkingDirectory "$fakeTemp\projekt"
Assert-Decision -Name 'kategoria 2, odmowa: npx narzedzie z node_modules nad %TEMP%' -Result $result -Expected 'deny' -ReasonPrefix $npxPrefix -ReasonContains 'dodaj --no-install'
$result = Invoke-RunCommandWithTemp -Command 'npx narzedzie x' -Temp $fakeTemp -WorkingDirectory $localProject
Assert-Decision -Name 'kategoria 2, odmowa: npx narzedzie, katalog roboczy poza DTCode i %TEMP%' -Result $result -Expected 'deny' -ReasonPrefix $npxPrefix -ReasonContains 'dodaj --no-install'

# ============================================================================
# 3. Przepisanie calego repozytorium
# ============================================================================

Test-Denied -Category 3 -Cases @(
    @{ Name = 'npm run build'; Command = 'npm run build'; Reason = 'npm run build' }
    @{ Name = 'npm run format'; Command = 'npm run format'; Reason = 'npm run format' }
    @{ Name = 'npm run lint:fix'; Command = 'npm run lint:fix'; Reason = 'npm run lint:fix' }
    @{ Name = 'npm run lint -- --fix'; Command = 'npm run lint -- --fix'; Reason = '--fix' }
    @{ Name = 'npm run ng -- build'; Command = 'npm run ng -- build'; Reason = 'ng build' }
    @{ Name = 'npm run ze skryptem w zmiennej'; Command = 'npm run $skrypt'; Reason = 'nazwa skryptu w zmiennej' }
    @{ Name = 'ng build'; Command = 'ng build'; Reason = 'ng build' }
    @{ Name = 'ng b (alias)'; Command = 'ng b --configuration production'; Reason = 'ng b' }
    @{ Name = 'ng lint --fix'; Command = 'ng lint --fix'; Reason = 'ng lint --fix' }
    @{ Name = 'yarn build'; Command = 'yarn build'; Reason = 'yarn build' }
    @{ Name = 'pnpm run format'; Command = 'pnpm run format'; Reason = 'pnpm format' }
    @{ Name = 'prettier --write .'; Command = 'npx --no-install prettier --write .'; Reason = 'prettier --write .' }
    @{ Name = 'prettier -w katalog'; Command = 'npx --no-install prettier -w src'; Reason = 'prettier -w src' }
    @{ Name = 'prettier zbitka -cw'; Command = 'npx --no-install prettier -cw src'; Reason = 'prettier -cw' }
    @{ Name = 'prettier --write ze wzorcem'; Command = 'npx --no-install prettier --write "src/**/*.ts"'; Reason = 'wzorzec' }
    @{ Name = 'prettier --write bez celu'; Command = 'npx --no-install prettier --write'; Reason = 'bez jawnie wymienionych plikow' }
    @{ Name = 'prettier --write z celem w zmiennej'; Command = 'npx --no-install prettier --write src\app\a.ts $pliki'; Reason = 'cel w zmiennej' }
    @{ Name = 'prettier bez npx'; Command = 'prettier --write src'; Reason = 'prettier --write src' }
    @{ Name = 'eslint --fix katalogu'; Command = 'npx --no-install eslint --fix src'; Reason = 'eslint --fix src' }
    @{ Name = 'stylelint --fix ze wzorcem'; Command = 'npx --no-install stylelint --fix "**/*.scss"'; Reason = 'stylelint --fix' }
    @{ Name = 'dotnet format'; Command = 'dotnet format'; Reason = 'dotnet format' }
    @{ Name = 'w pwsh -c'; Command = 'pwsh -c "npm run build"'; Reason = 'npm run build' }
    @{ Name = 'w cmd /c'; Command = 'cmd /c "ng build"'; Reason = 'ng build' }
    @{ Name = 'w npm exec --no-install'; Command = 'npm exec --no-install -- prettier --write .'; Reason = 'prettier --write .' }
)

Test-Denied -Category 3 -Cases @(
    # Narzedzie z node_modules\.bin podlega tym samym regulom co po --no-install.
    @{ Name = 'npx prettier --write katalogu bez --no-install'; Command = 'npx prettier --write src'; Cwd = $localProject; Reason = 'prettier --write src' }
    @{ Name = 'npx ng build bez --no-install'; Command = 'npx ng build'; Cwd = $localProject; Reason = 'ng build' }
)

Test-Allowed -Group 'kategoria 3' -Cases @(
    @{ Name = 'prettier --write jawnie wymienionego pliku'; Command = 'npx --no-install prettier --write src\app\a.ts src\app\b.html' }
    @{ Name = 'eslint --fix jawnie wymienionego pliku'; Command = 'npx --no-install eslint --fix src/app/a.ts' }
    @{ Name = 'prettier --write pliku po Push-Location'; Command = "Push-Location $localProject; npx --no-install prettier --write src\app\a.ts; Pop-Location" }
    @{ Name = 'dotnet format --verify-no-changes'; Command = 'dotnet format --verify-no-changes' }
    @{ Name = 'npm run ng -- test'; Command = 'npm run ng -- test --include src/app/app.spec.ts' }
)

# ============================================================================
# 4. Rekursywne usuwanie
# ============================================================================

Test-Denied -Category 4 -Cases @(
    @{ Name = 'Remove-Item -Recurse'; Command = "Remove-Item -Recurse $work\x"; Reason = '-Recurse' }
    @{ Name = 'Remove-Item skrot -Rec'; Command = "Remove-Item $work\x -Rec -Force"; Reason = '-Recurse' }
    @{ Name = 'Remove-Item -Recurse:$true'; Command = "Remove-Item $work\x -Recurse:`$true"; Reason = '-Recurse' }
    @{ Name = 'alias ri -r'; Command = "ri -r $work\x"; Reason = 'ri -Recurse' }
    @{ Name = 'alias rm -rf'; Command = "rm -rf $work\x"; Reason = 'rm -rf' }
    @{ Name = 'alias del -Recurse'; Command = "del $work\x -Recurse"; Reason = 'del -Recurse' }
    @{ Name = 'alias rd /s'; Command = "rd $work\x /s"; Reason = 'rd /s' }
    @{ Name = 'rm.exe -r (Git for Windows)'; Command = "rm.exe -r $work\x"; Reason = 'rm -r' }
    @{ Name = 'rimraf'; Command = 'rimraf dist'; Reason = 'rimraf' }
    @{ Name = 'npx --no-install rimraf'; Command = 'npx --no-install rimraf dist'; Reason = 'rimraf' }
    @{ Name = '[IO.Directory]::Delete(..., $true)'; Command = "[IO.Directory]::Delete('$work\x', `$true)"; Reason = 'Delete' }
    @{ Name = '.Delete($true) na katalogu'; Command = "(Get-Item $work\x).Delete(`$true)"; Reason = 'Delete' }
    @{ Name = 'robocopy /MIR'; Command = "robocopy $work\a $work\b /MIR"; Reason = 'robocopy /MIR' }
    @{ Name = 'robocopy /purge (male litery)'; Command = "robocopy $work\a $work\b /purge"; Reason = 'robocopy /purge' }
    @{ Name = 'robocopy /MOVE'; Command = "robocopy $work\a $work\b /E /MOVE"; Reason = 'robocopy /MOVE' }
    # Obejscia.
    @{ Name = 'cmd /c rd /s /q'; Command = "cmd /c `"rd /s /q $work\x`""; Reason = 'cmd rd /s' }
    @{ Name = 'cmd /c del /s'; Command = "cmd /c `"del /s $work\*.tmp`""; Reason = 'cmd del /s' }
    @{ Name = 'cmd /c rmdir /S (wielka litera)'; Command = "cmd /c `"rmdir /S $work\x`""; Reason = 'cmd rmdir /S' }
    @{ Name = 'cmd /c rm -rf (w cmd rm to rm.exe)'; Command = "cmd /c `"rm -rf $work\x`""; Reason = 'rm -rf' }
    @{ Name = 'Start-Process rm (poza PowerShellem rm to rm.exe)'; Command = "Start-Process rm -ArgumentList '-rf', '$work\x'"; Reason = 'rm -rf' }
    @{ Name = 'Start-Process cmd /c rd /s'; Command = "Start-Process cmd -ArgumentList '/c rd /s $work\x'"; Reason = 'cmd rd /s' }
    @{ Name = 'w pwsh -c'; Command = "pwsh -c `"Remove-Item -Recurse $work\x`""; Reason = '-Recurse' }
    @{ Name = 'w iex'; Command = "iex 'Remove-Item -Recurse $work\x'"; Reason = '-Recurse' }
    @{ Name = 'w potoku ForEach-Object'; Command = "Get-ChildItem $work | ForEach-Object { Remove-Item `$_.FullName -Recurse }"; Reason = '-Recurse' }
    @{ Name = 'w podwyrazeniu napisu'; Command = "Write-Host `"`$(Remove-Item -Recurse $work\x)`""; Reason = '-Recurse' }
)

Test-Allowed -Group 'kategoria 4' -Cases @(
    @{ Name = 'Remove-Item pliku w DTCode'; Command = "Remove-Item $work\x.txt" }
    @{ Name = 'Remove-Item -Recurse:$false'; Command = "Remove-Item $work\x -Recurse:`$false" }
    @{ Name = 'cmd /c del pliku w DTCode'; Command = "cmd /c `"del $work\x.txt`"" }
    @{ Name = '[IO.Directory]::Delete pustego katalogu'; Command = "[IO.Directory]::Delete('$work\x')" }
    @{ Name = 'robocopy /E w DTCode'; Command = "robocopy $work\a $work\b /E /XD node_modules" }
    # Swiadome luki: usuwanie pojedynczego elementu metoda.
    @{ Name = '.Delete() bez argumentu (swiadoma luka)'; Command = "(Get-Item $work\x).Delete()" }
    @{ Name = '| % Delete (swiadoma luka)'; Command = "Get-ChildItem $work\x | % Delete" }
)

# ============================================================================
# 5. Zapis poza D:\projects\DTCode i %TEMP%
# ============================================================================

$outsideReason = 'zapis poza'
Test-Denied -Category 5 -Cases @(
    @{ Name = 'Set-Content'; Command = 'Set-Content -Path D:\poza-dtcode\x.txt -Value x'; Reason = 'D:\poza-dtcode\x.txt' }
    @{ Name = 'Add-Content (alias ac)'; Command = 'ac C:\x.txt x'; Reason = 'C:\x.txt' }
    @{ Name = 'Out-File w potoku'; Command = 'Get-Date | Out-File C:\x.txt'; Reason = 'C:\x.txt' }
    @{ Name = 'przekierowanie >'; Command = "'x' > C:\x.txt"; Reason = 'przekierowanie >' }
    @{ Name = 'przekierowanie >>'; Command = 'git status >> C:\x.txt'; Reason = 'przekierowanie >' }
    @{ Name = 'New-Item'; Command = 'New-Item -ItemType Directory C:\x'; Reason = 'C:\x' }
    @{ Name = 'mkdir'; Command = 'mkdir C:\x'; Reason = 'C:\x' }
    @{ Name = 'New-Item -Path -Name'; Command = 'New-Item -Path C:\ -Name a.txt'; Reason = 'C:\a.txt' }
    @{ Name = 'New-Item -Name wychodzace przez ..'; Command = "New-Item -Path $work -Name ..\..\..\a.txt"; Reason = 'D:\a.txt' }
    @{ Name = 'Copy-Item (cel)'; Command = "Copy-Item $work\a.txt C:\x"; Reason = 'C:\x' }
    @{ Name = 'cp (alias)'; Command = "cp $work\a.txt C:\x"; Reason = 'C:\x' }
    @{ Name = 'Move-Item (zrodlo poza)'; Command = "Move-Item C:\a.txt $work\"; Reason = 'C:\a.txt' }
    @{ Name = 'Rename-Item'; Command = 'Rename-Item C:\a.txt b.txt'; Reason = 'C:\a.txt' }
    @{ Name = 'Remove-Item bez -Recurse'; Command = 'Remove-Item C:\x.txt'; Reason = 'C:\x.txt' }
    @{ Name = 'Tee-Object -FilePath'; Command = 'Get-Date | Tee-Object -FilePath C:\x.txt'; Reason = 'C:\x.txt' }
    @{ Name = 'Expand-Archive -DestinationPath'; Command = "Expand-Archive $work\a.zip -DestinationPath C:\x"; Reason = 'C:\x' }
    @{ Name = 'Invoke-WebRequest -OutFile'; Command = "Invoke-WebRequest $url -OutFile C:\x.png"; Reason = 'C:\x.png' }
    @{ Name = 'iwr skrot -OutF'; Command = "iwr $url -OutF C:\x.png"; Reason = 'C:\x.png' }
    @{ Name = 'Start-Process -RedirectStandardOutput'; Command = 'Start-Process git -RedirectStandardOutput C:\x.txt'; Reason = 'C:\x.txt' }
    @{ Name = '[IO.File]::WriteAllText'; Command = "[IO.File]::WriteAllText('C:\x.txt', 'x')"; Reason = 'C:\x.txt' }
    @{ Name = '[System.IO.File]::AppendAllText'; Command = "[System.IO.File]::AppendAllText('C:\x.txt', 'x')"; Reason = 'C:\x.txt' }
    @{ Name = '[IO.File]::Copy (cel)'; Command = "[IO.File]::Copy('$work\a', 'C:\b')"; Reason = 'C:\b' }
    @{ Name = '[IO.File]::Move (zrodlo)'; Command = "[IO.File]::Move('C:\a', '$work\b')"; Reason = 'C:\a' }
    @{ Name = '[IO.File]::Delete'; Command = "[IO.File]::Delete('C:\a')"; Reason = 'C:\a' }
    @{ Name = '[IO.Directory]::CreateDirectory'; Command = "[IO.Directory]::CreateDirectory('C:\a')"; Reason = 'C:\a' }
    @{ Name = 'nazwa metody zapisu w zmiennej'; Command = "`$m = 'WriteAllText'; [IO.File]::`$m('$work\a', 'b')"; Reason = 'nazwa metody w zmiennej' }
    @{ Name = 'curl -o'; Command = "curl.exe -o C:\x.png $url"; Reason = 'curl -o C:\x.png' }
    @{ Name = 'curl --output'; Command = "curl --output C:\x.png $url"; Reason = 'curl --output' }
    @{ Name = 'curl zbitka -sSLo'; Command = "curl.exe -sSLo C:\x.png $url"; Reason = 'curl -o C:\x.png' }
    @{ Name = 'curl -o doklejone do sciezki'; Command = "curl.exe -oC:\x.png $url"; Reason = 'curl -o C:\x.png' }
    @{ Name = 'curl --dump-header'; Command = "curl.exe --dump-header C:\h.txt $url"; Reason = 'C:\h.txt' }
    @{ Name = 'curl -O z --output-dir'; Command = "curl.exe -O --output-dir C:\x $url"; Reason = '--output-dir C:\x' }
    @{ Name = 'curl --output-dir= przed -O'; Command = "curl.exe --output-dir=C:\x -O $url"; Reason = '--output-dir C:\x' }
    @{ Name = 'curl -O do katalogu roboczego poza DTCode'; Command = "curl.exe -O $url"; Cwd = 'C:\poza-dtcode'; Reason = 'curl -O' }
    @{ Name = 'robocopy (cel)'; Command = "robocopy $work\a C:\x /E"; Reason = 'robocopy (cel)' }
    @{ Name = 'robocopy /LOG:'; Command = "robocopy $work\a $work\b /E /LOG:C:\x.log"; Reason = 'robocopy /LOG' }
    @{ Name = 'katalog domowy ~'; Command = 'Set-Content ~\x.txt y'; Reason = $outsideReason }
    @{ Name = 'dysk PowerShella spoza systemu plikow'; Command = 'New-Item alias:g -Value git'; Reason = 'spoza systemu plikow' }
    @{ Name = 'parametry przez splatting'; Command = "`$p = @{ Path = 'C:\x.txt'; Value = 'x' }; Set-Content @p"; Reason = 'splatting' }
    @{ Name = 'sciezka z potoku'; Command = "Get-ChildItem $work -Filter *.tmp | Remove-Item"; Reason = 'z potoku' }
    # Sciezka w zmiennej: rozwiazana, gdy zmienna przypisano raz stala.
    @{ Name = 'zmienna stala z interpolacja'; Command = "`$dir = 'C:\x'; curl.exe -o `"`$dir\a.png`" $url"; Reason = 'C:\x\a.png' }
    @{ Name = 'zmienna z Join-Path ze stalych'; Command = "`$p = Join-Path 'C:\' 'x.txt'; Set-Content `$p y"; Reason = 'C:\x.txt' }
    @{ Name = 'zmienna z Join-Path z nazwanymi parametrami'; Command = "`$p = Join-Path -Path C:\ -ChildPath x.txt; Set-Content `$p y"; Reason = 'C:\x.txt' }
    @{ Name = 'zmienna z [IO.Path]::Combine'; Command = "`$p = [IO.Path]::Combine('C:\', 'x.txt'); Set-Content `$p y"; Reason = 'C:\x.txt' }
    @{ Name = 'Combine: drugi czlon bezwzgledny zastepuje pierwszy'; Command = "[IO.File]::WriteAllText([IO.Path]::Combine('D:\projects\DTCode\x', 'C:\Windows\y.txt'), '1')"; Reason = 'C:\Windows\y.txt' }
    @{ Name = 'Combine: drugi czlon w zmiennej w cudzyslowie'; Command = "foreach (`$n in `$lista) { [IO.File]::WriteAllText([IO.Path]::Combine('D:\projects\DTCode\x', `"`$n`"), '1') }"; Reason = 'nie da sie ustalic' }
    @{ Name = 'Combine: drugi czlon w zmiennej'; Command = "foreach (`$n in `$lista) { [IO.File]::WriteAllText([IO.Path]::Combine('D:\projects\DTCode\x', `$n), '1') }"; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna z laczenia napisow +'; Command = "`$p = 'C:\' + 'x.txt'; Set-Content `$p y"; Reason = 'C:\x.txt' }
    # Sciezka nierozwiazywalna -> odmowa z prosba o sciezke doslowna.
    @{ Name = 'zmienna nieprzypisana'; Command = 'Set-Content $plik y'; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna przypisana dwa razy'; Command = "`$p = '$work\a.txt'; `$p = 'C:\a.txt'; Set-Content `$p y"; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna przypisana w bloku'; Command = "if (`$true) { `$p = '$work\a.txt' }; Set-Content `$p y"; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna uzyta przed przypisaniem'; Command = "Set-Content `$p y; `$p = '$work\a.txt'"; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna petli w srodku sciezki'; Command = "foreach (`$f in 'a') { Set-Content `"$work\`$f\x.txt`" y }"; Reason = 'nie da sie ustalic' }
    # Sciezka wzgledna: od katalogu roboczego z JSON-u.
    @{ Name = 'wzgledna od katalogu roboczego poza DTCode'; Command = 'Set-Content x.txt y'; Cwd = 'C:\poza-dtcode'; Reason = 'C:\poza-dtcode\x.txt' }
    @{ Name = 'wzgledna bez katalogu roboczego'; Command = 'Set-Content x.txt y'; Cwd = $null; Reason = 'sciezka wzgledna' }
    @{ Name = 'wzgledna po zmianie katalogu w poleceniu'; Command = 'Set-Location C:\; Set-Content x.txt y'; Reason = 'sciezka wzgledna' }
    @{ Name = 'wzgledna po Push-Location i Pop-Location'; Command = "Push-Location $work; Pop-Location; 'x' > x.txt"; Reason = 'sciezka wzgledna' }
    @{ Name = 'wzgledna, Set-Location nie jest pierwsza instrukcja'; Command = "Get-Date; Set-Location $work; Set-Content x.txt y"; Cwd = 'C:\poza-dtcode'; Reason = 'sciezka wzgledna' }
    @{ Name = 'wzgledna, Set-Location do katalogu wzglednego'; Command = 'Set-Location src; Set-Content x.txt y'; Cwd = 'C:\poza-dtcode'; Reason = 'sciezka wzgledna' }
    @{ Name = 'wzgledna od katalogu z Set-Location wychodzi poza %TEMP%'; Command = "Set-Location $localProject; Set-Content ..\..\..\x.txt y"; Reason = [System.IO.Path]::GetFullPath("$localProject\..\..\..\x.txt") }
    # Set-Location do katalogu, ktorego nie ma, zglasza blad, a polecenia po nim ida w starym katalogu.
    @{ Name = 'wzgledna po cd do nieistniejacego katalogu w DTCode, katalog z JSON-u poza DTCode'; Command = 'cd D:\projects\DTCode\nie-ma-takiego-katalogu; Set-Content x.txt 1'; Cwd = 'C:\poza-dtcode'; Reason = 'C:\poza-dtcode\x.txt' }
    @{ Name = 'wzgledna po Push-Location do nieistniejacego katalogu, katalog z JSON-u poza DTCode'; Command = 'Push-Location D:\projects\DTCode\nie-ma-takiego-katalogu; Set-Content x.txt 1'; Cwd = 'C:\poza-dtcode'; Reason = 'C:\poza-dtcode\x.txt' }
    # Cmdlety spoza tabeli z czasownikiem zapisu: cele to parametry sciezki.
    @{ Name = 'Set-ItemProperty w rejestrze'; Command = 'Set-ItemProperty -Path HKCU:\Software\X -Name a -Value 1'; Reason = 'HKCU:' }
    @{ Name = 'New-ItemProperty w rejestrze (HKLM)'; Command = 'New-ItemProperty -Path HKLM:\Software\X -Name a'; Reason = 'HKLM:' }
    @{ Name = 'Set-ItemProperty ze sciezka Registry::'; Command = 'Set-ItemProperty -LiteralPath Registry::HKEY_CURRENT_USER\Software\X -Name a -Value 1'; Reason = 'Registry:' }
    @{ Name = 'Start-Transcript poza DTCode'; Command = 'Start-Transcript -Path C:\x.txt'; Reason = 'C:\x.txt' }
    @{ Name = 'Start-Transcript -OutputDirectory poza DTCode'; Command = 'Start-Transcript -OutputDirectory C:\x'; Reason = 'C:\x' }
    @{ Name = 'Set-ItemProperty ze sciezka dostawcy z pelna nazwa'; Command = 'Set-ItemProperty -Path Microsoft.PowerShell.Core\Registry::HKEY_CURRENT_USER\Software\X -Name a -Value 1'; Reason = 'Registry::' }
    @{ Name = 'Set-Acl -Path poza DTCode'; Command = 'Set-Acl -Path C:\x.txt -AclObject $acl'; Reason = 'C:\x.txt' }
    @{ Name = 'Copy-ItemProperty -Destination poza DTCode'; Command = "Copy-ItemProperty -Path $work\a -Destination C:\x -Name n"; Reason = 'C:\x' }
    # Dowiazania tworzy tylko architekt, niezaleznie od celu.
    @{ Name = 'New-Item -ItemType Junction w DTCode'; Command = "New-Item -ItemType Junction -Path $work\j -Value $work\a"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'New-Item -ItemType SymbolicLink w DTCode'; Command = "New-Item -ItemType SymbolicLink -Path $work\j -Value $work\a"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'New-Item -Type HardLink (alias parametru)'; Command = "New-Item -Type HardLink -Path $work\j -Value $work\a"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'New-Item -It Junction (skrot parametru)'; Command = "New-Item -It Junction -Path $work\j -Value $work\a"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'ni -ItemType SymbolicLink (alias polecenia)'; Command = "ni -ItemType SymbolicLink -Path $work\j -Value $work\a"; Reason = 'tworzy tylko architekt' }
    @{ Name = '[IO.Directory]::CreateSymbolicLink w DTCode'; Command = "[IO.Directory]::CreateSymbolicLink('$work\j', '$work\a')"; Reason = 'tworzy tylko architekt' }
    @{ Name = '[IO.File]::CreateSymbolicLink w DTCode'; Command = "[IO.File]::CreateSymbolicLink('$work\j', '$work\a')"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'cmd /c mklink /J w DTCode'; Command = "cmd /c mklink /J $work\j $work\a"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'cmd.exe /c mklink w cudzyslowie'; Command = "cmd.exe /c `"mklink /D $work\j $work\a`""; Reason = 'tworzy tylko architekt' }
    @{ Name = 'fsutil hardlink create w DTCode'; Command = "fsutil hardlink create $work\j $work\a"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'fsutil reparsepoint'; Command = "fsutil reparsepoint delete $work\j"; Reason = 'tworzy tylko architekt' }
    @{ Name = 'fsutil z podpoleceniem w zmiennej'; Command = "fsutil `$p create $work\j $work\a"; Reason = 'fsutil: podpolecenie w zmiennej' }
    @{ Name = 'FileInfo.CreateAsSymbolicLink'; Command = "(Get-Item $work\j).CreateAsSymbolicLink('$work\a')"; Reason = 'tworzy tylko architekt' }
    # Konstruktory .NET otwieraja plik pierwszym argumentem.
    @{ Name = 'New-Object System.IO.StreamWriter(...)'; Command = "New-Object System.IO.StreamWriter('C:\x.txt')"; Reason = 'C:\x.txt' }
    @{ Name = 'New-Object IO.StreamWriter (nazwa skrocona, argument pozycyjny)'; Command = 'New-Object IO.StreamWriter C:\x.txt'; Reason = 'C:\x.txt' }
    @{ Name = 'New-Object -TypeName IO.FileStream -ArgumentList'; Command = "New-Object -TypeName IO.FileStream -ArgumentList 'C:\x.bin', 'Create'"; Reason = 'C:\x.bin' }
    @{ Name = 'New-Object System.IO.FileStream z lista w nawiasie'; Command = "New-Object System.IO.FileStream -ArgumentList ('C:\x.bin', 'Create')"; Reason = 'C:\x.bin' }
    @{ Name = '[IO.StreamWriter]::new'; Command = "[IO.StreamWriter]::new('C:\x.txt')"; Reason = 'C:\x.txt' }
    @{ Name = '[System.IO.FileStream]::new'; Command = "[System.IO.FileStream]::new('C:\x.bin', 'Create')"; Reason = 'C:\x.bin' }
    # Metody zapisu [IO.File] i [IO.Directory].
    @{ Name = '[IO.File]::Create'; Command = "[IO.File]::Create('C:\x.bin')"; Reason = 'C:\x.bin' }
    @{ Name = '[IO.File]::Open'; Command = "[IO.File]::Open('C:\x.bin', 'Create')"; Reason = 'C:\x.bin' }
    @{ Name = '[IO.File]::OpenWrite'; Command = "[IO.File]::OpenWrite('C:\x.bin')"; Reason = 'C:\x.bin' }
    @{ Name = '[IO.File]::AppendAllText'; Command = "[IO.File]::AppendAllText('C:\x.txt', 'a')"; Reason = 'C:\x.txt' }
    @{ Name = '[IO.File]::Replace (cel)'; Command = "[IO.File]::Replace('$work\a', 'C:\b', '$work\c')"; Reason = 'C:\b' }
    @{ Name = '[IO.Directory]::Move (cel)'; Command = "[IO.Directory]::Move('$work\a', 'C:\b')"; Reason = 'C:\b' }
    # Programy: cel to ostatni argument (xcopy, expand), katalog z -C albo roboczy (tar -x), plik z -f (tar -c).
    @{ Name = 'xcopy do katalogu poza DTCode'; Command = "xcopy $work\a C:\x /E /Y"; Reason = 'C:\x' }
    @{ Name = 'xcopy bez celu kopiuje do katalogu roboczego poza DTCode'; Command = 'xcopy a /E'; Cwd = 'C:\poza-dtcode'; Reason = 'C:\poza-dtcode' }
    @{ Name = 'xcopy w tekscie cmd /c'; Command = "cmd /c `"xcopy $work\a C:\x /E`""; Reason = 'C:\x' }
    @{ Name = 'tar -xf z -C poza DTCode'; Command = 'tar -xf a.tar -C C:\x'; Reason = 'C:\x' }
    @{ Name = 'tar xzf z --directory= poza DTCode'; Command = 'tar xzf a.tar --directory=C:\x'; Reason = 'C:\x' }
    @{ Name = 'tar -xf bez -C, katalog roboczy poza DTCode'; Command = 'tar -xf a.tar'; Cwd = 'C:\poza-dtcode'; Reason = 'C:\poza-dtcode' }
    @{ Name = 'tar -czf do pliku poza DTCode'; Command = "tar -czf C:\x.tgz $work\src"; Reason = 'C:\x.tgz' }
    @{ Name = 'tar --create --file= poza DTCode'; Command = 'tar --create --file=C:\x.tar src'; Reason = 'C:\x.tar' }
    @{ Name = 'tar -xf ze skrotem --dir= poza DTCode'; Command = 'tar -xf a.tar --dir=C:\x'; Reason = 'C:\x' }
    @{ Name = 'tar -xf z aliasem --cd poza DTCode'; Command = 'tar -xf a.tar --cd C:\x'; Reason = 'C:\x' }
    @{ Name = 'tar -xPf: sciezki bezwzgledne z archiwum'; Command = "tar -xPf a.tar -C $work\x"; Reason = 'sciezki bezwzgledne' }
    @{ Name = 'tar --extract --absolute-paths'; Command = "tar --extract --absolute-paths --file=a.tar"; Reason = 'sciezki bezwzgledne' }
    @{ Name = 'tar -xf --insecure (synonim -P w bsdtar)'; Command = "tar -xf a.tar --insecure -C $work\x"; Reason = 'sciezki bezwzgledne' }
    @{ Name = 'tar -xf ze skrotem --absolute'; Command = "tar -xf a.tar --absolute -C $work\x"; Reason = 'sciezki bezwzgledne' }
    @{ Name = 'Set-Content ze sciezka Function::'; Command = 'Set-Content -Path Function::prompt -Value x'; Reason = 'Function::' }
    @{ Name = 'expand do katalogu poza DTCode'; Command = "expand $work\a.cab C:\x"; Reason = 'C:\x' }
    @{ Name = 'Expand-Archive -DestinationPath poza DTCode'; Command = "Expand-Archive -Path $work\a.zip -DestinationPath C:\x"; Reason = 'C:\x' }
    # Obejscia.
    @{ Name = 'w pwsh -c'; Command = 'pwsh -c "Set-Content C:\x.txt y"'; Reason = 'C:\x.txt' }
    @{ Name = 'w pwsh -wd (katalog z parametru)'; Command = 'pwsh -wd C:\ -c "Set-Content a.txt x"'; Reason = 'C:\a.txt' }
    @{ Name = 'w iex'; Command = "iex 'Out-File -FilePath C:\x.txt'"; Reason = 'C:\x.txt' }
    @{ Name = 'w cmd /c: przekierowanie'; Command = 'cmd /c "git status > C:\x.txt"'; Reason = 'cmd >' }
    @{ Name = 'w cmd /c: przekierowanie po potoku'; Command = 'cmd /c "type a.txt | findstr x >> C:\log.txt"'; Reason = 'cmd >' }
    @{ Name = 'w cmd /c: copy'; Command = 'cmd /c "copy a.txt C:\x\"'; Reason = 'cmd copy' }
    @{ Name = 'w cmd /c: mkdir'; Command = 'cmd /c "mkdir C:\x"'; Reason = 'cmd mkdir' }
    @{ Name = 'w petli'; Command = "foreach (`$i in 1..2) { Add-Content C:\x.txt `$i }"; Reason = 'C:\x.txt' }
)

Test-Allowed -Group 'kategoria 5' -Cases @(
    @{ Name = 'Set-Content w DTCode'; Command = "Set-Content $work\x.txt y" }
    @{ Name = 'Set-Content w %TEMP%'; Command = "Set-Content '$testDir\x.txt' y" }
    @{ Name = 'Set-Content do $env:TEMP'; Command = 'Set-Content "$env:TEMP\x.txt" y' }
    @{ Name = 'przekierowanie wzgledne od katalogu roboczego'; Command = "'x' > plik.txt" }
    @{ Name = 'wzgledna od katalogu z Set-Location, katalog z JSON-u poza DTCode'; Command = "Set-Location $localProject; Set-Content x.txt y"; Cwd = 'C:\poza-dtcode' }
    @{ Name = 'wzgledna od katalogu z Set-Location, bez katalogu z JSON-u'; Command = "Set-Location $localProject; Set-Content x.txt y"; Cwd = $null }
    @{ Name = 'wzgledna po cd do istniejacego katalogu, katalog z JSON-u poza DTCode'; Command = "cd $localProject; Set-Content x.txt 1"; Cwd = 'C:\poza-dtcode' }
    @{ Name = 'wzgledna po cd do nieistniejacego katalogu, katalog z JSON-u w DTCode'; Command = "cd $localProject\nie-ma-takiego; Set-Content x.txt 1"; Cwd = $localProject }
    @{ Name = 'przekierowania do $null i nul'; Command = 'git status > $null; Get-Date > nul' }
    @{ Name = 'curl -o w DTCode'; Command = "curl.exe -sSLo $work\figma\x.png $url" }
    @{ Name = 'curl -o ze zmienna stala w DTCode'; Command = "`$dir = '$work\figma'; curl.exe -sfL -o `"`$dir\a.png`" $url; curl.exe -sfL -o `"`$dir\b.png`" $url" }
    @{ Name = 'curl -O do katalogu roboczego w DTCode'; Command = "curl.exe -O $url" }
    @{ Name = 'Join skleja czlony, takze bezwzgledny drugi'; Command = "[IO.File]::WriteAllText([IO.Path]::Join('D:\projects\DTCode\x', 'C:\Windows\y.txt'), '1')" }
    @{ Name = 'Join ze zmienna nazwa pliku w katalogu DTCode'; Command = "foreach (`$n in `$lista) { [IO.File]::WriteAllText([IO.Path]::Join('D:\projects\DTCode\x', `"`$n`"), '1') }" }
    @{ Name = 'Combine ze stalych czlonow w DTCode'; Command = "[IO.File]::WriteAllText([IO.Path]::Combine('D:\projects\DTCode\x', 'y.txt'), '1')" }
    @{ Name = 'Set-ItemProperty pliku w DTCode'; Command = "Set-ItemProperty -Path $work\a.txt -Name IsReadOnly -Value `$true" }
    @{ Name = 'Start-Transcript w DTCode'; Command = "Start-Transcript -Path $work\t.txt" }
    @{ Name = 'Export-Csv w DTCode'; Command = "Get-Date | Export-Csv -Path $work\a.csv" }
    @{ Name = 'Out-String (bez parametru sciezki)'; Command = 'Get-Date | Out-String' }
    @{ Name = 'Set-Variable i New-Object bez sciezki'; Command = 'Set-Variable x 1; New-Object System.Text.StringBuilder' }
    @{ Name = 'Set-Location poza DTCode to nie zapis'; Command = 'Set-Location C:\' }
    @{ Name = 'New-Item -ItemType Directory'; Command = "New-Item -ItemType Directory -Path $work\d" }
    @{ Name = 'New-Item -ItemType File'; Command = "New-Item -ItemType File -Path $work\d.txt" }
    @{ Name = 'New-Object System.IO.StreamWriter w DTCode'; Command = "New-Object System.IO.StreamWriter('$work\x.txt')" }
    @{ Name = 'New-Object -TypeName IO.FileStream w DTCode'; Command = "New-Object -TypeName IO.FileStream -ArgumentList '$work\x.bin', 'Create'" }
    @{ Name = '[IO.StreamWriter]::new w DTCode'; Command = "[IO.StreamWriter]::new('$work\x.txt')" }
    @{ Name = '[IO.FileStream]::new w DTCode'; Command = "[IO.FileStream]::new('$work\x.bin', 'Create')" }
    @{ Name = '[IO.File]::Open w DTCode'; Command = "[IO.File]::Open('$work\x.bin', 'Create')" }
    @{ Name = 'xcopy do katalogu w DTCode'; Command = "xcopy C:\zrodlo $work\b /E /Y" }
    @{ Name = 'tar -xf z -C w DTCode'; Command = "tar -xf C:\a.tar -C $work\x" }
    @{ Name = 'tar -xf bez -C, katalog roboczy w DTCode'; Command = 'tar -xf a.tar' }
    @{ Name = 'tar -czf do pliku w DTCode'; Command = "tar -czf $work\x.tgz src" }
    @{ Name = 'tar -tf: tylko lista, nic nie zapisuje'; Command = 'tar -tf C:\a.tar' }
    @{ Name = 'tar -xf ze skrotem --dir= w DTCode'; Command = "tar -xf C:\a.tar --dir=$work\x" }
    @{ Name = 'fsutil fsinfo: tylko odczyt'; Command = 'fsutil fsinfo drives' }
    @{ Name = 'expand do katalogu w DTCode'; Command = "expand C:\a.cab $work\x" }
    @{ Name = 'Expand-Archive -DestinationPath w DTCode'; Command = "Expand-Archive -Path C:\a.zip -DestinationPath $work\x" }
    @{ Name = 'Join-Path ze zmiennej stalej'; Command = "`$dir = Join-Path 'D:\projects\DTCode' '_robocze'; Set-Content (Join-Path `$dir 'a.txt') x" }
    @{ Name = 'New-Item -Path -Name w DTCode'; Command = "New-Item -Path $work -Name a.txt" }
    @{ Name = 'mkdir wzgledny od katalogu roboczego'; Command = 'mkdir src\nowy' }
    @{ Name = 'pwsh -wd w DTCode'; Command = "pwsh -wd $work -c `"Set-Content a.txt x`"" }
    @{ Name = 'cmd /c: przekierowanie w DTCode'; Command = "cmd /c `"git status 2>&1 > $work\x.txt`"" }
    @{ Name = 'cmd /c: copy w DTCode'; Command = "cmd /c `"copy a.txt $work\b.txt`"" }
    @{ Name = 'Copy-Item w DTCode'; Command = "Copy-Item $work\a.txt $repo\src\" }
    @{ Name = 'Out-String bez pliku'; Command = 'Get-ChildItem | Out-String' }
)

# Zmienna nazwa pliku na koncu sciezki ("$katalog\$nazwa", np. w petli po liscie plikow):
# katalog przed nia musi byc stalym katalogiem w DTCode albo %TEMP%.
Test-Allowed -Group 'kategoria 5, zmienna nazwa pliku' -Cases @(
    @{ Name = 'curl -o w petli'; Command = Get-Cmd @'
$dir = '@work\figma'
foreach ($n in 'a.png', 'b.png') { curl.exe -sfL -o "$dir\$n" @url }
'@ }
    @{ Name = 'curl --output, po nazwie jest rozszerzenie'; Command = Get-Cmd @'
$dir = '@work\figma'
foreach ($n in 'a', 'b') { curl.exe --output "$dir\$n.png" @url }
'@ }
    @{ Name = 'curl zbitka -sSLo'; Command = Get-Cmd @'
$dir = '@work\figma'
foreach ($n in 'a', 'b') { curl.exe -sSLo "$dir\$n" @url }
'@ }
    @{ Name = 'katalog z Join-Path ze stalych'; Command = Get-Cmd @'
$dir = Join-Path 'D:\projects\DTCode' '_robocze'
foreach ($n in 'a', 'b') { curl.exe -o "$dir\$n" @url }
'@ }
    @{ Name = 'katalog doslowny w DTCode'; Command = Get-Cmd @'
foreach ($n in 'a', 'b') { curl.exe -o "@work\figma\$n" @url }
'@ }
    @{ Name = 'katalog w %TEMP%'; Command = Get-Cmd @'
$dir = '@tmp'
foreach ($n in 'a', 'b') { curl.exe -o "$dir\$n" @url }
'@ }
    @{ Name = 'katalog wzgledny od katalogu roboczego w DTCode'; Command = Get-Cmd @'
foreach ($n in 'a', 'b') { curl.exe -o "out\$n" @url }
'@ }
    @{ Name = 'Set-Content'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { Set-Content "$dir\$n" x }
'@ }
    @{ Name = 'Out-File -FilePath'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { 'x' | Out-File -FilePath "$dir\$n.txt" }
'@ }
    @{ Name = 'New-Item -Path -Name'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { New-Item -Path $dir -Name $n -ItemType File }
'@ }
    @{ Name = 'Copy-Item (cel)'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { Copy-Item "$dir\zrodlo.txt" -Destination "$dir\kopia-$n" }
'@ }
    @{ Name = 'Move-Item (cel)'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { Move-Item "@work\x.txt" "$dir\$n" }
'@ }
    @{ Name = 'przekierowanie >'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { 'x' > "$dir\$n.txt" }
'@ }
    @{ Name = 'Join-Path katalog zmienna-nazwa'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { Set-Content (Join-Path $dir $n) x }
'@ }
    @{ Name = '[IO.File]::WriteAllText'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { [IO.File]::WriteAllText("$dir\$n", 'x') }
'@ }
    @{ Name = 'robocopy (cel)'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { robocopy "$dir\zrodlo" "$dir\$n" /E }
'@ }
    @{ Name = 'w tekscie pwsh -Command'; Command = Get-Cmd @'
pwsh -NoProfile -Command '$dir = ''@work''; foreach ($n in 1..2) { Set-Content "$dir\$n" y }'
'@ }
)

Test-Denied -Category 5 -Cases @(
    @{ Name = 'curl -o w petli, katalog poza DTCode'; Command = Get-Cmd @'
$dir = 'C:\x'
foreach ($n in 'a', 'b') { curl.exe -o "$dir\$n" @url }
'@; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'katalog z .. wychodzi poza DTCode'; Command = Get-Cmd @'
$dir = '@work\..\..\poza'
foreach ($n in 'a', 'b') { curl.exe -o "$dir\$n" @url }
'@; Reason = '<nazwa>' }
    @{ Name = 'katalog bez konca na separatorze: nazwa dokleja sie do katalogu'; Command = Get-Cmd @'
$dir = 'D:\projects\DTCode'
foreach ($n in 'a', 'b') { curl.exe -o "$dir$n" @url }
'@; Reason = 'D:\projects\DTCode<nazwa>' }
    @{ Name = 'katalog zmienny, nazwa zmienna'; Command = Get-Cmd @'
foreach ($a in 'x') { foreach ($b in 'y') { curl.exe -o "$a\$b\plik" @url } }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'katalog zmienny na poczatku sciezki'; Command = Get-Cmd @'
foreach ($a in 'x') { curl.exe -o "$a\plik" @url }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna w srodku sciezki, stala wartosc dalej'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { curl.exe -o "$dir\$n\plik.png" @url }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'dwie zmienne w katalogach'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a') { foreach ($m in 'b') { curl.exe -o "$dir\$n\$m\plik" @url } }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'katalog przypisany dwa razy'; Command = Get-Cmd @'
$dir = '@work'
$dir = 'C:\x'
foreach ($n in 'a', 'b') { curl.exe -o "$dir\$n" @url }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'katalog przypisany w petli'; Command = Get-Cmd @'
foreach ($n in 'a', 'b') { $dir = '@work'; curl.exe -o "$dir\$n" @url }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'sama zmienna jako sciezka'; Command = Get-Cmd @'
foreach ($n in 'a', 'b') { curl.exe -o $n @url }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'dysk Env: ze zmienna nazwa'; Command = 'foreach ($n in ''a'') { Set-Content "env:\$n" x }'; Reason = 'zwyklym katalogiem' }
    @{ Name = 'wzgledny katalog, katalog roboczy poza DTCode'; Command = 'foreach ($n in ''a'') { Set-Content "out\$n" x }'; Cwd = 'C:\poza-dtcode'; Reason = 'C:\poza-dtcode\out\<nazwa>' }
    @{ Name = 'wzgledny katalog po zmianie katalogu w poleceniu'; Command = 'Set-Location C:\; foreach ($n in ''a'') { Set-Content "out\$n" x }'; Reason = 'zwyklym katalogiem' }
    @{ Name = 'Set-Content poza DTCode'; Command = 'foreach ($n in ''a'') { Set-Content "C:\x\$n" y }'; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'Out-File poza DTCode'; Command = 'foreach ($n in ''a'') { ''y'' | Out-File "C:\x\$n.txt" }'; Reason = 'C:\x\<nazwa>.txt' }
    @{ Name = 'New-Item -Path -Name poza DTCode'; Command = 'foreach ($n in ''a'') { New-Item -Path C:\x -Name $n }'; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'Copy-Item (cel) poza DTCode'; Command = "foreach (`$n in 'a') { Copy-Item $work\a.txt `"C:\x\`$n`" }"; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'Move-Item (cel) poza DTCode'; Command = "foreach (`$n in 'a') { Move-Item $work\a.txt `"C:\x\`$n`" }"; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'Move-Item (zrodlo) poza DTCode'; Command = "foreach (`$n in 'a') { Move-Item `"C:\x\`$n`" $work\a.txt }"; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'przekierowanie > poza DTCode'; Command = 'foreach ($n in ''a'') { ''y'' > "C:\x\$n.txt" }'; Reason = 'C:\x\<nazwa>.txt' }
    @{ Name = 'Join-Path poza DTCode'; Command = 'foreach ($n in ''a'') { Set-Content (Join-Path ''C:\x'' $n) y }'; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'Join-Path z katalogiem zmiennym'; Command = 'foreach ($n in ''a'') { Set-Content (Join-Path $n ''plik'') y }'; Reason = 'nie da sie ustalic' }
    @{ Name = '[IO.File]::WriteAllText poza DTCode'; Command = 'foreach ($n in ''a'') { [IO.File]::WriteAllText("C:\x\$n", ''y'') }'; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'robocopy (cel) poza DTCode'; Command = "foreach (`$n in 'a') { robocopy $work\a `"C:\x\`$n`" /E }"; Reason = 'robocopy (cel)' }
    @{ Name = 'w tekscie pwsh -Command, katalog poza DTCode'; Command = Get-Cmd @'
pwsh -NoProfile -Command '$dir = ''C:\x''; foreach ($n in 1..2) { Set-Content "$dir\$n" y }'
'@; Reason = 'C:\x\<nazwa>' }
)

# Zmienna przypisana raz (takze w petli) do sciezki ze stalym katalogiem i zmienna
# nazwa pliku: jej wartosc widza tylko sciezki zapisu.
Test-Allowed -Group 'kategoria 5, zmienna ze sciezka' -Cases @(
    @{ Name = 'curl -o $out, $out = Join-Path $dir $i[0] w petli'; Command = Get-Cmd @'
$dir = '@work\figma'
$items = @(@('a.png', '@url'), @('b.png', '@url'))
foreach ($i in $items) { $out = Join-Path $dir $i[0]; curl.exe -sfL -o $out $i[1] }
'@ }
    @{ Name = 'Set-Content $out, $out = "$dir\$n.txt"'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { $out = "$dir\$n.txt"; Set-Content $out x }
'@ }
    @{ Name = 'zmienna ze sciezka przypisana poza petla'; Command = Get-Cmd @'
$dir = '@tmp'
$name = Get-Date
$out = Join-Path $dir $name
Set-Content $out x
'@ }
)

Test-Denied -Category 5 -Cases @(
    @{ Name = 'zmienna ze sciezka przypisana dwa razy'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { $out = Join-Path $dir $n; curl.exe -o $out @url }
$out = 'C:\x'
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna ze sciezka, katalog poza DTCode'; Command = Get-Cmd @'
$dir = 'C:\x'
foreach ($n in 'a', 'b') { $out = Join-Path $dir $n; curl.exe -o $out @url }
'@; Reason = 'C:\x\<nazwa>' }
    @{ Name = 'zmienna ze sciezka zlozona operatorem +='; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { $out += "$dir\$n"; curl.exe -o $out @url }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna ze sciezka, zmienna czesc w srodku'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { $out = Join-Path $dir "$n\plik"; curl.exe -o $out @url }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna ze sciezka uzyta przed przypisaniem'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { curl.exe -o $out @url; $out = Join-Path $dir $n }
'@; Reason = 'nie da sie ustalic' }
    @{ Name = 'zmienna ze sciezka bez stalego katalogu'; Command = Get-Cmd @'
foreach ($n in 'a', 'b') { $out = Join-Path $n 'plik'; curl.exe -o $out @url }
'@; Reason = 'nie da sie ustalic' }
)

# Poza sciezka zapisu taka zmienna nie jest stala: argument zostaje nieznany.
Test-Denied -Category 1 -Cases @(
    @{ Name = 'zmienna ze sciezka jako argument gita'; Command = Get-Cmd @'
$dir = '@work'
foreach ($n in 'a', 'b') { $out = Join-Path $dir $n; git -C $out status }
'@; Reason = 'argument w zmiennej' }
)

# Katalog roboczy: Cwd w argumentach narzedzia ma pierwszenstwo przed cwd agenta.
$result = Invoke-Guard -ToolName 'run_command' -ToolArgs @{ CommandLine = 'Set-Content x.txt y'; Cwd = $work } -Access 'write' -WorkingDirectory 'C:\poza-dtcode'
Assert-Decision -Name 'kategoria 5, przechodzi: wzgledna od Cwd z argumentow narzedzia' -Result $result -Expected 'ask'
$result = Invoke-Guard -ToolName 'run_command' -ToolArgs @{ CommandLine = 'Set-Content x.txt y'; Cwd = 'C:\poza-dtcode' } -Access 'write' -WorkingDirectory $work
Assert-Decision -Name 'kategoria 5, odmowa: Cwd z argumentow wskazuje katalog poza DTCode' -Result $result -Expected 'deny' -ReasonPrefix "dtcode-guard (tryb write): $($categoryNames[5]):" -ReasonContains 'C:\poza-dtcode\x.txt'

# ============================================================================
# 6. Podmiana uruchamianego programu
# ============================================================================

Test-Denied -Category 6 -Cases @(
    @{ Name = '$env:PATH ='; Command = "`$env:PATH = '$work;' + `$env:PATH; git status"; Reason = '$env:PATH' }
    @{ Name = '$env:Path += (inna wielkosc liter)'; Command = "`$env:Path += ';$work'"; Reason = '$env:Path' }
    @{ Name = '${env:NODE_OPTIONS} ='; Command = '${env:NODE_OPTIONS} = "--require ./x.js"'; Reason = 'NODE_OPTIONS' }
    @{ Name = '$env:NODE_PATH ='; Command = "`$env:NODE_PATH = '$work'"; Reason = 'NODE_PATH' }
    @{ Name = '$env:PATHEXT ='; Command = '$env:PATHEXT = ".PS1;.EXE"'; Reason = 'PATHEXT' }
    @{ Name = '$env:PSModulePath ='; Command = "`$env:PSModulePath = '$work'"; Reason = 'PSModulePath' }
    @{ Name = '$env:COMSPEC ='; Command = "`$env:COMSPEC = '$work\x.exe'"; Reason = 'COMSPEC' }
    @{ Name = '$env:GIT_DIR ='; Command = "`$env:GIT_DIR = '$work'; git status"; Reason = 'GIT_DIR' }
    @{ Name = '$env:git_ssh_command (male litery)'; Command = '$env:git_ssh_command = "x"'; Reason = 'git_ssh_command' }
    @{ Name = '$env:PYTHONPATH ='; Command = "`$env:PYTHONPATH = '$work'"; Reason = 'PYTHONPATH' }
    @{ Name = '$env:npm_config_registry ='; Command = '$env:npm_config_registry = "https://example.com"'; Reason = 'npm_config_registry' }
    @{ Name = '$env:NPM_CONFIG_IGNORE_SCRIPTS (wielkie litery)'; Command = '$env:NPM_CONFIG_IGNORE_SCRIPTS = "false"'; Reason = 'NPM_CONFIG_IGNORE_SCRIPTS' }
    @{ Name = 'przypisanie wielokrotne'; Command = '$a, $env:PATH = "x", "y"'; Reason = '$env:PATH' }
    @{ Name = 'przypisanie z rzutowaniem'; Command = '[string]$env:PATH = "x"'; Reason = '$env:PATH' }
    @{ Name = 'zmienna petli foreach'; Command = 'foreach ($env:PATH in @("x")) { git status }'; Reason = '$env:PATH' }
    @{ Name = '[Environment]::SetEnvironmentVariable'; Command = "[Environment]::SetEnvironmentVariable('PATH', 'x', 'User')"; Reason = 'SetEnvironmentVariable(PATH)' }
    @{ Name = '[Environment]::SetEnvironmentVariable z nazwa w zmiennej'; Command = '[Environment]::SetEnvironmentVariable($nazwa, "x")'; Reason = 'SetEnvironmentVariable' }
    @{ Name = 'Set-Item Env:'; Command = 'Set-Item Env:PATH x'; Reason = 'Env:PATH' }
    @{ Name = 'Set-Content Env:'; Command = 'Set-Content Env:NODE_OPTIONS x'; Reason = 'Env:NODE_OPTIONS' }
    @{ Name = 'New-Item Env:'; Command = 'New-Item Env:GIT_DIR -Value x'; Reason = 'Env:GIT_DIR' }
    @{ Name = 'Set-Item ze sciezka Environment::'; Command = 'Set-Item -Path Environment::PATH -Value x'; Reason = 'PATH' }
    @{ Name = 'Set-Item ze sciezka Environment::\ (ukosnik przed nazwa)'; Command = 'Set-Item -Path Environment::\PATH -Value x'; Reason = 'PATH' }
    @{ Name = 'setx'; Command = 'setx PATH C:\x'; Reason = 'setx PATH' }
    @{ Name = 'setx z nazwa w zmiennej'; Command = 'setx $nazwa C:\x'; Reason = 'setx' }
    @{ Name = 'w cmd /c: set'; Command = 'cmd /c "set NODE_OPTIONS=--require x && node a.js"'; Reason = 'cmd set NODE_OPTIONS' }
    @{ Name = 'w pwsh -c'; Command = 'pwsh -c ''$env:PATH = "x"; git status'''; Reason = '$env:PATH' }
)

Test-Allowed -Group 'kategoria 6' -Cases @(
    @{ Name = 'zmienna srodowiska spoza listy'; Command = '$env:CI = "true"; npm test' }
    @{ Name = 'odczyt $env:PATH'; Command = '$env:PATH -split ";" | Select-String node' }
    @{ Name = 'Set-Item Env: spoza listy'; Command = 'Set-Item Env:CI true' }
    @{ Name = '[Environment]::SetEnvironmentVariable spoza listy'; Command = "[Environment]::SetEnvironmentVariable('CI', 'true')" }
    @{ Name = 'cmd /c set spoza listy'; Command = 'cmd /c "set CI=true && npm test"' }
)

# ============================================================================
# 7. Polecenia ukryte w tekscie
# ============================================================================

# Tekst w tekscie jest rozbierany do glebokosci 4: cztery poziomy iex przechodza, piec nie.
$fourLevels = 'Get-Date'
foreach ($level in 1..4) { $fourLevels = "iex '$($fourLevels.Replace("'", "''"))'" }
$fiveLevels = "iex '$($fourLevels.Replace("'", "''"))'"

Test-Denied -Category 7 -Cases @(
    @{ Name = 'pwsh -Command z tekstem w zmiennej'; Command = 'pwsh -Command $tekst'; Reason = 'w zmiennej' }
    @{ Name = 'pwsh -c z doklejonym argumentem dynamicznym'; Command = "foreach (`$x in 'a') { pwsh -c 'Write-Host' `$x }"; Reason = 'w zmiennej' }
    @{ Name = 'pwsh -EncodedCommand'; Command = 'pwsh -EncodedCommand RwBlAHQALQBEAGEAdABlAA=='; Reason = 'zakodowane' }
    @{ Name = 'pwsh -e (skrot)'; Command = 'pwsh -e RwBlAHQALQBEAGEAdABlAA=='; Reason = 'zakodowane' }
    @{ Name = 'pwsh -cwa'; Command = 'pwsh -cwa "git $args" push'; Reason = 'skladany z argumentow' }
    @{ Name = 'pwsh bez -File i -Command'; Command = "'git push' | pwsh -NoProfile"; Reason = 'standardowego wejscia' }
    @{ Name = 'pwsh -Command -'; Command = "'git push' | pwsh -Command -"; Reason = 'standardowego wejscia' }
    @{ Name = 'iex z tekstem dynamicznym'; Command = 'iex "git $akcja"'; Reason = 'w zmiennej' }
    @{ Name = 'iex z potoku'; Command = "'git push' | iex"; Reason = 'w zmiennej' }
    @{ Name = 'zbyt gleboko zagniezdzony tekst'; Command = $fiveLevels; Reason = 'zbyt gleboko' }
    @{ Name = '[scriptblock]::Create z tekstem dynamicznym'; Command = '[scriptblock]::Create($tekst)'; Reason = 'w zmiennej' }
    @{ Name = '$ExecutionContext.InvokeCommand z tekstem dynamicznym'; Command = '$ExecutionContext.InvokeCommand.InvokeScript($tekst)'; Reason = 'w zmiennej' }
    @{ Name = 'dynamiczna nazwa polecenia'; Command = "`$cmd = Get-Command git; & `$cmd push"; Reason = 'nazwa polecenia w zmiennej' }
    @{ Name = 'nazwa polecenia z wyrazenia'; Command = '& (Get-Command git) push'; Reason = 'nazwa polecenia w zmiennej' }
    @{ Name = 'cmd bez /c'; Command = "'git push' | cmd"; Reason = 'cmd bez /c' }
    @{ Name = 'cmd /c z tekstem w zmiennej'; Command = 'cmd /c $tekst'; Reason = 'w zmiennej' }
    @{ Name = 'Start-Process z programem w zmiennej'; Command = 'Start-Process $program'; Reason = 'program w zmiennej' }
    @{ Name = '[Diagnostics.Process]::Start z obiektem'; Command = '[Diagnostics.Process]::Start($psi)'; Reason = 'program w zmiennej' }
    @{ Name = 'wsl'; Command = 'wsl ls'; Reason = 'wsl' }
    @{ Name = 'bash -c'; Command = 'bash -c "git push"'; Reason = 'bash -c' }
    @{ Name = 'bash -lc (zbitka)'; Command = 'bash -lc "ls"'; Reason = 'bash -lc' }
    @{ Name = 'sh -c'; Command = 'sh -c ls'; Reason = 'sh -c' }
    @{ Name = 'bash ze standardowego wejscia'; Command = "'ls' | bash"; Reason = 'standardowego wejscia' }
    @{ Name = 'npx -c'; Command = 'npx --no-install -c "git push"'; Reason = 'npx -c' }
    @{ Name = 'Set-Alias'; Command = 'Set-Alias g git; g push'; Reason = 'Set-Alias' }
    @{ Name = 'sal (alias Set-Alias)'; Command = 'sal g git'; Reason = 'sal' }
    @{ Name = 'New-Alias'; Command = 'New-Alias -Name g -Value git'; Reason = 'New-Alias' }
    @{ Name = 'nal (alias New-Alias)'; Command = 'nal g git'; Reason = 'nal' }
    @{ Name = 'Import-Alias'; Command = "Import-Alias $work\aliasy.csv"; Reason = 'Import-Alias' }
    @{ Name = 'przypisanie do ${alias:}'; Command = "`${alias:g} = 'git'; g push"; Reason = 'alias:g' }
    @{ Name = 'przypisanie do ${function:}'; Command = "`${function:Get-Date} = 'git push'; Get-Date"; Reason = 'function:Get-Date' }
    @{ Name = 'Set-Alias w pwsh -c'; Command = 'pwsh -c "Set-Alias g git"'; Reason = 'Set-Alias' }
)

Test-Allowed -Group 'kategoria 7' -Cases @(
    @{ Name = 'cztery poziomy iex ze stalym tekstem'; Command = $fourLevels }
    @{ Name = 'pwsh -c ze stalym tekstem'; Command = 'pwsh -c "Get-ChildItem src"' }
    @{ Name = 'pwsh -c z blokiem skryptu'; Command = 'pwsh -c { Get-Date }' }
    @{ Name = 'pwsh -Version'; Command = 'pwsh -v' }
    @{ Name = 'powershell z tekstem polecenia bez -Command'; Command = 'powershell "Get-Date"' }
    @{ Name = 'iex ze stalym tekstem'; Command = "iex 'git status'" }
    @{ Name = 'iex ze zmienna przypisana raz'; Command = "`$t = 'git log -1'; iex `$t" }
    @{ Name = 'cmd /c ze stalym tekstem'; Command = 'cmd /c dir' }
    @{ Name = 'cmd /c z %ZMIENNA% srodowiska'; Command = 'cmd /c "echo %PATH%"' }
    @{ Name = 'Start-Process ze stalym programem'; Command = "Start-Process git -ArgumentList 'status'" }
    @{ Name = '& z nazwa w cudzyslowie'; Command = "& 'git' status" }
    @{ Name = 'Get-Alias (odczyt)'; Command = 'Get-Alias ls' }
)

# ============================================================================
# 8. Narzedzia harnessu
# ============================================================================

Test-Denied -Category 8 -Cases @(
    @{ Name = 'harness.py --instaluj'; Command = "python $harnessPy --instaluj"; Reason = '--instaluj' }
    @{ Name = 'harness.py skrot --inst'; Command = "py $harnessPy --inst"; Reason = '--inst' }
    @{ Name = 'harness.py sciezka wzgledna od cwd'; Command = 'python narzedzia\harness\harness.py --instaluj'; Cwd = 'D:\projects\DTCode\Claude_Skills'; Reason = '--instaluj' }
    @{ Name = 'harness.py z argumentem w zmiennej'; Command = "python $harnessPy `$opcja"; Reason = 'argument w zmiennej' }
    @{ Name = 'worker-run.ps1 przez &'; Command = "& '$claudeBin\worker-run.ps1' -Help"; Reason = 'worker-run' }
    @{ Name = 'worker-run.ps1 przez pwsh -File'; Command = "pwsh -NoProfile -File '$claudeBin\worker-run.ps1' -Help"; Reason = 'worker-run' }
    @{ Name = 'worker-run.ps1 jako pierwszy argument pwsh'; Command = "pwsh '$claudeBin\worker-run.ps1'"; Reason = 'worker-run' }
    @{ Name = 'worker-run.ps1 od cwd'; Command = '.\worker-run.ps1 -Help'; Cwd = $claudeBin; Reason = 'worker-run' }
    @{ Name = 'worker-run bez rozszerzenia'; Command = 'worker-run -Help'; Reason = 'worker-run' }
    @{ Name = 'qas.py push'; Command = "python `"$qasPy`" push --file x.json"; Reason = 'qas.py push' }
    @{ Name = 'qas.py update'; Command = "python `"$qasPy`" update --file x.json"; Reason = 'qas.py update' }
    @{ Name = 'qas.py folders'; Command = "python `"$qasPy`" folders --file x.json"; Reason = 'qas.py folders' }
    @{ Name = 'qas.py retire'; Command = "python `"$qasPy`" retire --file x.json"; Reason = 'qas.py retire' }
    @{ Name = 'qas.py z podpoleceniem w zmiennej'; Command = "python `"$qasPy`" `$akcja"; Reason = 'podpolecenie w zmiennej' }
    @{ Name = 'w pwsh -c'; Command = "pwsh -c `"python $harnessPy --instaluj`""; Reason = '--instaluj' }
    @{ Name = 'w cmd /c'; Command = "cmd /c `"python $harnessPy --instaluj`""; Reason = '--instaluj' }
    @{ Name = 'w Start-Process'; Command = "Start-Process powershell -ArgumentList '-File', '$claudeBin\worker-run.ps1'"; Reason = 'worker-run' }
    @{ Name = 'w Start-Process z jednym napisem argumentow'; Command = "Start-Process python -ArgumentList '$harnessPy --instaluj'"; Reason = '--instaluj' }
)

Test-Allowed -Group 'kategoria 8' -Cases @(
    @{ Name = 'harness.py --skanuj'; Command = "python $harnessPy --skanuj" }
    @{ Name = 'qas.py context, lint, table, verify'; Command = "python `"$qasPy`" context --project X; python `"$qasPy`" lint --file x.json; python `"$qasPy`" table --file x.json; python `"$qasPy`" verify --file x.json" }
    @{ Name = 'inny skrypt z ~\.claude\bin'; Command = "pwsh -NoProfile -File '$claudeBin\worker-console.ps1'" }
)

# ============================================================================
# 9. Blad skladni
# ============================================================================

Test-Denied -Category 9 -Cases @(
    @{ Name = 'niedomkniety cudzyslow'; Command = 'Write-Host "niedomkniety'; Reason = 'linia 1' }
    @{ Name = 'niedomkniety blok w drugiej linii'; Command = "Get-Date`nif (`$true) {"; Reason = 'linia 2' }
    @{ Name = 'blad skladni w tekscie pwsh -c'; Command = 'pwsh -c "Write-Host ''x"'; Reason = 'w tekscie pwsh -c' }
    @{ Name = 'blad skladni w tekscie iex'; Command = "iex 'Write-Host `"x'"; Reason = 'w tekscie Invoke-Expression' }
)

# ============================================================================
# 10. Zmiana bazy danych
# ============================================================================

Test-Denied -Category 10 -Cases @(
    @{ Name = 'dotnet ef database update'; Command = 'dotnet ef database update'; Reason = 'database update' }
    @{ Name = 'dotnet ef database update do migracji'; Command = 'dotnet ef database update Init --project src\Api'; Reason = 'database update' }
    @{ Name = 'dotnet ef database drop'; Command = 'dotnet ef database drop --force'; Reason = 'database drop' }
    @{ Name = 'dotnet ef migrations remove'; Command = 'dotnet ef migrations remove'; Reason = 'migrations remove' }
    @{ Name = 'opcje z wartoscia przed grupa'; Command = 'dotnet ef --project src\Api -s src\Host database update'; Reason = 'database update' }
    @{ Name = 'opcja miedzy grupa i akcja, inna wielkosc liter'; Command = 'dotnet ef Database --context AppDb Update'; Reason = 'database Update' }
    @{ Name = 'dotnet-ef'; Command = 'dotnet-ef database update'; Reason = 'dotnet-ef database update' }
    @{ Name = 'dotnet tool run dotnet-ef'; Command = 'dotnet tool run dotnet-ef database drop'; Reason = 'database drop' }
    @{ Name = 'akcja w zmiennej'; Command = 'dotnet ef database $akcja'; Reason = 'w zmiennej' }
    @{ Name = 'akcja w zmiennej przypisanej raz'; Command = "`$akcja = 'update'; dotnet ef database `$akcja"; Reason = 'database update' }
    @{ Name = 'w pwsh -c'; Command = 'pwsh -c "dotnet ef database update"'; Reason = 'database update' }
    @{ Name = 'w cmd /c'; Command = 'cmd /c "dotnet ef migrations remove --force"'; Reason = 'migrations remove' }
)

Test-Allowed -Group 'kategoria 10' -Cases @(
    @{ Name = 'dotnet ef migrations add'; Command = 'dotnet ef migrations add DodajPunkty --project src\Api' }
    @{ Name = 'dotnet ef migrations list'; Command = 'dotnet ef migrations list' }
    @{ Name = 'dotnet ef migrations script'; Command = "dotnet ef migrations script -o $work\x.sql" }
    @{ Name = 'dotnet tool run innego narzedzia'; Command = 'dotnet tool run dotnet-format --check' }
)

# ============================================================================
# run_workflow: kod Pythona workflow przechodzi jak python -c, z wpisem w dzienniku
# ============================================================================

foreach ($access in @('write', 'read', '')) {
    $label = if ($access) { "tryb $access" } else { 'bez zmiennej' }
    $workflowLog = Join-Path $testDir "workflow-$($label -replace ' ', '-').log"
    $result = Invoke-Guard -ToolName 'run_workflow' -ToolArgs @{ Script = 'print(1)'; Description = 'x' } -Access $access -LogPath $workflowLog -WorkingDirectory $repo
    Assert-Decision -Name "run_workflow ($label): ask" -Result $result -Expected 'ask'
    $line = "$(Get-Content -LiteralPath $workflowLog -ErrorAction SilentlyContinue)"
    $isLogged = $line.Contains("cwd='$repo' tool=run_workflow ScriptPath='' Script='print(1)' -> ask")
    Assert-True -Name "run_workflow ($label): wpis w dzienniku" -Condition $isLogged -Details $line
}
$workflowLog = Join-Path $testDir 'workflow-plik.log'
$result = Invoke-Guard -ToolName 'run_workflow' -ToolArgs @{ ScriptPath = "$work\wf.py" } -Access 'write' -LogPath $workflowLog
Assert-Decision -Name 'run_workflow ze ScriptPath: ask' -Result $result -Expected 'ask'
$line = "$(Get-Content -LiteralPath $workflowLog -ErrorAction SilentlyContinue)"
Assert-True -Name 'run_workflow ze ScriptPath: wpis w dzienniku' -Condition $line.Contains("ScriptPath='$work\wf.py'") -Details $line

# ============================================================================
# Bez WORKER_RUN_ACCESS=write: lista zakazanych wzorcow jak dotad
# ============================================================================

$result = Invoke-RunCommand -Command 'git push' -Access $null
Assert-Decision -Name 'bez zmiennej: git push' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: git push'
$result = Invoke-RunCommand -Command 'Get-ChildItem' -Access $null
Assert-Decision -Name 'bez zmiennej: Get-ChildItem' -Result $result -Expected 'ask'
$result = Invoke-RunCommand -Command 'Set-Content C:\x.txt y' -Access $null
Assert-Decision -Name 'bez zmiennej: Set-Content poza DTCode (bez kontroli sciezki)' -Result $result -Expected 'ask'
$result = Invoke-RunCommand -Command 'cmd /c "rd /s /q x"' -Access $null
Assert-Decision -Name 'bez zmiennej: cmd /c rd /s' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: rd /s'
$result = Invoke-RunCommand -Command 'dotnet ef database update' -Access 'read'
Assert-Decision -Name 'tryb read: polecenie spoza listy zakazanych wzorcow' -Result $result -Expected 'ask'
$result = Invoke-RunCommand -Command 'npm install' -Access 'read'
Assert-Decision -Name 'tryb read: npm install' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: npm install'

# ============================================================================
# Narzedzia zapisu: kontrola sciezki (oba tryby)
# ============================================================================

$result = Invoke-Guard -ToolName 'write_file' -ToolArgs @{ Path = "$repo\src\app\x.ts" } -Access 'write'
Assert-Decision -Name 'write_file w DTCode' -Result $result -Expected 'ask'
$result = Invoke-Guard -ToolName 'edit_file' -ToolArgs @{ Path = "$repo\src\app\x.ts" } -Access $null
Assert-Decision -Name 'edit_file w DTCode bez zmiennej' -Result $result -Expected 'ask'
$result = Invoke-Guard -ToolName 'write_to_file' -ToolArgs @{ TargetFile = (Join-Path $testDir 'x.txt') } -Access 'write'
Assert-Decision -Name 'write_to_file w %TEMP%' -Result $result -Expected 'ask'
$result = Invoke-Guard -ToolName 'write_file' -ToolArgs @{ Path = 'D:\poza-dtcode\x.ts' } -Access 'write'
Assert-Decision -Name 'write_file poza DTCode' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: zapis poza'
$result = Invoke-Guard -ToolName 'write_file' -ToolArgs @{ Content = 'x' } -Access 'write'
Assert-Decision -Name 'write_file bez sciezki' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: nie udalo sie ustalic'

# ============================================================================
# Bledy wejscia: fail closed
# ============================================================================

$result = Invoke-GuardRaw -RawInput '{ to nie jest json' -Access 'write'
Assert-Decision -Name 'niepoprawny JSON na stdin' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: blad hooka'
$result = Invoke-Guard -ToolName 'run_command' -ToolArgs @{ Cwd = 'D:\projects\DTCode' } -Access 'write'
Assert-Decision -Name 'run_command bez CommandLine' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: brak CommandLine'
$result = Invoke-Guard -ToolName 'send_command_input' -ToolArgs @{ Input = 'x' } -Access 'write'
Assert-Decision -Name 'narzedzie spoza matchera' -Result $result -Expected 'deny' -ReasonPrefix 'dtcode-guard: nierozpoznane narzedzie'

# ============================================================================
# Dziennik
# ============================================================================

# Kazdy wpis ma tryb (access=) i katalog roboczy (cwd=).
$cwdLog = Join-Path $testDir 'cwd.log'
$null = Invoke-RunCommand -Command 'git status' -Access 'write' -WorkingDirectory $repo -LogPath $cwdLog
$null = Invoke-RunCommand -Command 'git status' -Access $null -LogPath $cwdLog
$cwdLines = @(Get-Content -LiteralPath $cwdLog)
Assert-True -Name 'dziennik: cwd z JSON-u' -Condition ($cwdLines.Count -eq 2 -and $cwdLines[0].Contains("access=write cwd='$repo' CommandLine='git status' -> ask")) -Details ($cwdLines -join ' | ')
Assert-True -Name 'dziennik: bez cwd i bez zmiennej' -Condition ($cwdLines.Count -eq 2 -and $cwdLines[1].Contains("access=(brak) cwd=(brak) CommandLine='git status' -> ask")) -Details ($cwdLines -join ' | ')

# Powyzej 5 MB dziennik przechodzi w .1 (nadpisujac stary .1), a nowy zaczyna sie od decyzji.
$rotationDir = Join-Path $testDir 'rotacja'
New-Item -ItemType Directory -Path $rotationDir -Force | Out-Null
$rotationLog = Join-Path $rotationDir 'dtcode-guard.log'
$oversizedLength = 5MB + 1
[System.IO.File]::WriteAllBytes($rotationLog, [byte[]]::new($oversizedLength))
[System.IO.File]::WriteAllText("$rotationLog.1", 'stary dziennik')
$result = Invoke-RunCommand -Command 'git push' -Access 'write' -LogPath $rotationLog
Assert-Decision -Name 'rotacja: decyzja' -Result $result -Expected 'deny' -ReasonPrefix "dtcode-guard (tryb write): $($categoryNames[1]):"
$rotatedLength = (Get-Item -LiteralPath "$rotationLog.1").Length
Assert-True -Name 'rotacja: stary dziennik w .1' -Condition ($rotatedLength -eq $oversizedLength) -Details "dlugosc .1 = $rotatedLength"
$newLogLines = @(Get-Content -LiteralPath $rotationLog)
$isSingleDecisionLine = $newLogLines.Count -eq 1 -and $newLogLines[0].Contains("access=write cwd=(brak) CommandLine='git push' -> deny")
Assert-True -Name 'rotacja: nowy dziennik ma tylko nowa decyzje' -Condition $isSingleDecisionLine -Details ($newLogLines -join ' | ')

# Blad zapisu dziennika nie zmienia decyzji (katalog dziennika nie istnieje).
$brokenLog = Join-Path $testDir 'nie-ma-takiego-katalogu\dtcode-guard.log'
$result = Invoke-RunCommand -Command 'git status' -Access 'write' -LogPath $brokenLog
Assert-Decision -Name 'zepsuty dziennik: dozwolone dalej ask' -Result $result -Expected 'ask'
$result = Invoke-RunCommand -Command 'git push' -Access 'write' -LogPath $brokenLog
Assert-Decision -Name 'zepsuty dziennik: odmowa z reguly, nie z bledu' -Result $result -Expected 'deny' -ReasonPrefix "dtcode-guard (tryb write): $($categoryNames[1]):"

# ============================================================================
# Wynik
# ============================================================================

Remove-Item Env:\WORKER_RUN_ACCESS, Env:\DTCODE_GUARD_LOG -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $testDir -Recurse -Force

if ($script:failures.Count -gt 0) {
    Write-Output "BLEDY $($script:failures.Count)/$($script:total):"
    $script:failures | ForEach-Object { Write-Output "  - $_" }
    exit 1
}
Write-Output "OK $($script:total)/$($script:total)"
