using namespace System.Management.Automation.Language

# dtcode-guard - hook PreToolUse dla agy (Antigravity CLI). Matchery w hooks.json
# wskazuja na TEN SAM skrypt:
#   1. "run_command|run_workflow" - ocenia CommandLine polecenia powloki; skrypt
#      workflow (kod Pythona) tylko trafia do dziennika i dostaje "ask".
#   2. narzedzia zapisu plikow ("write_file|edit_file" od agy 1.4.x, plus stare
#      "write_to_file|replace_file_content|multi_replace_file_content|sed_file|
#      notebook_edit") - ocenia sciezke docelowa, poza D:\projects\DTCode
#      i %TEMP% -> deny.
#
# Kontrakt (docs/hooks.md): stdin = JSON {"toolCall":{"name":"...","args":{...}},
# "cwd":"...", ...}, stdout = JSON {"decision":"allow|deny|ask|force_ask","reason":"..."}.
# "cwd" to katalog roboczy agenta, w ktorym agy uruchamia polecenia. Uruchamiane
# przez agy jako `cmd /c pwsh -NoProfile -NonInteractive -File dtcode-guard.ps1`.
# "deny" wygrywa z --dangerously-skip-permissions; "ask" w trybie zapisu przechodzi
# (flaga zatwierdza), a w trybie odczytu bez okna konczy sie auto-odmowa.
#
# Dwa tryby oceny run_command (zmienna WORKER_RUN_ACCESS ustawia worker-run.ps1
# tylko procesowi agy, ktory sam uruchamia):
#   - "write" (headless worker z zapisem): DOKLADNE ZAKAZY. Polecenie jest
#     parsowane parserem PowerShella, a kazdy element drzewa skladni (takze w
#     blokach, petlach, potokach i w tekscie pwsh -Command albo iex) przechodzi
#     przez kategorie z tabel ponizej. Pierwsza pasujaca kategoria daje deny z
#     powodem i podpowiedzia, co zrobic zamiast; reszta dostaje "ask".
#   - brak zmiennej albo inna wartosc (interaktywny agy, tryb read): LISTA
#     ZAKAZANYCH wzorcow tekstowych -> deny, reszta "ask".
# Straznik chroni przed pomylka modelu, nie przed celowym atakiem: kod wewnatrz
# skryptu Pythona/Node albo podany wprost (python -c, node -e) przechodzi.
#
# Zasada "fail closed": kazdy blad oceny (JSON, brak pola, wyjatek, blad skladni
# polecenia, brak sciezki w narzedziu zapisu) konczy sie deny. Sam agy przy bledzie
# hooka (kod wyjscia, przekroczony czas, zly JSON) PRZEPUSZCZA wywolanie, wiec
# skrypt zawsze wypisuje decyzje i musi konczyc sie w ulamku sekundy. Dziennik
# jest zapisywany dopiero po wypisaniu decyzji i jego blad niczego nie zmienia.
#
# Wszystkie napisy wysylane do agy sa ASCII: polskie znaki w zlej stronie
# kodowej wywracaly agy bledem protobuf/UTF-8.

$ErrorActionPreference = 'Stop'

# ============================================================================
# Tryb write: kategorie odmowy. Polecenie, ktore nie trafia w zadna, dostaje ask.
# ============================================================================

$categoryNames = @{
    1 = 'git zmieniajacy stan'
    2 = 'instalacja zaleznosci'
    3 = 'przepisanie calego repozytorium'
    4 = 'rekursywne usuwanie'
    5 = 'zapis poza D:\projects\DTCode i %TEMP%'
    6 = 'podmiana uruchamianego programu'
    7 = 'polecenie ukryte w tekscie'
    8 = 'narzedzie harnessu'
    9 = 'blad skladni'
    10 = 'zmiana bazy danych'
}

# Co worker moze zrobic zamiast - dopisywane do kazdego powodu odmowy.
$categoryHints = @{
    1 = 'dozwolony tylko odczyt: git status, diff, log, show, blame, ls-files, rev-parse, grep, branch (lista); zmiany w repozytorium robi architekt'
    2 = 'zaleznosci zmienia architekt; uruchamiaj narzedzia juz zainstalowane (npx --no-install <narzedzie> albo npx <narzedzie> z node_modules\.bin)'
    3 = 'formatuj i poprawiaj jawnie wymienione pliki (np. npx --no-install prettier --write src/a.ts); budowanie uruchamia architekt'
    4 = 'usuwaj pojedyncze pliki bez -Recurse; katalogi sprzata architekt'
    5 = 'zapisuj pod D:\projects\DTCode albo %TEMP%, sciezka doslowna albo w zmiennej przypisanej raz stalym napisem; zmienna wolno dac tylko jako nazwe pliku na koncu ("$katalog\$nazwa")'
    6 = 'nie zmieniaj tej zmiennej srodowiska; uruchom program pelna sciezka'
    7 = 'uruchom polecenie bezposrednio albo podaj jego tekst jako staly napis'
    8 = 'instalacje harnessu, innych workerow i publikacje w QA Sphere uruchamia architekt'
    9 = 'popraw skladnie polecenia PowerShella'
    10 = 'migracje na bazie stosuje i wycofuje architekt; dotnet ef migrations add (nowe pliki w repozytorium) wolno'
}

# --- 1. Git zmieniajacy stan -----------------------------------------------------
# Wolno tylko podpolecenia do odczytu. Przed podpoleceniem tylko -C <sciezka> i
# flagi z listy: -c, --git-dir, --work-tree, --exec-path zmieniaja konfiguracje
# albo uruchamiaja programy. Kazdy argument musi byc znany przed uruchomieniem:
# staly napis albo zmienna przypisana raz stalym napisem (jak sciezki zapisu).
$gitReadSubcommands = @('status', 'diff', 'log', 'show', 'blame', 'ls-files', 'rev-parse', 'grep')
# --no-optional-locks: git status nie odswieza wtedy indeksu (zalecane dla procesow w tle).
$gitAllowedGlobalFlags = @('--no-pager', '--no-optional-locks')
# git branch tylko wypisuje galezie, gdy ma wylacznie te flagi i zadnej nazwy.
$gitBranchListFlags = @('--show-current', '-a', '-r', '--list', '-v')
# Opcje, ktore zapisuja plik (--output) albo uruchamiaja program (--ext-diff,
# --open-files-in-pager i jego krotka forma -O w git grep).
$gitForbiddenLongOptions = @('--output', '--ext-diff', '--open-files-in-pager')

# --- 2. Instalacja i zmiana zaleznosci --------------------------------------------
# Podpolecenia menedzerow pakietow razem z aliasami, ktore te programy przyjmuja.
$dependencySubcommands = @{
    'npm'  = @('install', 'i', 'in', 'ins', 'inst', 'insta', 'instal', 'isnt', 'isnta', 'isntal', 'isntall', 'add',
               'ci', 'clean-install', 'ic', 'install-clean', 'isntall-clean', 'install-test', 'it',
               'install-ci-test', 'cit', 'uninstall', 'un', 'unlink', 'remove', 'rm', 'r',
               'update', 'up', 'upgrade', 'udpate', 'publish', 'link', 'ln', 'dedupe', 'ddp', 'prune')
    'yarn' = @('add', 'remove', 'install', 'up', 'upgrade', 'upgrade-interactive', 'dlx', 'link', 'unlink', 'publish')
    'pnpm' = @('add', 'remove', 'rm', 'uninstall', 'un', 'install', 'i', 'update', 'up', 'upgrade', 'dlx',
               'link', 'ln', 'unlink', 'prune', 'publish')
    'pip'  = @('install', 'uninstall')
    'ng'   = @('add', 'update')
}
# dotnet: podpolecenie i slowo, ktore po nim wystepuje (dotnet add <projekt> package <nazwa>).
$dotnetDependencyCommands = @{
    'add'      = @('package')
    'remove'   = @('package')
    'package'  = @('add', 'remove', 'update')
    'tool'     = @('install', 'update', 'uninstall', 'restore')
    'workload' = @('install', 'update', 'restore', 'repair', 'uninstall')
}
# Programy, ktore w calosci sluza do instalowania oprogramowania.
$installerPrograms = @('winget', 'choco')
# npx bez --no-install przed nazwa pakietu sam pobiera brakujacy pakiet, a te
# opcje pobieraja go wprost. npm exec i npm x to npx.
$npxInstallingOptions = @('-y', '--yes', '-p', '--package')
$npmExecSubcommands = @('exec', 'x')
# Jedyny argument npx albo yarn, po ktorym program tylko wypisuje wersje albo pomoc.
$informationFlags = @('--version', '-v', '--help', '-h')
# Opcje z wartoscia, ktore moga stac przed podpoleceniem npm albo nazwa pakietu npx.
$npmOptionsWithValue = @('--prefix', '-C', '--workspace', '-w', '--userconfig', '--registry', '--loglevel', '--cache')

# --- 3. Przepisanie calego repozytorium -------------------------------------------
$npmRunSubcommands = @('run', 'run-script', 'rum', 'urn')
$npmScriptsRewritingRepository = @('build', 'format', 'lint:fix')
# ng build (alias b) buduje tylko architekt; ng lint --fix poprawia caly projekt.
$ngBuildSubcommands = @('build', 'b')
# Formatery: flagi zapisu w miejscu i opcje z wartoscia (wartosc nie jest plikiem
# docelowym). Zapis wolno tylko dla jawnie wymienionych plikow; prettier laczy
# krotkie flagi w zbitki (-cw), wiec -w szukamy tez w zbitce.
$fileFormatters = @{
    'prettier'  = @{
        WriteFlags       = @('--write', '-w')
        WriteShortLetter = 'w'
        OptionsWithValue = @('--config', '--ignore-path', '--log-level', '--loglevel', '--parser', '--plugin', '--cache-location', '--cache-strategy')
    }
    'eslint'    = @{
        WriteFlags       = @('--fix')
        OptionsWithValue = @('-c', '--config', '-f', '--format', '-o', '--output-file', '--max-warnings', '--ext', '--rule', '--ignore-pattern', '--ignore-path', '--cache-location', '--fix-type', '--parser', '--plugin', '--rulesdir')
    }
    'stylelint' = @{
        WriteFlags       = @('--fix')
        OptionsWithValue = @('-c', '--config', '-f', '--formatter', '-o', '--output-file', '--ignore-path', '-i', '--custom-syntax', '--max-warnings', '--cache-location', '--config-basedir')
    }
}
# Znaki wzorca: cel z nimi to wiele plikow naraz.
$globPattern = '[*?\[\]{}!]'

# --- 4. Rekursywne usuwanie ---------------------------------------------------------
# Remove-Item (i kazdy alias, patrz $aliasesByCmdlet) z -Recurse w dowolnym skrocie;
# rm -rf i /s z przyzwyczajen do bash i cmd tez. W tekscie cmd /c: rd, rmdir,
# del, erase z /s. Programy, ktore zawsze usuwaja cale drzewo:
$recursiveDeletePrograms = @('rimraf')
$cmdDeleteCommands = @('rd', 'rmdir', 'del', 'erase')
# robocopy: /MIR i /PURGE usuwaja z celu pliki i katalogi, ktorych nie ma w
# zrodle, a /MOV i /MOVE usuwaja zrodlo po skopiowaniu. Cel i plik dziennika
# (/LOG:plik) sprawdza kategoria 5.
$robocopyDeletingSwitches = @('/mir', '/purge', '/mov', '/move')

# --- 5. Zapis poza D:\projects\DTCode i %TEMP% ------------------------------------
# D:\projects\DTCode obejmuje wszystkie repo DTCode - spojne z jedynym wpisem
# odczytu w settings.json. %TEMP%/%TMP% obejmuja scratchpad sesji Claude Code.
$allowedWriteRoots = @('D:\projects\DTCode', $env:TEMP, $env:TMP) |
    Where-Object { $_ } |
    ForEach-Object { try { [System.IO.Path]::GetFullPath($_) } catch { $null } } |
    Where-Object { $_ } |
    Select-Object -Unique

# Zmienna czesc sciezki zapisu (nazwa pliku w petli: "$katalog\$nazwa") zastepuje w
# wartosci ten znak. Get-WritePathDenyReason dopuszcza go tylko po ostatnim
# separatorze, a katalog przed nim sprawdza jak kazda inna sciezke.
$dynamicNameMarker = [string][char]0xE000
# Programy, ktorych argumenty sa miejscem zapisu (curl -o, cel robocopy): ich
# argumenty zachowuja znacznik zmiennej nazwy pliku.
$programsWithOutputPaths = @('curl', 'robocopy', 'xcopy', 'tar', 'expand')

# Cmdlety zapisu i parametry z miejscem zapisu (Targets). Parametry wiaze
# StaticParameterBinder PowerShella - tak samo jak powloka (skroty nazw, aliasy,
# pozycje). WhenMissing mowi, co znaczy brak tych parametrow: 'cwd' - zapis w
# katalogu roboczym, 'none' - brak zapisu do pliku, 'deny' - sciezka przychodzi
# z potoku i nie da sie jej sprawdzic. Sources sprawdzamy, gdy sa podane wprost
# (przeniesienie usuwa zrodlo).
$writeCmdlets = @{
    'set-content'       = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'add-content'       = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'clear-content'     = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'out-file'          = @{ Targets = @('FilePath', 'LiteralPath'); WhenMissing = 'deny' }
    'new-item'          = @{ Targets = @('Path'); WhenMissing = 'cwd' }
    'copy-item'         = @{ Targets = @('Destination'); WhenMissing = 'cwd' }
    'move-item'         = @{ Targets = @('Destination'); WhenMissing = 'cwd'; Sources = @('Path', 'LiteralPath') }
    'rename-item'       = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'remove-item'       = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'set-item'          = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'clear-item'        = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'tee-object'        = @{ Targets = @('FilePath', 'LiteralPath'); WhenMissing = 'none' }
    'export-csv'        = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'export-clixml'     = @{ Targets = @('Path', 'LiteralPath'); WhenMissing = 'deny' }
    'expand-archive'    = @{ Targets = @('DestinationPath'); WhenMissing = 'cwd' }
    'compress-archive'  = @{ Targets = @('DestinationPath'); WhenMissing = 'deny' }
    'invoke-webrequest' = @{ Targets = @('OutFile'); WhenMissing = 'none' }
    'invoke-restmethod' = @{ Targets = @('OutFile'); WhenMissing = 'none' }
}

# Cmdlet spoza tabeli, ktorego czasownik zmienia stan (Set-ItemProperty,
# Start-Transcript...), zapisuje tam, gdzie wskazuja jego parametry sciezki.
# Argumentu pozycyjnego nie zgadujemy. Set-Location i Push-Location tylko
# zmieniaja katalog, wiec ich tu nie ma.
$writeVerbs = @('set', 'new', 'add', 'remove', 'move', 'copy', 'rename', 'out', 'export', 'expand', 'compress', 'clear')
$writeVerbRule = @{ Targets = @('Path', 'LiteralPath', 'FilePath', 'Destination', 'DestinationPath', 'OutFile', 'Target', 'OutputDirectory'); WhenMissing = 'none' }
# New-Item -ItemType z tych wartosci tworzy dowiazanie (SymLink to skrot providera).
$linkItemTypes = @('SymbolicLink', 'SymLink', 'Junction', 'HardLink')
# Typy .NET, ktorych konstruktor otwiera plik do zapisu pierwszym argumentem.
$writingConstructorTypes = @('IO.StreamWriter', 'IO.FileStream')

# Metody statyczne, ktore zapisuja: wzorzec nazwy -> numery argumentow ze
# sciezka. Write* i Append* to cale rodziny (takze wersje *Async).
$staticWriteMethods = @{
    'System.IO.File'         = [ordered]@{ 'Write*' = @(0); 'Append*' = @(0); 'Create*' = @(0); 'Open' = @(0); 'OpenWrite' = @(0); 'Delete' = @(0); 'Copy' = @(1); 'Move' = @(0, 1); 'Replace' = @(0, 1, 2) }
    'System.IO.Directory'    = [ordered]@{ 'CreateDirectory' = @(0); 'Delete' = @(0); 'Move' = @(0, 1) }
    'System.IO.StreamWriter' = [ordered]@{ 'new' = @(0) }
    'System.IO.FileStream'   = [ordered]@{ 'new' = @(0) }
}

# curl: opcje, ktore zapisuja plik. Krotkie opcje laczy w zbitki (-sSLo plik);
# litera z wartoscia bierze reszte zbitki albo nastepny argument.
$curlOutputLongOptions = @('--output', '--output-dir', '--dump-header', '--cookie-jar')
$curlOutputShortLetters = 'oDc'
$curlRemoteNameOptions = @('-O', '--remote-name', '--remote-name-all')
$curlShortLettersWithValue = 'AbcCdDeEFHKmoPQrtTuUwxXyYz'

# --- 6. Podmiana uruchamianego programu ---------------------------------------------
# Zmienne srodowiska, ktore zmieniaja uruchamiany program albo jego konfiguracje
# (git, node, python, npm, wyszukiwanie polecen). Odczyt wolno.
$protectedEnvironmentVariables = @('PATH', 'PATHEXT', 'PSModulePath', 'COMSPEC', 'NODE_OPTIONS', 'NODE_PATH')
$protectedEnvironmentVariablePrefixes = @('GIT_', 'PYTHON', 'npm_config_')

# --- 7. Polecenia ukryte w tekscie --------------------------------------------------
# Staly tekst dla PowerShella (pwsh -Command, iex, [scriptblock]::Create) jest
# rozbierany i sprawdzany tymi samymi regulami, tekst dla cmd /c - slowo po slowie;
# tekst dynamiczny i -EncodedCommand -> deny.
$powerShellPrograms = @('pwsh', 'powershell')
# Parametry pwsh i powershell: pwsh przyjmuje kazdy przedrostek nazwy nie krotszy
# niz MinLength oraz aliasy. Pierwszy pasujacy wiersz wygrywa; nieznany parametr
# to przelacznik bez wartosci (-NoProfile, -NonInteractive, -NoLogo...).
$powerShellParameters = @(
    @{ Name = 'commandwithargs'; Aliases = @('cwa'); MinLength = 8; Kind = 'CommandWithArgs' }
    @{ Name = 'command'; Aliases = @('c'); MinLength = 1; Kind = 'Command' }
    @{ Name = 'executionpolicy'; Aliases = @('ep', 'ex'); MinLength = 2; Kind = 'Value' }
    @{ Name = 'encodedcommand'; Aliases = @('e', 'ec'); MinLength = 1; Kind = 'EncodedCommand' }
    @{ Name = 'file'; Aliases = @('f'); MinLength = 1; Kind = 'File' }
    @{ Name = 'inputformat'; Aliases = @('inp', 'if'); MinLength = 3; Kind = 'Value' }
    @{ Name = 'outputformat'; Aliases = @('o', 'of'); MinLength = 1; Kind = 'Value' }
    @{ Name = 'windowstyle'; Aliases = @('w'); MinLength = 1; Kind = 'Value' }
    @{ Name = 'workingdirectory'; Aliases = @('wd', 'wo'); MinLength = 2; Kind = 'WorkingDirectory' }
    @{ Name = 'configurationname'; Aliases = @('config'); MinLength = 7; Kind = 'Value' }
    @{ Name = 'configurationfile'; Aliases = @(); MinLength = 14; Kind = 'Value' }
    @{ Name = 'custompipename'; Aliases = @(); MinLength = 2; Kind = 'Value' }
    @{ Name = 'settingsfile'; Aliases = @('settings'); MinLength = 8; Kind = 'Value' }
    @{ Name = 'psconsolefile'; Aliases = @(); MinLength = 2; Kind = 'Value' }
    @{ Name = 'version'; Aliases = @('v'); MinLength = 1; Kind = 'Information' }
    @{ Name = 'help'; Aliases = @('h', '?'); MinLength = 1; Kind = 'Information' }
)
# bash i sh: -c (takze w zbitce, np. -lc) i polecenia ze standardowego wejscia
# -> deny; plik skryptu przechodzi jak python plik.py. wsl zawsze -> deny.
$unixShellPrograms = @('bash', 'sh')
$alwaysDeniedShells = @('wsl')
# Metody, ktore wykonuja kod z napisu (obok [scriptblock]::Create).
$codeFromTextMethods = @('InvokeScript', 'NewScriptBlock', 'ExpandString', 'AddScript')
# Alias podstawia pod krotka nazwe inny program (Set-Alias g git; g push), wiec
# straznik nie widzi, co zostanie uruchomione.
$aliasDefiningCmdlets = @('set-alias', 'new-alias', 'import-alias')
# Tekst w tekscie (pwsh -Command "iex '...'") sprawdzamy do tej glebokosci.
$maxNestingDepth = 4

# --- 8. Narzedzia harnessu ------------------------------------------------------------
# harness.py --instaluj nadpisuje ~/.claude i ~/.gemini (w tym tego straznika),
# worker-run.ps1 uruchamia innych workerow, a te podpolecenia qas.py tworza,
# zmieniaja albo wycofuja dane w QA Sphere (publikacje robi architekt).
$workerLauncherScript = 'worker-run'
$harnessScript = 'harness.py'
$harnessInstallOption = '--instaluj'
$qaSphereScript = 'qas.py'
$qaSphereWriteSubcommands = @('folders', 'push', 'update', 'retire')

# --- 10. Zmiana bazy danych ----------------------------------------------------------
# dotnet ef <grupa> <akcja> (takze dotnet-ef i dotnet tool run dotnet-ef), ktore
# zmieniaja baze. migrations add, list i script tylko tworza albo czytaja pliki.
$databaseChangingEfCommands = @{
    'database'   = @('drop', 'update')
    'migrations' = @('remove')
}
# Opcje dotnet ef z wartoscia, ktore moga stac przed grupa i akcja.
$efOptionsWithValue = @('-p', '--project', '-s', '--startup-project', '-c', '--context', '--framework',
                        '--configuration', '--runtime', '--msbuildprojectextensionspath', '--connection')

# --- Aliasy cmdletow, ktore maja reguly ----------------------------------------------
# Aliasy z pwsh 7. Nazwa spoza tabeli zostaje soba: sc to w pwsh 7 program sc.exe,
# a curl to curl.exe. mkdir i md to funkcja wywolujaca New-Item -ItemType Directory.
$aliasesByCmdlet = @{
    'Remove-Item'       = @('rm', 'ri', 'del', 'erase', 'rd', 'rmdir')
    'Add-Content'       = @('ac')
    'Clear-Content'     = @('clc')
    'New-Item'          = @('ni', 'mkdir', 'md')
    'Copy-Item'         = @('cp', 'copy', 'cpi')
    'Move-Item'         = @('mv', 'move', 'mi')
    'Rename-Item'       = @('ren', 'rni')
    'Set-Item'          = @('si')
    'Clear-Item'        = @('cli')
    'Tee-Object'        = @('tee')
    'Export-Csv'        = @('epcsv')
    'Invoke-WebRequest' = @('iwr')
    'Invoke-RestMethod' = @('irm')
    'Invoke-Expression' = @('iex')
    'Set-Alias'         = @('sal')
    'New-Alias'         = @('nal')
    'Import-Alias'      = @('ipal')
    'Start-Process'     = @('saps', 'start')
    'Set-Location'      = @('cd', 'chdir', 'sl')
    'Push-Location'     = @('pushd')
    'Pop-Location'      = @('popd')
}
# Po tych cmdletach katalog roboczy z JSON-u hooka nie musi juz obowiazywac.
$locationCmdlets = @('set-location', 'push-location', 'pop-location')

$cmdletByAlias = @{}
foreach ($cmdlet in $aliasesByCmdlet.Keys) {
    $cmdletByAlias[$cmdlet.ToLowerInvariant()] = $cmdlet.ToLowerInvariant()
    foreach ($alias in $aliasesByCmdlet[$cmdlet]) { $cmdletByAlias[$alias] = $cmdlet.ToLowerInvariant() }
}

# ============================================================================
# Tryb write: wspolne narzedzia
# ============================================================================

function Format-Denial {
    param([int]$Category, [string]$Detail)
    return "$($categoryNames[$Category]): $Detail - $($categoryHints[$Category])"
}

# Krotki opis elementu do powodu odmowy: jedna linia, najwyzej 80 znakow.
function Format-Element {
    param([Ast]$Node)
    $text = $Node.Extent.Text -replace '\s+', ' '
    if ($text.Length -gt 80) { $text = $text.Substring(0, 77) + '...' }
    return "'$text'"
}

# Nazwa polecenia bez sciezki, rozszerzenia .exe/.cmd/.bat i malymi literami,
# alias zamieniony na cmdlet, python3.12 i pip3 na python i pip. Aliasu nie
# rozwijamy, gdy nazwa miala sciezke albo rozszerzenie (del.exe to nie
# Remove-Item) ani dla programu uruchamianego poza PowerShellem (-AsProgram:
# cmd /c, Start-Process), bo tam rm to rm.exe.
function Get-NormalizedCommandName {
    param([string]$Name, [switch]$AsProgram)
    $leaf = [System.IO.Path]::GetFileName($Name).ToLowerInvariant()
    $isPlainName = $leaf -eq $Name.ToLowerInvariant() -and $leaf -notmatch '\.(exe|cmd|bat|com)$'
    $leaf = $leaf -replace '\.(exe|cmd|bat|com)$', ''
    if ($isPlainName -and -not $AsProgram -and $cmdletByAlias.ContainsKey($leaf)) { return $cmdletByAlias[$leaf] }
    return $leaf -replace '^(python|pip)[\d.]*$', '$1'
}

function Test-ProtectedEnvironmentName {
    param([string]$Name)
    if ($Name -in $protectedEnvironmentVariables) { return $true }
    foreach ($prefix in $protectedEnvironmentVariablePrefixes) {
        if ($Name.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    return $false
}

# Klucz zmiennej bez zasiegu ($script:x -> x); zmienne srodowiska z przedrostkiem env:.
function Get-VariableKey {
    param([VariableExpressionAst]$VariableAst)
    $name = $VariableAst.VariablePath.UserPath.Split(':')[-1].ToLowerInvariant()
    if ($VariableAst.VariablePath.DriveName -eq 'env') { return "env:$name" }
    return $name
}

# Podzial linii polecen jak w Windows: biale znaki rozdzielaja slowa, cudzyslowy
# je grupuja i znikaja. %ZMIENNE% rozwijamy jak cmd; slowo z nierozwinietym % to
# wartosc dynamiczna ($null).
function Split-CommandLine {
    param([string]$Text)
    $words = [System.Collections.Generic.List[object]]::new()
    $current = [System.Text.StringBuilder]::new()
    $inQuotes = $false
    $hasWord = $false
    foreach ($char in $Text.ToCharArray()) {
        if ($char -eq '"') { $inQuotes = -not $inQuotes; $hasWord = $true; continue }
        if (-not $inQuotes -and [char]::IsWhiteSpace($char)) {
            if ($hasWord) { $words.Add($current.ToString()); [void]$current.Clear(); $hasWord = $false }
            continue
        }
        [void]$current.Append($char)
        $hasWord = $true
    }
    if ($hasWord) { $words.Add($current.ToString()) }
    for ($index = 0; $index -lt $words.Count; $index++) {
        $expanded = [Environment]::ExpandEnvironmentVariables($words[$index])
        $words[$index] = if ($expanded.Contains('%')) { $null } else { $expanded }
    }
    return , $words.ToArray()
}

# Indeks pierwszego argumentu, ktory nie jest opcja ani wartoscia opcji z listy,
# albo -1. Argument dynamiczny ($null) liczy sie jako pozycyjny.
function Find-PositionalArgument {
    param([object[]]$Arguments, [int]$Start = 0, [string[]]$OptionsWithValue = @())
    for ($index = $Start; $index -lt $Arguments.Count; $index++) {
        $argument = $Arguments[$index]
        if ($null -eq $argument -or -not $argument.StartsWith('-')) { return $index }
        if ($argument -eq '--') { return $(if ($index + 1 -lt $Arguments.Count) { $index + 1 } else { -1 }) }
        if ($argument -cin $OptionsWithValue) { $index += 1 }
    }
    return -1
}

# Argumenty za indeksem. Wycinek tablicy, nie Select-Object: Select-Object gubi
# $null, czyli wlasnie argumenty dynamiczne, ktore reguly maja zobaczyc.
function Get-ArgumentsAfter {
    param([object[]]$Arguments, [int]$Index)
    if ($Index -lt 0 -or $Index + 1 -ge $Arguments.Count) { return , @() }
    return , $Arguments[($Index + 1)..($Arguments.Count - 1)]
}

# ============================================================================
# Tryb write: wartosci stale i sciezki
# ============================================================================

# Zmienne przypisane DOKLADNIE RAZ stalym napisem (takze Join-Path ze stalych i
# interpolacja "$dir\plik") na najwyzszym poziomie polecenia. Kazde inne
# przypisanie (w petli, bloku, funkcji, foreach, parametr) robi z niej zmienna
# dynamiczna. Wartosci wolno uzyc dopiero po przypisaniu. Wyjatek: zmienna
# przypisana raz gdziekolwiek (takze w petli) do sciezki ze stalym katalogiem i
# zmienna nazwa pliku ($out = Join-Path $dir $n) - jej wartosc widza tylko
# sciezki zapisu, gdzie Get-WritePathDenyReason sprawdza katalog.
function Get-ConstantVariables {
    param([ScriptBlockAst]$Ast, [hashtable]$Context)
    $assignmentCounts = @{}
    $assignedVariables = foreach ($node in $Ast.FindAll({ $args[0] -is [AssignmentStatementAst] -or $args[0] -is [ForEachStatementAst] -or $args[0] -is [ParameterAst] }, $true)) {
        if ($node -is [AssignmentStatementAst]) { $node.Left.FindAll({ $args[0] -is [VariableExpressionAst] }, $true) }
        elseif ($node -is [ForEachStatementAst]) { $node.Variable }
        else { $node.Name }
    }
    foreach ($variable in $assignedVariables) {
        $key = Get-VariableKey -VariableAst $variable
        $assignmentCounts[$key] = 1 + [int]$assignmentCounts[$key]
    }
    $constants = @{}
    $Context.Constants = $constants
    $Context.AssignedVariables = $assignmentCounts
    if (-not $Ast.EndBlock) { return }
    foreach ($statement in $Ast.EndBlock.Statements) {
        if ($statement -isnot [AssignmentStatementAst] -or $statement.Operator -ne [TokenKind]::Equals) { continue }
        $left = $statement.Left
        if ($left -is [ConvertExpressionAst]) { $left = $left.Child }
        if ($left -isnot [VariableExpressionAst]) { continue }
        $key = Get-VariableKey -VariableAst $left
        if ($assignmentCounts[$key] -ne 1) { continue }
        $value = Get-StaticValue -Expression $statement.Right -Context $Context
        if ($null -ne $value) { $constants[$key] = @{ Value = $value; EndOffset = $statement.Extent.EndOffset } }
    }
    $allAssignments = $Ast.FindAll({ $args[0] -is [AssignmentStatementAst] }, $true) | Sort-Object { $_.Extent.StartOffset }
    foreach ($statement in $allAssignments) {
        if ($statement.Operator -ne [TokenKind]::Equals) { continue }
        $left = $statement.Left
        if ($left -is [ConvertExpressionAst]) { $left = $left.Child }
        if ($left -isnot [VariableExpressionAst]) { continue }
        $key = Get-VariableKey -VariableAst $left
        if ($assignmentCounts[$key] -ne 1 -or $constants.ContainsKey($key)) { continue }
        $value = Get-StaticPathValue -Expression $statement.Right -Context $Context
        if ($null -ne $value -and $value.Contains($dynamicNameMarker)) {
            $constants[$key] = @{ Value = $value; EndOffset = $statement.Extent.EndOffset; HasDynamicName = $true }
        }
    }
}

function Get-VariableValue {
    param([VariableExpressionAst]$VariableAst, [hashtable]$Context)
    if ($VariableAst.Splatted) { return $null }
    $key = Get-VariableKey -VariableAst $VariableAst
    if ($key -in @('true', 'false')) { return "$($key -eq 'true')" }
    $constant = $Context.Constants[$key]
    if ($constant -and $constant.HasDynamicName -and -not $Context.AllowDynamicName) { return $null }
    if ($constant -and $constant.EndOffset -le $VariableAst.Extent.StartOffset) { return $constant.Value }
    if ($Context.AssignedVariables.ContainsKey($key)) { return $null }
    # Zmienne srodowiska i $HOME, ktorych polecenie nie zmienia, maja wartosc z
    # procesu agy - polecenie dziedziczy to samo srodowisko.
    if ($key.StartsWith('env:')) { return [Environment]::GetEnvironmentVariable($key.Substring(4)) }
    if ($key -eq 'home') { return $env:USERPROFILE }
    return $null
}

# "$dir\plik": zamienia zmienne na wartosci; $null, gdy ktorakolwiek jest dynamiczna.
function Expand-StringValue {
    param([ExpandableStringExpressionAst]$StringAst, [hashtable]$Context)
    if ($StringAst.StringConstantType -ne [StringConstantType]::DoubleQuoted) { return $null }
    $text = $StringAst.Extent.Text
    $start = $StringAst.Extent.StartOffset + 1
    $inner = $text.Substring(1, $text.Length - 2)
    $result = [System.Text.StringBuilder]::new()
    $position = 0
    foreach ($nested in ($StringAst.NestedExpressions | Sort-Object { $_.Extent.StartOffset })) {
        $literal = $inner.Substring($position, $nested.Extent.StartOffset - $start - $position)
        # Znaki ucieczki (`n, `$) zmieniaja tekst - takiego napisu nie skladamy.
        if ($literal.Contains('`')) { return $null }
        $value = Get-StaticValue -Expression $nested -Context $Context
        if ($null -eq $value) {
            if (-not $Context.AllowDynamicName) { return $null }
            $value = $dynamicNameMarker
        }
        [void]$result.Append($literal).Append($value)
        $position = $nested.Extent.EndOffset - $start
    }
    $tail = $inner.Substring($position)
    if ($tail.Contains('`')) { return $null }
    return $result.Append($tail).ToString()
}

function Join-PathValues {
    param([string[]]$Parts)
    $result = $Parts[0]
    foreach ($part in ($Parts | Select-Object -Skip 1)) {
        $result = $result.TrimEnd('\', '/') + '\' + $part.TrimStart('\', '/')
    }
    return $result
}

# Join-Path ze stalych: wiazanie parametrow jak w powloce (pozycje, skroty nazw).
function Get-JoinPathValue {
    param([CommandAst]$CommandAst, [hashtable]$Context)
    $bound = [StaticParameterBinder]::BindCommand($CommandAst, $true).BoundParameters
    $parts = foreach ($parameter in @('Path', 'ChildPath', 'AdditionalChildPath')) {
        if (-not $bound.ContainsKey($parameter)) { continue }
        $values = Get-StaticValues -Expression $bound[$parameter].Value -Context $Context
        # Nazwa pliku ze zmiennej (Join-Path $katalog $nazwa) - tylko w sciezce zapisu.
        $isDynamicName = $null -eq $values -and $Context.AllowDynamicName -and $parameter -ne 'Path' -and $bound[$parameter].Value -isnot [ArrayLiteralAst]
        if ($isDynamicName) { $values = @($dynamicNameMarker) }
        if ($null -eq $values -or ($parameter -eq 'Path' -and $values.Count -ne 1)) { return $null }
        $values
    }
    if (@($parts).Count -lt 2) { return $null }
    return Join-PathValues -Parts $parts
}

# Wartosc wyrazenia znana przed uruchomieniem albo $null.
function Get-StaticValue {
    param([Ast]$Expression, [hashtable]$Context)
    if ($null -eq $Expression) { return $null }
    if ($Expression -is [StringConstantExpressionAst]) { return $Expression.Value }
    if ($Expression -is [ConstantExpressionAst]) { return "$($Expression.Value)" }
    if ($Expression -is [VariableExpressionAst]) { return Get-VariableValue -VariableAst $Expression -Context $Context }
    if ($Expression -is [ExpandableStringExpressionAst]) { return Expand-StringValue -StringAst $Expression -Context $Context }
    if ($Expression -is [CommandExpressionAst]) { return Get-StaticValue -Expression $Expression.Expression -Context $Context }
    if ($Expression -is [ParenExpressionAst]) { return Get-StaticValue -Expression $Expression.Pipeline -Context $Context }
    if ($Expression -is [SubExpressionAst]) {
        if ($Expression.SubExpression.Statements.Count -ne 1) { return $null }
        return Get-StaticValue -Expression $Expression.SubExpression.Statements[0] -Context $Context
    }
    if ($Expression -is [PipelineAst]) {
        if ($Expression.PipelineElements.Count -ne 1) { return $null }
        return Get-StaticValue -Expression $Expression.PipelineElements[0] -Context $Context
    }
    if ($Expression -is [CommandAst]) {
        $name = $Expression.GetCommandName()
        if ($name -and (Get-NormalizedCommandName -Name $name) -eq 'join-path') { return Get-JoinPathValue -CommandAst $Expression -Context $Context }
        return $null
    }
    if ($Expression -is [BinaryExpressionAst] -and $Expression.Operator -eq [TokenKind]::Plus) {
        $left = Get-StaticValue -Expression $Expression.Left -Context $Context
        $right = Get-StaticValue -Expression $Expression.Right -Context $Context
        if ($null -eq $left -or $null -eq $right) { return $null }
        return $left + $right
    }
    # [IO.Path]::Combine('a', 'b') i [IO.Path]::Join('a', 'b').
    if ($Expression -is [InvokeMemberExpressionAst] -and $Expression.Static -and
        (Get-StaticTypeName -Expression $Expression.Expression) -eq 'System.IO.Path' -and
        $Expression.Member.Extent.Text -in @('Combine', 'Join')) {
        $isCombine = $Expression.Member.Extent.Text -eq 'Combine'
        $parts = [System.Collections.Generic.List[string]]::new()
        foreach ($argument in $Expression.Arguments) {
            $value = Get-StaticValue -Expression $argument -Context $Context
            if ($null -eq $value) { return $null }
            # Combine odrzuca poprzednie czlony, gdy kolejny jest bezwzgledny, a
            # zmienna nazwa moze byc sciezka bezwzgledna - wyniku nie znamy.
            if ($isCombine -and $value.Contains($dynamicNameMarker)) { return $null }
            $parts.Add($value)
        }
        if ($parts.Count -lt 1) { return $null }
        if ($isCombine) { return [System.IO.Path]::Combine($parts.ToArray()) }
        return Join-PathValues -Parts $parts
    }
    return $null
}

# Lista wartosci dla argumentu, ktory moze byc tablica (a, b); $null, gdy
# ktorykolwiek element jest dynamiczny.
function Get-StaticValues {
    param([Ast]$Expression, [hashtable]$Context)
    $elements = if ($Expression -is [ArrayLiteralAst]) { $Expression.Elements } else { @($Expression) }
    $values = [System.Collections.Generic.List[string]]::new()
    foreach ($element in $elements) {
        $value = Get-StaticValue -Expression $element -Context $Context
        if ($null -eq $value) { return $null }
        $values.Add($value)
    }
    return , $values.ToArray()
}

# Sciezka zapisu: jak Get-StaticValue, ale element, ktorego nie znamy, zastepuje
# znacznik (patrz $dynamicNameMarker) zamiast zmieniac cala wartosc na $null.
function Get-StaticPathValue {
    param([Ast]$Expression, [hashtable]$Context)
    $Context.AllowDynamicName = $true
    try { return Get-StaticValue -Expression $Expression -Context $Context }
    finally { $Context.AllowDynamicName = $false }
}

function Get-StaticPathValues {
    param([Ast]$Expression, [hashtable]$Context)
    $Context.AllowDynamicName = $true
    try { return Get-StaticValues -Expression $Expression -Context $Context }
    finally { $Context.AllowDynamicName = $false }
}

# Pelna nazwa typu w [Typ]::Metoda() albo $null.
function Get-StaticTypeName {
    param([Ast]$Expression)
    if ($Expression -isnot [TypeExpressionAst]) { return $null }
    $type = $Expression.TypeName.GetReflectionType()
    if ($type) { return $type.FullName }
    return $null
}

# Katalog z pierwszej instrukcji polecenia (Set-Location, cd, Push-Location ze
# stala sciezka bezwzgledna w dozwolonym katalogu) albo $null. Inne zmiany
# katalogu w poleceniu wyjatkowo wolno miec tylko jako Pop-Location na samym
# koncu, bo nic po nim nie zostaje do sprawdzenia. Gdy ten katalog nie istnieje,
# Set-Location zglasza blad, ale kolejne instrukcje i tak ida w starym katalogu,
# wiec zwracamy katalog roboczy z JSON-u ($WorkingDirectory, moze byc $null).
function Get-LeadingLocationDirectory {
    param([ScriptBlockAst]$Ast, [CommandAst[]]$LocationCommands, [string]$WorkingDirectory)
    $statements = @($Ast.EndBlock.Statements)
    $first = $statements[0]
    if ($first -isnot [PipelineAst] -or $first.PipelineElements.Count -ne 1 -or $first.PipelineElements[0] -isnot [CommandAst]) { return $null }
    $command = $first.PipelineElements[0]
    $name = Get-NormalizedCommandName -Name $command.GetCommandName()
    if ($name -notin @('set-location', 'push-location')) { return $null }
    foreach ($other in $LocationCommands) {
        if ([object]::ReferenceEquals($other, $command)) { continue }
        $isLastPop = (Get-NormalizedCommandName -Name $other.GetCommandName()) -eq 'pop-location' -and [object]::ReferenceEquals($other.Parent, $statements[-1])
        if (-not $isLastPop) { return $null }
    }
    $bound = [StaticParameterBinder]::BindCommand($command, $true).BoundParameters
    $pathParameter = @('Path', 'LiteralPath') | Where-Object { $bound.ContainsKey($_) } | Select-Object -First 1
    if (-not $pathParameter) { return $null }
    $path = Get-StaticValue -Expression $bound[$pathParameter].Value -Context @{ Constants = @{}; AssignedVariables = @{} }
    if (-not $path -or -not [System.IO.Path]::IsPathFullyQualified($path) -or -not (Test-PathAllowedForWrite -Path $path)) { return $null }
    if (-not (Test-Path -LiteralPath $path -PathType Container)) { return $WorkingDirectory }
    return [System.IO.Path]::GetFullPath($path)
}

# Katalog, od ktorego liczymy sciezki wzgledne w poleceniu, albo $null.
# Polecenie, ktore samo zmienia katalog (cd, Push-Location...), moze zapisac
# gdzie indziej niz w katalogu z JSON-u, wiec wtedy bazy nie ma - chyba ze
# katalog podaje pierwsza instrukcja (Get-LeadingLocationDirectory).
function Get-RelativePathBase {
    param([Ast]$Ast, [string]$WorkingDirectory)
    $locationCommands = @($Ast.FindAll({ $args[0] -is [CommandAst] }, $true) | Where-Object {
        $name = $_.GetCommandName()
        $name -and (Get-NormalizedCommandName -Name $name) -in $locationCmdlets
    })
    $hasUsableWorkingDirectory = $WorkingDirectory -and [System.IO.Path]::IsPathFullyQualified($WorkingDirectory)
    $workingBase = if ($hasUsableWorkingDirectory) { $WorkingDirectory } else { $null }
    if ($locationCommands.Count -gt 0) { return Get-LeadingLocationDirectory -Ast $Ast -LocationCommands $locationCommands -WorkingDirectory $workingBase }
    return $workingBase
}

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

# Gdzie trafi zapis: Kind = File (Path to pelna sciezka), Null (nul, $null),
# Environment (Path to nazwa zmiennej), OtherDrive (rejestr, funkcje, zmienne)
# albo Unresolved (sciezka wzgledna bez znanej bazy).
function Resolve-WriteLocation {
    param([string]$Path, [string]$BaseDirectory)
    $text = $Path.Trim() -replace '^(Microsoft\.PowerShell\.Core\\)?FileSystem::', ''
    # Sciezka z nazwa dostawcy (Registry::, Environment::, Function::...) nie trafia do systemu plikow.
    if ($text -match '^([\w.]+\\)?(?<provider>\w+)::') {
        if ($Matches.provider -eq 'Environment') {
            $name = $text.Substring($Matches[0].Length).TrimStart('\', '/')
            # Nazwa zmiennej to zwykly identyfikator; cokolwiek innego traktujemy jak nieznany dysk.
            if ($name -match '[\\/:]') { return @{ Kind = 'OtherDrive'; Path = 'Environment::' } }
            return @{ Kind = 'Environment'; Path = $name }
        }
        return @{ Kind = 'OtherDrive'; Path = "$($Matches.provider)::" }
    }
    if ($text -eq 'nul' -or $text -eq '$null') { return @{ Kind = 'Null' } }
    if ($text -match '^(?<drive>[A-Za-z][A-Za-z0-9_]+):(?<rest>.*)$') {
        switch ($Matches.drive.ToLowerInvariant()) {
            'env' { return @{ Kind = 'Environment'; Path = $Matches.rest.TrimStart('\', '/') } }
            'temp' { $text = [System.IO.Path]::GetTempPath() + $Matches.rest.TrimStart('\', '/') }
            default { return @{ Kind = 'OtherDrive'; Path = "$($Matches.drive):" } }
        }
    }
    # ~ to katalog domowy dla cmdletow; dla programow to zwykla nazwa, ale ostroznie
    # traktujemy ja tak samo.
    if ($text -match '^~([\\/]|$)') { $text = $env:USERPROFILE + $text.Substring(1) }
    try {
        if ([System.IO.Path]::IsPathFullyQualified($text)) { return @{ Kind = 'File'; Path = [System.IO.Path]::GetFullPath($text) } }
        if ($BaseDirectory) { return @{ Kind = 'File'; Path = [System.IO.Path]::GetFullPath($text, $BaseDirectory) } }
    }
    catch {
        # Sciezka, ktorej .NET nie umie rozwinac, jest tak samo nieznana jak wzgledna.
    }
    return @{ Kind = 'Unresolved' }
}

# Sciezka ze zmienna nazwa pliku: zmienna wolno dac tylko po ostatnim separatorze,
# a katalog przed nia musi byc znany i lezec w dozwolonym miejscu. Zmienna moze
# zawierac "..\" i wyjsc poza katalog - to swiadoma luka (patrz gemini.md).
function Get-DynamicNamePathDenyReason {
    param([string]$Path, [hashtable]$Context, [string]$What)
    $lastSeparator = $Path.LastIndexOfAny(@('\', '/'))
    if ($lastSeparator -lt 0 -or $lastSeparator -gt $Path.IndexOf($dynamicNameMarker)) {
        return Format-Denial 5 "${What}: sciezka w zmiennej albo wyrazeniu, ktorej nie da sie ustalic przed uruchomieniem - zmienna moze byc tylko nazwa pliku na koncu sciezki"
    }
    $fileName = $Path.Substring($lastSeparator + 1).Replace($dynamicNameMarker, '<nazwa>')
    $location = Resolve-WriteLocation -Path $Path.Substring(0, $lastSeparator + 1) -BaseDirectory $Context.Base
    if ($location.Kind -ne 'File') {
        return Format-Denial 5 "$What $($Path.Substring(0, $lastSeparator + 1))${fileName}: katalog przed zmienna nazwa pliku nie jest zwyklym katalogiem znanym przed uruchomieniem"
    }
    if (-not (Test-PathAllowedForWrite -Path $location.Path)) { return Format-Denial 5 "$What $($location.Path)${fileName}" }
    return $null
}

# Powod odmowy dla miejsca zapisu albo $null. $What opisuje polecenie w powodzie.
function Get-WritePathDenyReason {
    param([object]$Path, [hashtable]$Context, [string]$What)
    if ($null -eq $Path) {
        return Format-Denial 5 "${What}: sciezka w zmiennej albo wyrazeniu, ktorej nie da sie ustalic przed uruchomieniem"
    }
    if ($Path.Contains($dynamicNameMarker)) { return Get-DynamicNamePathDenyReason -Path $Path -Context $Context -What $What }
    $location = Resolve-WriteLocation -Path $Path -BaseDirectory $Context.Base
    switch ($location.Kind) {
        'Null' { return $null }
        'Environment' {
            $name = $location.Path
            if ($name -match $globPattern -or (Test-ProtectedEnvironmentName -Name $name)) {
                return Format-Denial 6 "$What Env:${name}: zmienna zmienia uruchamiany program albo jego konfiguracje"
            }
            return $null
        }
        'OtherDrive' { return Format-Denial 5 "$What $($location.Path): zapis na dysk PowerShella spoza systemu plikow (rejestr, funkcje, zmienne)" }
        'Unresolved' { return Format-Denial 5 "$What ${Path}: sciezka wzgledna, a katalog roboczy jest nieznany albo polecenie samo go zmienia - podaj sciezke bezwzgledna" }
    }
    if (-not (Test-PathAllowedForWrite -Path $location.Path)) {
        return Format-Denial 5 "$What $($location.Path)"
    }
    return $null
}

# ============================================================================
# Tryb write: reguly programow (argumenty jako napisy; $null = dynamiczny)
# ============================================================================

# --- 1. git ---

function Get-GitForbiddenOptionReason {
    param([string]$Argument)
    if ($Argument.StartsWith('--')) {
        # Git przyjmuje jednoznaczne skroty opcji dlugich (git grep
        # --open-files-in-p), wiec zakazany jest tez kazdy przedrostek od 3 znakow.
        $name = $Argument.Split('=')[0]
        foreach ($forbidden in $gitForbiddenLongOptions) {
            $isForbidden = $name.StartsWith($forbidden, [StringComparison]::Ordinal)
            $isAbbreviation = $name.Length -ge 3 -and $forbidden.StartsWith($name, [StringComparison]::Ordinal)
            if ($isForbidden -or $isAbbreviation) {
                return Format-Denial 1 "git ${Argument}: opcja zapisuje plik albo uruchamia program"
            }
        }
        return $null
    }
    # Krotkie opcje git laczy w zbitki (-nO), a -O<program> w git grep otwiera
    # pliki wskazanym programem - dlatego wielkie O w dowolnym miejscu zbitki.
    if ($Argument.StartsWith('-') -and $Argument.Contains('O')) {
        return Format-Denial 1 "git ${Argument}: -O otwiera pliki wskazanym programem"
    }
    return $null
}

function Get-GitDenyReason {
    param([object[]]$Arguments)
    if ($Arguments -contains $null) {
        return Format-Denial 1 'git: argument w zmiennej albo wyrazeniu, ktorego nie da sie ustalic przed uruchomieniem - podaj go doslownie albo w zmiennej przypisanej raz stalym napisem'
    }
    $index = 0
    while ($index -lt $Arguments.Count -and $Arguments[$index].StartsWith('-')) {
        $option = $Arguments[$index]
        if ($option -cin $gitAllowedGlobalFlags) { $index += 1; continue }
        if ($option -ceq '-C' -and $index + 1 -lt $Arguments.Count) { $index += 2; continue }
        return Format-Denial 1 "git ${option}: przed podpoleceniem wolno tylko -C <sciezka>, $($gitAllowedGlobalFlags -join ' i ')"
    }
    if ($index -ge $Arguments.Count) { return Format-Denial 1 'git: brak podpolecenia' }

    $subcommand = $Arguments[$index]
    $subcommandArguments = Get-ArgumentsAfter -Arguments $Arguments -Index $index
    foreach ($argument in $subcommandArguments) {
        $reason = Get-GitForbiddenOptionReason -Argument $argument
        if ($reason) { return $reason }
    }
    if ($subcommand -cin $gitReadSubcommands) { return $null }
    if ($subcommand -ceq 'branch') {
        foreach ($argument in $subcommandArguments) {
            if ($argument -cnotin $gitBranchListFlags) {
                return Format-Denial 1 "git branch ${argument}: tworzy, usuwa albo zmienia galaz"
            }
        }
        return $null
    }
    return Format-Denial 1 "git ${subcommand}: podpolecenie zmienia repozytorium albo jest spoza listy odczytu"
}

# --- 2 i 3. npm, npx, yarn, pnpm, ng, formatery, dotnet, pip ---

function Get-NpmDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    $index = Find-PositionalArgument -Arguments $Arguments -OptionsWithValue $npmOptionsWithValue
    if ($index -lt 0) { return $null }
    $subcommand = $Arguments[$index]
    if ($null -eq $subcommand) { return Format-Denial 2 'npm: podpolecenie w zmiennej - podaj je doslownie' }
    if ($subcommand -cin $dependencySubcommands['npm']) { return Format-Denial 2 "npm ${subcommand}: zmienia zaleznosci" }
    $rest = Get-ArgumentsAfter -Arguments $Arguments -Index $index
    if ($subcommand -ceq 'audit' -and $rest -ccontains 'fix') { return Format-Denial 2 'npm audit fix: zmienia zaleznosci' }
    if ($subcommand -cin $npmExecSubcommands) { return Get-NpxDenyReason -Arguments $rest -Context $Context -Program "npm $subcommand" }
    if ($Arguments -ccontains '--fix') { return Format-Denial 3 "npm ${subcommand} --fix: poprawia pliki calego projektu" }
    if ($subcommand -cnotin $npmRunSubcommands) { return $null }

    $scriptIndex = Find-PositionalArgument -Arguments $rest -OptionsWithValue $npmOptionsWithValue
    if ($scriptIndex -lt 0) { return $null }
    $script = $rest[$scriptIndex]
    if ($null -eq $script) { return Format-Denial 3 'npm run: nazwa skryptu w zmiennej - podaj ja doslownie' }
    if ($script -cin $npmScriptsRewritingRepository) { return Format-Denial 3 "npm run ${script}: przepisuje albo buduje caly projekt" }
    # npm run ng -- build to ng build.
    if ($script -ceq 'ng') {
        $ngArguments = @((Get-ArgumentsAfter -Arguments $rest -Index $scriptIndex) | Where-Object { $_ -ne '--' })
        return Get-NgDenyReason -Arguments $ngArguments
    }
    return $null
}

# yarn i pnpm: podpolecenia zaleznosci, a reszta to nazwa skryptu (yarn build).
function Get-YarnDenyReason {
    param([string]$Program, [object[]]$Arguments)
    if ($Arguments.Count -eq 1 -and $Arguments[0] -cin $informationFlags) { return $null }
    $index = Find-PositionalArgument -Arguments $Arguments
    if ($index -lt 0) {
        if ($Program -eq 'yarn') { return Format-Denial 2 'yarn bez podpolecenia: instaluje zaleznosci' }
        return $null
    }
    $subcommand = $Arguments[$index]
    if ($null -eq $subcommand) { return Format-Denial 2 "${Program}: podpolecenie w zmiennej - podaj je doslownie" }
    if ($subcommand -cin $dependencySubcommands[$Program]) { return Format-Denial 2 "$Program ${subcommand}: zmienia zaleznosci" }
    if ($Arguments -ccontains '--fix') { return Format-Denial 3 "$Program ${subcommand} --fix: poprawia pliki calego projektu" }
    $script = $subcommand
    if ($subcommand -ceq 'run') {
        $rest = Get-ArgumentsAfter -Arguments $Arguments -Index $index
        $scriptIndex = Find-PositionalArgument -Arguments $rest
        $script = if ($scriptIndex -ge 0) { $rest[$scriptIndex] } else { $null }
    }
    if ($script -cin $npmScriptsRewritingRepository) { return Format-Denial 3 "$Program ${script}: przepisuje albo buduje caly projekt" }
    return $null
}

# Czy narzedzie (sama nazwa, bez @wersji, @zakresu/ i sciezki) lezy w
# node_modules\.bin katalogu roboczego albo ktoregos nadrzednego - nie wyzej niz
# katalog dozwolony do zapisu, w ktorym ten katalog lezy (D:\projects\DTCode).
function Test-LocalNpxTool {
    param([string]$Tool, [string]$BaseDirectory)
    if (-not $Tool -or -not $BaseDirectory -or $Tool -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { return $false }
    try { $directory = [System.IO.Path]::GetFullPath($BaseDirectory).TrimEnd('\') } catch { return $false }
    $root = $allowedWriteRoots | Where-Object { $directory.Equals($_, [StringComparison]::OrdinalIgnoreCase) -or $directory.StartsWith($_.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
    if (-not $root) { return $false }
    while ($directory) {
        $bin = Join-Path $directory 'node_modules\.bin'
        if ([System.IO.File]::Exists((Join-Path $bin "$Tool.cmd")) -or [System.IO.File]::Exists((Join-Path $bin $Tool))) { return $true }
        if ($directory.Equals($root.TrimEnd('\'), [StringComparison]::OrdinalIgnoreCase)) { return $false }
        $directory = [System.IO.Path]::GetDirectoryName($directory)
    }
    return $false
}

function Get-NpxDenyReason {
    param([object[]]$Arguments, [hashtable]$Context, [string]$Program = 'npx')
    if ($Program -ceq 'npx' -and $Arguments.Count -eq 1 -and $Arguments[0] -cin $informationFlags) { return $null }
    $hasNoInstall = $false
    $hasOtherOption = $false
    $index = 0
    while ($index -lt $Arguments.Count) {
        $option = $Arguments[$index]
        if ($null -eq $option) { return Format-Denial 2 "${Program}: argument w zmiennej przed nazwa pakietu - podaj go doslownie" }
        if ($option -eq '--') { $index += 1; break }
        if (-not $option.StartsWith('-')) { break }
        $optionName = $option.Split('=')[0]
        if ($optionName -cin $npxInstallingOptions) { return Format-Denial 2 "$Program ${option}: pobiera pakiet" }
        if ($optionName -cin @('-c', '--call')) { return Format-Denial 7 "$Program ${option}: uruchamia tekst w powloce" }
        if ($option -ceq '--no-install') { $hasNoInstall = $true } else { $hasOtherOption = $true }
        if ($option -cin $npmOptionsWithValue) { $index += 1 }
        $index += 1
    }
    if (-not $hasNoInstall) {
        # Narzedzie z node_modules\.bin nie jest pobierane. Zadna opcja przed nazwa
        # narzedzia nie moze byc w ulgach: --prefix, -w i ich zapisy z "=" albo bez
        # spacji zmieniaja projekt, w ktorym npx szuka.
        $localTool = if ($index -lt $Arguments.Count) { $Arguments[$index] } else { $null }
        $isInstalledLocally = $Program -ceq 'npx' -and -not $hasOtherOption -and (Test-LocalNpxTool -Tool $localTool -BaseDirectory $Context.Base)
        if ($isInstalledLocally) { return Get-ProgramDenyReason -Name $localTool.ToLowerInvariant() -Arguments (Get-ArgumentsAfter -Arguments $Arguments -Index $index) -Context $Context }
        return Format-Denial 2 "${Program}: bez --no-install przed nazwa pakietu npx sam pobiera brakujacy pakiet - dodaj --no-install"
    }
    if ($index -ge $Arguments.Count) { return $null }
    $tool = $Arguments[$index]
    if ($null -eq $tool) { return Format-Denial 3 "${Program}: nazwa narzedzia w zmiennej - podaj ja doslownie" }
    # prettier@3 i @scope/pakiet: liczy sie nazwa programu.
    $toolName = ($tool -replace '(.)@[^/]*$', '$1').Split('/')[-1].ToLowerInvariant()
    return Get-ProgramDenyReason -Name $toolName -Arguments (Get-ArgumentsAfter -Arguments $Arguments -Index $index) -Context $Context
}

function Get-NgDenyReason {
    param([object[]]$Arguments)
    $index = Find-PositionalArgument -Arguments $Arguments
    if ($index -lt 0) { return $null }
    $subcommand = $Arguments[$index]
    if ($null -eq $subcommand) { return Format-Denial 3 'ng: podpolecenie w zmiennej - podaj je doslownie' }
    if ($subcommand -cin $dependencySubcommands['ng']) { return Format-Denial 2 "ng ${subcommand}: zmienia zaleznosci" }
    if ($subcommand -cin $ngBuildSubcommands) { return Format-Denial 3 "ng ${subcommand}: buduje caly projekt" }
    if ($subcommand -ceq 'lint' -and $Arguments -ccontains '--fix') { return Format-Denial 3 'ng lint --fix: poprawia pliki calego projektu' }
    return $null
}

# Cel formatera obejmuje wiele plikow: ".", katalog, wzorzec albo nazwa bez
# rozszerzenia, ktorej nie da sie sprawdzic na dysku.
function Test-RepositoryWideTarget {
    param([string]$Target, [string]$BaseDirectory)
    if ($Target -match $globPattern) { return $true }
    if ($Target -in @('.', '..') -or $Target.EndsWith('\') -or $Target.EndsWith('/')) { return $true }
    $location = Resolve-WriteLocation -Path $Target -BaseDirectory $BaseDirectory
    if ($location.Kind -eq 'File') {
        if ([System.IO.Directory]::Exists($location.Path)) { return $true }
        if ([System.IO.File]::Exists($location.Path)) { return $false }
    }
    return -not [System.IO.Path]::GetExtension($Target)
}

function Get-FormatterDenyReason {
    param([string]$Tool, [object[]]$Arguments, [hashtable]$Context)
    $rules = $fileFormatters[$Tool]
    $writeFlag = $null
    foreach ($argument in $Arguments) {
        if ($null -eq $argument) { continue }
        $isShortCluster = $rules.WriteShortLetter -and $argument -cmatch "^-[a-zA-Z]*$($rules.WriteShortLetter)[a-zA-Z]*$"
        if ($argument.Split('=')[0] -cin $rules.WriteFlags -or $isShortCluster) { $writeFlag = $argument; break }
    }
    if (-not $writeFlag) { return $null }

    $targets = [System.Collections.Generic.List[object]]::new()
    for ($index = 0; $index -lt $Arguments.Count; $index++) {
        $argument = $Arguments[$index]
        if ($null -ne $argument -and $argument.StartsWith('-')) {
            if ($argument -cin $rules.OptionsWithValue) { $index += 1 }
            continue
        }
        $targets.Add($argument)
    }
    if ($targets.Count -eq 0) { return Format-Denial 3 "$Tool ${writeFlag}: bez jawnie wymienionych plikow dziala na calym projekcie" }
    foreach ($target in $targets) {
        if ($null -eq $target) { return Format-Denial 3 "$Tool ${writeFlag}: cel w zmiennej - wymien pliki doslownie" }
        if (Test-RepositoryWideTarget -Target $target -BaseDirectory $Context.Base) {
            return Format-Denial 3 "$Tool $writeFlag ${target}: cel to katalog albo wzorzec, nie jawnie wymienione pliki"
        }
    }
    return $null
}

function Get-DotnetDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    $index = Find-PositionalArgument -Arguments $Arguments
    if ($index -lt 0) { return $null }
    $subcommand = $Arguments[$index]
    if ($null -eq $subcommand) { return Format-Denial 2 'dotnet: podpolecenie w zmiennej - podaj je doslownie' }
    $rest = Get-ArgumentsAfter -Arguments $Arguments -Index $index
    if ($subcommand -eq 'ef') { return Get-EntityFrameworkDenyReason -Program 'dotnet ef' -Arguments $rest }
    # dotnet tool run <narzedzie> to to samo narzedzie wywolane wprost (dotnet-ef).
    $actionIndex = Find-PositionalArgument -Arguments $rest
    if ($subcommand -ceq 'tool' -and $actionIndex -ge 0 -and $rest[$actionIndex] -ceq 'run') {
        $toolArguments = Get-ArgumentsAfter -Arguments $rest -Index $actionIndex
        $toolIndex = Find-PositionalArgument -Arguments $toolArguments
        if ($toolIndex -lt 0) { return $null }
        $tool = $toolArguments[$toolIndex]
        if ($null -eq $tool) { return Format-Denial 2 'dotnet tool run: nazwa narzedzia w zmiennej - podaj ja doslownie' }
        return Get-ProgramDenyReason -Name (Get-NormalizedCommandName -Name $tool -AsProgram) -Arguments (Get-ArgumentsAfter -Arguments $toolArguments -Index $toolIndex) -Context $Context
    }
    $dependencyWords = $dotnetDependencyCommands[$subcommand]
    if ($dependencyWords) {
        foreach ($word in $rest) {
            if ($word -cin $dependencyWords) { return Format-Denial 2 "dotnet $subcommand ${word}: zmienia zaleznosci" }
        }
    }
    # dotnet format bez --verify-no-changes przepisuje cale rozwiazanie.
    if ($subcommand -ceq 'format' -and $rest -cnotcontains '--verify-no-changes') {
        return Format-Denial 3 'dotnet format: przepisuje cale rozwiazanie (sprawdzenie: dotnet format --verify-no-changes)'
    }
    return $null
}

# --- 10. dotnet ef ---

# Grupa (database, migrations) i akcja to pierwsze dwa argumenty pozycyjne po
# ef; wielkosc liter dotnet ef pomija.
function Get-EntityFrameworkDenyReason {
    param([string]$Program, [object[]]$Arguments)
    $groupIndex = Find-PositionalArgument -Arguments $Arguments -OptionsWithValue $efOptionsWithValue
    if ($groupIndex -lt 0) { return $null }
    $rest = Get-ArgumentsAfter -Arguments $Arguments -Index $groupIndex
    $actionIndex = Find-PositionalArgument -Arguments $rest -OptionsWithValue $efOptionsWithValue
    $group = $Arguments[$groupIndex]
    $action = if ($actionIndex -ge 0) { $rest[$actionIndex] } else { '' }
    if ($null -eq $group -or $null -eq $action) { return Format-Denial 10 "${Program}: polecenie w zmiennej - podaj je doslownie" }
    $group = $group.ToLowerInvariant()
    if ($databaseChangingEfCommands.ContainsKey($group) -and $action -in $databaseChangingEfCommands[$group]) {
        return Format-Denial 10 "$Program $group ${action}: zmienia baze danych"
    }
    return $null
}

function Get-PipDenyReason {
    param([string]$Program, [object[]]$Arguments)
    $index = Find-PositionalArgument -Arguments $Arguments
    if ($index -lt 0) { return $null }
    $subcommand = $Arguments[$index]
    if ($null -eq $subcommand) { return Format-Denial 2 "${Program}: podpolecenie w zmiennej - podaj je doslownie" }
    if ($subcommand -cin $dependencySubcommands['pip']) { return Format-Denial 2 "$Program ${subcommand}: zmienia zaleznosci" }
    return $null
}

# --- 5. curl ---

function Get-CurlDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    $outputs = [System.Collections.Generic.List[object]]::new()
    $usesRemoteName = $false
    $outputDirectory = $null
    for ($index = 0; $index -lt $Arguments.Count; $index++) {
        $argument = $Arguments[$index]
        # Argument dynamiczny bez opcji przed nim to adres.
        if ($null -eq $argument -or -not $argument.StartsWith('-') -or $argument -eq '-') { continue }
        if ($argument.StartsWith('--')) {
            $name, $value = $argument.Split('=', 2)
            if ($name -cin $curlRemoteNameOptions) { $usesRemoteName = $true; continue }
            if ($name -cnotin $curlOutputLongOptions) { continue }
            if ($null -eq $value) { $index += 1; $value = $Arguments[$index] }
            if ($name -ceq '--output-dir') { $outputDirectory = $value }
            $outputs.Add(@{ Option = $name; Path = $value })
            continue
        }
        # Zbitka krotkich opcji: -sSLo plik, -ofile.png, -O.
        $letters = $argument.Substring(1)
        for ($position = 0; $position -lt $letters.Length; $position++) {
            $letter = $letters[$position]
            if ($letter -ceq 'O') { $usesRemoteName = $true; continue }
            if (-not $curlShortLettersWithValue.Contains($letter)) { continue }
            $value = $letters.Substring($position + 1)
            if (-not $value) { $index += 1; $value = $Arguments[$index] }
            if ($curlOutputShortLetters.Contains($letter)) { $outputs.Add(@{ Option = "-$letter"; Path = $value }) }
            break
        }
    }
    foreach ($output in $outputs) {
        $reason = Get-WritePathDenyReason -Path $output.Path -Context $Context -What "curl $($output.Option)"
        if ($reason) { return $reason }
    }
    # -O zapisuje plik o nazwie z adresu w --output-dir albo w katalogu roboczym.
    if ($usesRemoteName -and $null -eq $outputDirectory) {
        $reason = Get-WritePathDenyReason -Path '.' -Context $Context -What 'curl -O'
        if ($reason) { return $reason }
    }
    return $null
}

# --- 4 i 5. robocopy zrodlo cel [pliki] [/opcje] ---

function Get-RobocopyDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    $paths = [System.Collections.Generic.List[object]]::new()
    foreach ($argument in $Arguments) {
        if ($null -eq $argument -or -not $argument.StartsWith('/')) { $paths.Add($argument); continue }
        if ($argument -in $robocopyDeletingSwitches) { return Format-Denial 4 "robocopy ${argument}: usuwa pliki i katalogi z drzewa" }
        if ($argument -match '^/(uni)?log\+?:(?<file>.*)$') {
            $reason = Get-WritePathDenyReason -Path $Matches.file -Context $Context -What 'robocopy /LOG'
            if ($reason) { return $reason }
        }
    }
    if ($paths.Count -lt 2) { return $null }
    return Get-WritePathDenyReason -Path $paths[1] -Context $Context -What 'robocopy (cel)'
}

# --- 5. xcopy zrodlo [cel] [/opcje] ---

function Get-XcopyDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    $paths = @($Arguments | Where-Object { $null -eq $_ -or -not $_.StartsWith('/') })
    if ($paths.Count -eq 0) { return $null }
    # Bez celu xcopy kopiuje do katalogu roboczego.
    $target = if ($paths.Count -ge 2) { $paths[-1] } else { '.' }
    return Get-WritePathDenyReason -Path $target -Context $Context -What 'xcopy (cel)'
}

# --- 5. expand [-r] zrodlo cel (wypakowuje pliki .cab) ---

function Get-ExpandDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    $paths = @($Arguments | Where-Object { $null -eq $_ -or -not ($_.StartsWith('-') -or $_.StartsWith('/')) })
    if ($paths.Count -lt 2) { return $null }
    return Get-WritePathDenyReason -Path $paths[-1] -Context $Context -What 'expand (cel)'
}

# --- 5. tar: -x zapisuje w katalogu z -C (bez niego w roboczym), -c w pliku z -f ---

function Get-TarDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    $extracts = $false
    $creates = $false
    $hasArchive = $false
    $archive = $null
    $absolutePaths = $false
    $directories = [System.Collections.Generic.List[object]]::new()
    for ($index = 0; $index -lt $Arguments.Count; $index++) {
        $argument = $Arguments[$index]
        if ($null -eq $argument) { continue }
        if ($argument.StartsWith('--')) {
            $name, $value = $argument.Split('=', 2)
            if ($name -cin @('--extract', '--get')) { $extracts = $true }
            if ($name -ceq '--create') { $creates = $true }
            # tar przyjmuje jednoznaczne skroty opcji dlugich (--dir, --fi) i alias --cd.
            $isFile = $name.Length -ge 4 -and '--file'.StartsWith($name)
            $isDirectory = $name -ceq '--cd' -or ($name.Length -ge 5 -and '--directory'.StartsWith($name))
            if ($isFile -or $isDirectory) {
                if ($null -eq $value) { $index += 1; $value = $Arguments[$index] }
                if ($isFile) { $hasArchive = $true; $archive = $value } else { $directories.Add($value) }
            }
            # --insecure to w bsdtar (tar.exe Windows) synonim -P.
            $isAbsolute = $name -ceq '--insecure' -or ($name.Length -ge 5 -and ('--absolute-paths'.StartsWith($name) -or '--absolute-names'.StartsWith($name)))
            if ($isAbsolute) { $absolutePaths = $true }
            continue
        }
        # Litery opcji: -xzf plik, -C katalog, a tar xf plik (bez myslnika) tylko jako pierwszy argument.
        $isOldStyle = $index -eq 0 -and $argument -cmatch '^[A-Za-z]+$'
        if (-not $argument.StartsWith('-') -and -not $isOldStyle) { continue }
        $letters = $argument.TrimStart('-')
        for ($position = 0; $position -lt $letters.Length; $position++) {
            $letter = $letters[$position]
            if ($letter -ceq 'x') { $extracts = $true }
            if ($letter -ceq 'c') { $creates = $true }
            if ($letter -ceq 'P') { $absolutePaths = $true }
            if ($letter -cnotin @('f', 'C')) { continue }
            $value = $letters.Substring($position + 1)
            if (-not $value) { $index += 1; $value = $Arguments[$index] }
            if ($letter -ceq 'f') { $hasArchive = $true; $archive = $value } else { $directories.Add($value) }
            break
        }
    }
    # -P zostawia sciezki bezwzgledne z archiwum, wiec katalog docelowy nic nie mowi o celu.
    if ($extracts -and $absolutePaths) { return Format-Denial 5 'tar -x -P: rozpakowuje pod sciezki bezwzgledne zapisane w archiwum' }
    if ($extracts) {
        $targets = if ($directories.Count -gt 0) { $directories } else { @('.') }
        foreach ($target in $targets) {
            $reason = Get-WritePathDenyReason -Path $target -Context $Context -What 'tar -x (katalog)'
            if ($reason) { return $reason }
        }
    }
    # "-f -" to standardowe wyjscie, nie plik.
    if ($creates -and $hasArchive -and $archive -ne '-') {
        return Get-WritePathDenyReason -Path $archive -Context $Context -What 'tar -c (plik)'
    }
    return $null
}

# --- 7. Powloki: pwsh, powershell, cmd, bash, sh ---

function Find-PowerShellParameter {
    param([string]$Key)
    foreach ($parameter in $powerShellParameters) {
        if ($Key -in $parameter.Aliases) { return $parameter }
        if ($Key.Length -ge $parameter.MinLength -and $parameter.Name.StartsWith($Key)) { return $parameter }
    }
    return $null
}

# Tekst polecenia dla zagniezdzonego PowerShella: rozbior i te same reguly.
function Get-NestedScriptDenyReason {
    param([object]$Text, [string]$BaseDirectory, [hashtable]$Context, [string]$Where)
    if ($null -eq $Text) { return Format-Denial 7 "${Where}: tekst polecenia w zmiennej albo wyrazeniu" }
    if ($Context.Depth -ge $maxNestingDepth) { return Format-Denial 7 "${Where}: zbyt gleboko zagniezdzone polecenie" }
    $reason = Get-ScriptDenyReason -Script $Text -WorkingDirectory $BaseDirectory -Depth ($Context.Depth + 1)
    if ($reason) { return "$reason (w tekscie $Where)" }
    return $null
}

function Get-PowerShellDenyReason {
    param([string]$Name, [object[]]$Arguments, [hashtable]$Context)
    $baseDirectory = $Context.Base
    $hasInformation = $false
    for ($index = 0; $index -lt $Arguments.Count; $index++) {
        $argument = $Arguments[$index]
        if ($null -eq $argument) { return Format-Denial 7 "${Name}: parametr w zmiennej - podaj -File albo -Command doslownie" }
        if ($argument -eq '-') { return Format-Denial 7 "$Name -: polecenia ze standardowego wejscia" }
        $isParameter = $argument.Length -gt 1 -and ($argument.StartsWith('-') -or $argument.StartsWith('/'))
        if (-not $isParameter) {
            # Pierwszy argument bez nazwy parametru: dla pwsh to plik skryptu
            # (-File), dla Windows PowerShell 5.1 tekst polecenia (-Command).
            if ($Name -eq 'pwsh') { return Get-ScriptFileDenyReason -Path $argument -Arguments (Get-ArgumentsAfter -Arguments $Arguments -Index $index) }
            $rest = Get-ArgumentsAfter -Arguments $Arguments -Index ($index - 1)
            if ($rest -contains $null) { return Format-Denial 7 "${Name}: tekst polecenia w zmiennej albo wyrazeniu" }
            return Get-NestedScriptDenyReason -Text ($rest -join ' ') -BaseDirectory $baseDirectory -Context $Context -Where $Name
        }
        $parameter = Find-PowerShellParameter -Key $argument.TrimStart('-', '/').ToLowerInvariant()
        if (-not $parameter) { continue }
        switch ($parameter.Kind) {
            'Command' {
                $rest = Get-ArgumentsAfter -Arguments $Arguments -Index $index
                if ($rest -contains $null) { return Format-Denial 7 "$Name ${argument}: tekst polecenia w zmiennej albo wyrazeniu" }
                $text = $rest -join ' '
                if ($text.Trim() -eq '-' -or -not $text.Trim()) { return Format-Denial 7 "$Name ${argument}: polecenia ze standardowego wejscia" }
                return Get-NestedScriptDenyReason -Text $text -BaseDirectory $baseDirectory -Context $Context -Where "$Name $argument"
            }
            'EncodedCommand' { return Format-Denial 7 "$Name ${argument}: zakodowane polecenie nie da sie sprawdzic" }
            'CommandWithArgs' { return Format-Denial 7 "$Name ${argument}: tekst polecenia skladany z argumentow" }
            'File' {
                $path = if ($index + 1 -lt $Arguments.Count) { $Arguments[$index + 1] } else { $null }
                if ($path -eq '-') { return Format-Denial 7 "$Name ${argument} -: skrypt ze standardowego wejscia" }
                return Get-ScriptFileDenyReason -Path $path -Arguments (Get-ArgumentsAfter -Arguments $Arguments -Index ($index + 1))
            }
            'WorkingDirectory' {
                $index += 1
                $baseDirectory = $null
                $location = if ($index -lt $Arguments.Count -and $null -ne $Arguments[$index]) { Resolve-WriteLocation -Path $Arguments[$index] -BaseDirectory $Context.Base } else { $null }
                if ($location -and $location.Kind -eq 'File') { $baseDirectory = $location.Path }
            }
            'Value' { $index += 1 }
            'Information' { $hasInformation = $true }
        }
    }
    if ($hasInformation) { return $null }
    return Format-Denial 7 "${Name}: bez -File i -Command czyta polecenia ze standardowego wejscia"
}

# Plik skryptu uruchamiany przez pwsh -File, Start-Process albo wprost: tylko
# worker-run.ps1 ma regule (kategoria 8); reszta przechodzi jak python plik.py.
function Get-ScriptFileDenyReason {
    param([object]$Path, [object[]]$Arguments)
    if ($null -eq $Path) { return $null }
    if ([System.IO.Path]::GetFileNameWithoutExtension($Path) -eq $workerLauncherScript) {
        return Format-Denial 8 "${Path}: uruchamia innych workerow"
    }
    return $null
}

# Tekst dla cmd /c: segmenty rozdzielone &&, ||, & i | (poza cudzyslowami),
# w kazdym przekierowania i slowa; polecenia wbudowane cmd maja wlasne reguly,
# a programy (git, npm, pwsh...) te same co w PowerShellu.
function Get-CmdTextDenyReason {
    param([string]$Text, [hashtable]$Context)
    $segments = [System.Collections.Generic.List[string]]::new()
    $current = [System.Text.StringBuilder]::new()
    $inQuotes = $false
    for ($position = 0; $position -lt $Text.Length; $position++) {
        $char = $Text[$position]
        if ($char -eq '"') { $inQuotes = -not $inQuotes }
        if (-not $inQuotes -and $char -in @('&', '|')) {
            $segments.Add($current.ToString()); [void]$current.Clear()
            continue
        }
        [void]$current.Append($char)
    }
    $segments.Add($current.ToString())

    $segmentContext = $Context.Clone()
    foreach ($segment in $segments) {
        # Przekierowania: >plik, >> plik, 2>plik (2>&1 i <plik niczego nie zapisuja).
        $redirections = [regex]::Matches($segment, '\d?>>?(?!&)\s*("[^"]*"|[^\s"&|<>]+)')
        foreach ($redirection in $redirections) {
            $target = $redirection.Groups[1].Value.Trim('"')
            $reason = Get-WritePathDenyReason -Path (Split-CommandLine -Text $target)[0] -Context $segmentContext -What 'cmd >'
            if ($reason) { return $reason }
        }
        $words = Split-CommandLine -Text ([regex]::Replace($segment, '\d?>>?(&\d|\s*("[^"]*"|[^\s"&|<>]+))|<\s*\S+', ' '))
        if ($words.Count -eq 0 -or $null -eq $words[0]) { continue }
        $reason = Get-CmdCommandDenyReason -Words $words -Context $segmentContext
        if ($reason) { return $reason }
        # cd zmienia katalog dla dalszych segmentow, wiec dalej bazy nie ma.
        if ($words[0].ToLowerInvariant() -in @('cd', 'chdir', 'pushd', 'popd')) { $segmentContext.Base = $null }
    }
    return $null
}

function Get-CmdCommandDenyReason {
    param([object[]]$Words, [hashtable]$Context)
    $name = Get-NormalizedCommandName -Name $Words[0] -AsProgram
    # Polecenia wbudowane cmd: nazwa z tekstu, bez rozwijania aliasow PowerShella.
    $builtin = $Words[0].ToLowerInvariant()
    $arguments = Get-ArgumentsAfter -Arguments $Words -Index 0
    $switches = @($arguments | Where-Object { $null -ne $_ -and $_.StartsWith('/') })
    $paths = @($arguments | Where-Object { $null -eq $_ -or -not $_.StartsWith('/') })
    switch ($builtin) {
        'mklink' { return Format-LinkDenial 'cmd mklink' }
        { $_ -in $cmdDeleteCommands } {
            foreach ($switch in $switches) {
                if ($switch.Split('/') -contains 's') { return Format-Denial 4 "cmd $builtin ${switch}: usuwa cale drzewo katalogow" }
            }
            foreach ($path in $paths) {
                $reason = Get-WritePathDenyReason -Path $path -Context $Context -What "cmd $builtin"
                if ($reason) { return $reason }
            }
            return $null
        }
        { $_ -in @('copy', 'move', 'ren', 'rename', 'mkdir', 'md') } {
            # copy zapisuje do ostatniej sciezki (albo do katalogu roboczego), move
            # usuwa zrodla i zapisuje cel, ren zmienia nazwe pierwszej.
            $targets = switch ($builtin) {
                'copy' { if ($paths.Count -ge 2) { , $paths[-1] } else { , '.' } }
                { $_ -in @('ren', 'rename') } { if ($paths.Count -ge 1) { , @($paths[0]) } else { , @() } }
                default { , $paths }
            }
            foreach ($path in $targets) {
                $reason = Get-WritePathDenyReason -Path $path -Context $Context -What "cmd $builtin"
                if ($reason) { return $reason }
            }
            return $null
        }
        'set' {
            foreach ($argument in $paths) {
                if ($null -eq $argument) { return Format-Denial 6 'cmd set: nazwa zmiennej w zmiennej' }
                $variable = $argument.Split('=')[0]
                if (Test-ProtectedEnvironmentName -Name $variable) { return Format-Denial 6 "cmd set ${variable}: zmienna zmienia uruchamiany program albo jego konfiguracje" }
            }
            return $null
        }
        'call' { return Get-CmdCommandDenyReason -Words $arguments -Context $Context }
        'start' {
            # start ["tytul"] [/d katalog] program argumenty: tytul w cudzyslowie
            # znika przy podziale na slowa, wiec sprawdzamy obie mozliwosci.
            $rest = @($paths)
            if ($rest.Count -eq 0) { return $null }
            $reason = Get-CmdCommandDenyReason -Words $rest -Context $Context
            if (-not $reason -and $rest.Count -gt 1) { $reason = Get-CmdCommandDenyReason -Words (Get-ArgumentsAfter -Arguments $rest -Index 0) -Context $Context }
            return $reason
        }
    }
    return Get-ProgramDenyReason -Name $name -Arguments $arguments -Context $Context
}

function Get-CmdDenyReason {
    param([object[]]$Arguments, [hashtable]$Context)
    for ($index = 0; $index -lt $Arguments.Count; $index++) {
        $argument = $Arguments[$index]
        if ($null -eq $argument) { return Format-Denial 7 'cmd: argument w zmiennej - podaj tekst polecenia doslownie' }
        if ($argument -match '^/[ck]') {
            # /c bywa doklejone do tekstu (/cgit status).
            $rest = @(@($argument.Substring(2)) + (Get-ArgumentsAfter -Arguments $Arguments -Index $index) | Where-Object { $_ -ne '' })
            if ($rest -contains $null) { return Format-Denial 7 'cmd /c: tekst polecenia w zmiennej albo wyrazeniu' }
            $text = $rest -join ' '
            # cmd zdejmuje cudzyslowy otaczajace caly tekst.
            if ($text.Length -ge 2 -and $text.StartsWith('"') -and $text.EndsWith('"')) { $text = $text.Substring(1, $text.Length - 2) }
            $reason = Get-CmdTextDenyReason -Text $text -Context $Context
            if ($reason) { return "$reason (w tekscie cmd /c)" }
            return $null
        }
        if (-not $argument.StartsWith('/')) { break }
    }
    return Format-Denial 7 'cmd bez /c: czyta polecenia ze standardowego wejscia'
}

function Get-UnixShellDenyReason {
    param([string]$Name, [object[]]$Arguments)
    foreach ($argument in $Arguments) {
        if ($null -eq $argument) { return Format-Denial 7 "${Name}: argument w zmiennej" }
        if ($argument -cmatch '^-[a-zA-Z]*c[a-zA-Z]*$') { return Format-Denial 7 "$Name ${argument}: wykonuje tekst polecenia" }
        if (-not $argument.StartsWith('-')) { return $null }
    }
    return Format-Denial 7 "${Name}: bez pliku skryptu czyta polecenia ze standardowego wejscia"
}

# --- 2 i 8. python ---

# Skrypty harnessu, ktore maja regule: harness.py --instaluj (argparse przyjmuje
# kazdy jednoznaczny przedrostek opcji) i podpolecenia zapisu qas.py.
function Get-PythonScriptDenyReason {
    param([string]$ScriptPath, [object[]]$Arguments)
    $leaf = [System.IO.Path]::GetFileName($ScriptPath).ToLowerInvariant()
    if ($leaf -eq $harnessScript) {
        foreach ($argument in $Arguments) {
            if ($null -eq $argument) { return Format-Denial 8 "${harnessScript}: argument w zmiennej - podaj go doslownie" }
            if ($argument.Length -ge 3 -and $harnessInstallOption.StartsWith($argument)) {
                return Format-Denial 8 "$harnessScript ${argument}: nadpisuje ~/.claude i ~/.gemini (w tym tego straznika)"
            }
        }
    }
    if ($leaf -eq $qaSphereScript -and $Arguments.Count -gt 0) {
        $subcommand = $Arguments[0]
        if ($null -eq $subcommand) { return Format-Denial 8 "${qaSphereScript}: podpolecenie w zmiennej - podaj je doslownie" }
        if ($subcommand -cin $qaSphereWriteSubcommands) {
            return Format-Denial 8 "$qaSphereScript ${subcommand}: tworzy, zmienia albo wycofuje dane w QA Sphere (dozwolone: context, lint, table, verify)"
        }
    }
    return $null
}

# python [opcje] plik.py argumenty | -m modul | -c kod. Kod podany wprost i
# skrypty przechodza (swiadoma luka); sprawdzamy pip i skrypty harnessu.
function Get-PythonDenyReason {
    param([string]$Name, [object[]]$Arguments)
    for ($index = 0; $index -lt $Arguments.Count; $index++) {
        $argument = $Arguments[$index]
        if ($null -eq $argument -or $argument -ceq '-c' -or $argument -eq '-') { return $null }
        if ($argument -cmatch '^-m(.*)$') {
            $module = if ($Matches[1]) { $Matches[1] } else { $Arguments[$index + 1]; $index += 1 }
            if ($module -eq 'pip') { return Get-PipDenyReason -Program "$Name -m pip" -Arguments (Get-ArgumentsAfter -Arguments $Arguments -Index $index) }
            return $null
        }
        if ($argument -cin @('-X', '-W', '--check-hash-based-pycs')) { $index += 1; continue }
        if ($argument.StartsWith('-')) { continue }
        return Get-PythonScriptDenyReason -ScriptPath $argument -Arguments (Get-ArgumentsAfter -Arguments $Arguments -Index $index)
    }
    return $null
}

# Regula programu dla nazwy znormalizowanej i argumentow jako napisow. Wspolna
# dla polecen PowerShella, slow cmd /c, Start-Process i narzedzi z npx.
function Get-ProgramDenyReason {
    param([string]$Name, [object[]]$Arguments, [hashtable]$Context)
    $extension = [System.IO.Path]::GetExtension($Name)
    if ($extension -in @('', '.ps1') -and [System.IO.Path]::GetFileNameWithoutExtension($Name) -eq $workerLauncherScript) {
        return Format-Denial 8 "${Name}: uruchamia innych workerow"
    }
    if ($extension -eq '.py') { return Get-PythonScriptDenyReason -ScriptPath $Name -Arguments $Arguments }
    if ($Name -in $installerPrograms) { return Format-Denial 2 "${Name}: instaluje oprogramowanie" }
    if ($Name -in $recursiveDeletePrograms) { return Format-Denial 4 "${Name}: usuwa cale drzewo katalogow" }
    if ($Name -in $alwaysDeniedShells) { return Format-Denial 7 "${Name}: wykonuje polecenia w innej powloce" }
    if ($fileFormatters.ContainsKey($Name)) { return Get-FormatterDenyReason -Tool $Name -Arguments $Arguments -Context $Context }
    switch ($Name) {
        'git' { return Get-GitDenyReason -Arguments $Arguments }
        'npm' { return Get-NpmDenyReason -Arguments $Arguments -Context $Context }
        'npx' { return Get-NpxDenyReason -Arguments $Arguments -Context $Context }
        'yarn' { return Get-YarnDenyReason -Program 'yarn' -Arguments $Arguments }
        'pnpm' { return Get-YarnDenyReason -Program 'pnpm' -Arguments $Arguments }
        'ng' { return Get-NgDenyReason -Arguments $Arguments }
        'dotnet' { return Get-DotnetDenyReason -Arguments $Arguments -Context $Context }
        'dotnet-ef' { return Get-EntityFrameworkDenyReason -Program 'dotnet-ef' -Arguments $Arguments }
        'pip' { return Get-PipDenyReason -Program 'pip' -Arguments $Arguments }
        'curl' { return Get-CurlDenyReason -Arguments $Arguments -Context $Context }
        'robocopy' { return Get-RobocopyDenyReason -Arguments $Arguments -Context $Context }
        'xcopy' { return Get-XcopyDenyReason -Arguments $Arguments -Context $Context }
        'expand' { return Get-ExpandDenyReason -Arguments $Arguments -Context $Context }
        'tar' { return Get-TarDenyReason -Arguments $Arguments -Context $Context }
        'fsutil' {
            if ($Arguments.Count -eq 0) { return $null }
            $subcommand = $Arguments[0]
            if ($null -eq $subcommand) { return Format-Denial 5 'fsutil: podpolecenie w zmiennej - podaj je doslownie' }
            if ($subcommand.ToLowerInvariant() -in @('hardlink', 'reparsepoint')) { return Format-LinkDenial -What "fsutil $subcommand" }
            return $null
        }
        'cmd' { return Get-CmdDenyReason -Arguments $Arguments -Context $Context }
        # rm.exe z Git for Windows (rm.exe, pelna sciezka albo w tekscie cmd /c);
        # samo rm w PowerShellu to alias Remove-Item.
        'rm' {
            $flag = $Arguments | Where-Object { $_ -cmatch '^-[a-zA-Z]*[rR]' -or $_ -ceq '--recursive' } | Select-Object -First 1
            if ($flag) { return Format-Denial 4 "rm ${flag}: usuwa cale drzewo katalogow" }
            return $null
        }
        'setx' {
            $variable = @($Arguments | Where-Object { $null -eq $_ -or -not $_.StartsWith('/') })[0]
            if ($null -eq $variable -or (Test-ProtectedEnvironmentName -Name $variable)) {
                return Format-Denial 6 "setx ${variable}: trwale zmienia zmienna, ktora wybiera uruchamiany program"
            }
            return $null
        }
    }
    if ($Name -in @('python', 'python3', 'py')) { return Get-PythonDenyReason -Name $Name -Arguments $Arguments }
    if ($Name -in $powerShellPrograms) { return Get-PowerShellDenyReason -Name $Name -Arguments $Arguments -Context $Context }
    if ($Name -in $unixShellPrograms) { return Get-UnixShellDenyReason -Name $Name -Arguments $Arguments }
    return $null
}

# ============================================================================
# Tryb write: reguly wezlow drzewa skladni PowerShella
# ============================================================================

# Argumenty polecenia PowerShella jako napisy, tak jak dostanie je program.
# $null = wartosc znana dopiero w czasie wykonania.
function Get-ProgramArguments {
    param([CommandAst]$CommandAst, [hashtable]$Context, [switch]$KeepDynamicNames)
    $arguments = [System.Collections.Generic.List[object]]::new()
    $elements = @($CommandAst.CommandElements | Select-Object -Skip 1)
    for ($index = 0; $index -lt $elements.Count; $index++) {
        $element = $elements[$index]
        # --% przekazuje reszte linii bez parsowania PowerShella, jak cmd.
        if ($element -is [StringConstantExpressionAst] -and $element.Value -eq '--%') {
            foreach ($rest in ($elements | Select-Object -Skip ($index + 1))) {
                foreach ($word in (Split-CommandLine -Text $rest.Extent.Text)) { $arguments.Add($word) }
            }
            break
        }
        if ($element -is [CommandParameterAst]) {
            if ($null -eq $element.Argument) { $arguments.Add($element.Extent.Text); continue }
            $value = Get-StaticValue -Expression $element.Argument -Context $Context
            $arguments.Add($(if ($null -eq $value) { $null } else { "-$($element.ParameterName):$value" }))
            continue
        }
        $parts = if ($element -is [ArrayLiteralAst]) { $element.Elements } else { @($element) }
        foreach ($part in $parts) {
            # Blok skryptu (pwsh -Command { ... }) program dostaje jako tekst; jego
            # tresc i tak jest w drzewie i przechodzi te same reguly.
            if ($part -is [ScriptBlockExpressionAst]) { $arguments.Add($part.Extent.Text); continue }
            $arguments.Add($(if ($KeepDynamicNames) { Get-StaticPathValue -Expression $part -Context $Context } else { Get-StaticValue -Expression $part -Context $Context }))
        }
    }
    return , $arguments.ToArray()
}

# Dowiazania (symboliczne, junction, hardlink) tworzy tylko architekt: usuniecie
# worktree z junction skasowalo juz node_modules repozytorium.
function Format-LinkDenial {
    param([string]$What)
    return "$($categoryNames[5]): $What - dowiazanie symboliczne, junction albo hardlink tworzy tylko architekt"
}

function Test-WriteVerbCmdlet {
    param([string]$Name)
    if ($Name -eq 'start-transcript') { return $true }
    if ($Name -in $locationCmdlets -or -not $Name.Contains('-')) { return $false }
    return $Name.Split('-')[0] -in $writeVerbs
}

# New-Object z typem, ktorego konstruktor zapisuje plik: cel to pierwszy argument.
function Get-NewObjectDenyReason {
    param([CommandAst]$CommandAst, [hashtable]$Context)
    $bound = [StaticParameterBinder]::BindCommand($CommandAst, $true).BoundParameters
    if (-not $bound.ContainsKey('TypeName') -or -not $bound.ContainsKey('ArgumentList')) { return $null }
    $typeName = Get-StaticValue -Expression $bound['TypeName'].Value -Context $Context
    if ($null -eq $typeName) { return $null }
    $shortName = $typeName -replace '^System\.', ''
    if ($shortName -notin $writingConstructorTypes) { return $null }
    $path = Get-StaticPathValue -Expression (Get-FirstArgumentExpression -Expression $bound['ArgumentList'].Value) -Context $Context
    return Get-WritePathDenyReason -Path $path -Context $Context -What "New-Object $typeName"
}

# Pierwszy element listy argumentow: (a, b), a, b albo pojedyncze wyrazenie.
function Get-FirstArgumentExpression {
    param([Ast]$Expression)
    $current = $Expression
    while ($current -is [ParenExpressionAst] -and $current.Pipeline.PipelineElements.Count -eq 1 -and $current.Pipeline.PipelineElements[0] -is [CommandExpressionAst]) {
        $current = $current.Pipeline.PipelineElements[0].Expression
    }
    if ($current -is [ArrayLiteralAst]) { return $current.Elements[0] }
    return $current
}

# Cmdlet zapisu: -Recurse dla Remove-Item (kategoria 4), potem miejsca zapisu
# (kategoria 5, a dysk Env: - kategoria 6).
function Get-WriteCmdletDenyReason {
    param([CommandAst]$CommandAst, [string]$Name, [hashtable]$Context)
    $label = if ($CommandAst.GetCommandName()) { $CommandAst.GetCommandName() } else { $Name }
    if ($CommandAst.CommandElements | Where-Object { $_ -is [VariableExpressionAst] -and $_.Splatted }) {
        return Format-Denial 5 "${label}: parametry przez splatting (@zmienna) - podaj je wprost"
    }
    $bound = [StaticParameterBinder]::BindCommand($CommandAst, $true).BoundParameters
    if ($Name -eq 'remove-item') {
        # -Recurse:$false to jedyna forma bez rekursji.
        if ($bound.ContainsKey('Recurse') -and (Get-StaticValue -Expression $bound['Recurse'].Value -Context $Context) -ne 'False') {
            return Format-Denial 4 "$label -Recurse: usuwa cale drzewo katalogow"
        }
        foreach ($element in ($CommandAst.CommandElements | Select-Object -Skip 1)) {
            $isCmdSwitch = $element -is [StringConstantExpressionAst] -and $element.Value -eq '/s'
            $isUnixFlags = $element -is [CommandParameterAst] -and $element.ParameterName -match '^(?=.*r)[rf]{2,}$'
            if ($isCmdSwitch -or $isUnixFlags) { return Format-Denial 4 "$label $($element.Extent.Text): usuwa cale drzewo katalogow" }
        }
    }

    if ($Name -eq 'new-item' -and $bound.ContainsKey('ItemType')) {
        $itemType = Get-StaticValue -Expression $bound['ItemType'].Value -Context $Context
        if ($itemType -in $linkItemTypes) { return Format-LinkDenial -What "$label -ItemType $itemType" }
    }

    $rule = if ($writeCmdlets.ContainsKey($Name)) { $writeCmdlets[$Name] } else { $writeVerbRule }
    $checks = [System.Collections.Generic.List[object]]::new()
    $isTargetBound = $false
    foreach ($parameter in $rule.Targets) {
        if (-not $bound.ContainsKey($parameter)) { continue }
        $isTargetBound = $true
        $checks.Add(@{ Parameter = $parameter; Values = (Get-StaticPathValues -Expression $bound[$parameter].Value -Context $Context) })
    }
    if (-not $isTargetBound) {
        switch ($rule.WhenMissing) {
            'none' { return $null }
            'deny' { return Format-Denial 5 "${label}: sciezka przychodzi z potoku i nie da sie jej sprawdzic - podaj ja doslownie" }
            'cwd' { $checks.Add(@{ Parameter = 'katalog roboczy'; Values = @('.') }) }
        }
    }
    foreach ($parameter in $rule.Sources) {
        if ($bound.ContainsKey($parameter)) { $checks.Add(@{ Parameter = $parameter; Values = (Get-StaticPathValues -Expression $bound[$parameter].Value -Context $Context) }) }
    }
    # New-Item -Path katalog -Name plik tworzy katalog\plik; nazwa ze zmiennej to
    # zmienna ostatnia czesc sciezki.
    $itemName = $null
    if ($Name -eq 'new-item' -and $bound.ContainsKey('Name')) {
        $itemName = Get-StaticPathValue -Expression $bound['Name'].Value -Context $Context
        if ($null -eq $itemName) { $itemName = $dynamicNameMarker }
    }
    foreach ($check in $checks) {
        if ($null -eq $check.Values) {
            return Get-WritePathDenyReason -Path $null -Context $Context -What "$label -$($check.Parameter)"
        }
        foreach ($value in $check.Values) {
            $path = if ($itemName) { Join-PathValues -Parts @($value, $itemName) } else { $value }
            $reason = Get-WritePathDenyReason -Path $path -Context $Context -What $label
            if ($reason) { return $reason }
        }
    }
    return $null
}

function Get-InvokeExpressionDenyReason {
    param([CommandAst]$CommandAst, [hashtable]$Context)
    $bound = [StaticParameterBinder]::BindCommand($CommandAst, $true).BoundParameters
    $text = if ($bound.ContainsKey('Command')) { Get-StaticValue -Expression $bound['Command'].Value -Context $Context } else { $null }
    return Get-NestedScriptDenyReason -Text $text -BaseDirectory $Context.Base -Context $Context -Where 'Invoke-Expression'
}

# Start-Process program argumenty: program i argumenty przechodza przez te same
# reguly co polecenie wpisane wprost; pliki przekierowan - przez kategorie 5.
function Get-StartProcessDenyReason {
    param([CommandAst]$CommandAst, [hashtable]$Context)
    if ($CommandAst.CommandElements | Where-Object { $_ -is [VariableExpressionAst] -and $_.Splatted }) {
        return Format-Denial 7 'Start-Process: parametry przez splatting (@zmienna) - podaj je wprost'
    }
    $bound = [StaticParameterBinder]::BindCommand($CommandAst, $true).BoundParameters
    foreach ($parameter in @('RedirectStandardOutput', 'RedirectStandardError')) {
        if (-not $bound.ContainsKey($parameter)) { continue }
        $path = Get-StaticPathValue -Expression $bound[$parameter].Value -Context $Context
        $reason = Get-WritePathDenyReason -Path $path -Context $Context -What "Start-Process -$parameter"
        if ($reason) { return $reason }
    }
    $program = if ($bound.ContainsKey('FilePath')) { Get-StaticValue -Expression $bound['FilePath'].Value -Context $Context } else { $null }
    if ($null -eq $program) { return Format-Denial 7 'Start-Process: program w zmiennej albo wyrazeniu - podaj go doslownie' }
    $arguments = [System.Collections.Generic.List[object]]::new()
    if ($bound.ContainsKey('ArgumentList')) {
        # Elementy listy argumentow Start-Process skleja spacjami w jedna linie polecen.
        $values = Get-StaticValues -Expression $bound['ArgumentList'].Value -Context $Context
        if ($null -eq $values) { $arguments.Add($null) }
        else { foreach ($word in (Split-CommandLine -Text ($values -join ' '))) { $arguments.Add($word) } }
    }
    $processContext = $Context.Clone()
    if ($bound.ContainsKey('WorkingDirectory')) {
        $directory = Get-StaticValue -Expression $bound['WorkingDirectory'].Value -Context $Context
        $location = if ($null -ne $directory) { Resolve-WriteLocation -Path $directory -BaseDirectory $Context.Base } else { @{ Kind = 'Unresolved' } }
        $processContext.Base = if ($location.Kind -eq 'File') { $location.Path } else { $null }
    }
    $reason = Get-ProgramDenyReason -Name (Get-NormalizedCommandName -Name $program -AsProgram) -Arguments $arguments.ToArray() -Context $processContext
    if ($reason) { return "$reason (w Start-Process)" }
    return $null
}

function Get-CommandDenyReason {
    param([CommandAst]$CommandAst, [hashtable]$Context)
    $nameElement = $CommandAst.CommandElements[0]
    $rawName = $CommandAst.GetCommandName()
    if (-not $rawName) {
        # & { ... } i . { ... }: tresc bloku jest w drzewie i przechodzi te same reguly.
        if ($nameElement -is [ScriptBlockExpressionAst]) { return $null }
        $rawName = Get-StaticValue -Expression $nameElement -Context $Context
        if (-not $rawName) {
            return Format-Denial 7 "$(Format-Element $nameElement): nazwa polecenia w zmiennej albo wyrazeniu - podaj nazwe programu doslownie"
        }
    }
    $name = Get-NormalizedCommandName -Name $rawName
    if ($name -eq 'invoke-expression') { return Get-InvokeExpressionDenyReason -CommandAst $CommandAst -Context $Context }
    if ($name -eq 'start-process') { return Get-StartProcessDenyReason -CommandAst $CommandAst -Context $Context }
    if ($name -in $aliasDefiningCmdlets) { return Format-Denial 7 "${rawName}: alias ukrywa, jaki program zostanie uruchomiony - wywolaj program jego nazwa" }
    if ($name -eq 'new-object') { return Get-NewObjectDenyReason -CommandAst $CommandAst -Context $Context }
    if ($writeCmdlets.ContainsKey($name) -or (Test-WriteVerbCmdlet -Name $name)) { return Get-WriteCmdletDenyReason -CommandAst $CommandAst -Name $name -Context $Context }
    $arguments = Get-ProgramArguments -CommandAst $CommandAst -Context $Context -KeepDynamicNames:($name -in $programsWithOutputPaths)
    return Get-ProgramDenyReason -Name $name -Arguments $arguments -Context $Context
}

# Tekst, ktory metoda wykona jako kod: blok skryptu jest w drzewie, staly napis
# rozbieramy, a dynamiczny odrzucamy.
function Get-CodeArgumentDenyReason {
    param([Ast]$Argument, [hashtable]$Context, [string]$Where)
    if ($Argument -is [ScriptBlockExpressionAst]) { return $null }
    $text = Get-StaticValue -Expression $Argument -Context $Context
    return Get-NestedScriptDenyReason -Text $text -BaseDirectory $Context.Base -Context $Context -Where $Where
}

# Argumenty wywolania metody. Bez argumentow parser daje $null, a @($null) to
# jeden argument - .Delete() wygladalby wtedy jak .Delete($cos).
function Get-MethodArguments {
    param([InvokeMemberExpressionAst]$CallAst)
    if ($null -eq $CallAst.Arguments) { return , @() }
    return , @($CallAst.Arguments)
}

function Get-StaticMethodDenyReason {
    param([InvokeMemberExpressionAst]$CallAst, [hashtable]$Context)
    $typeName = Get-StaticTypeName -Expression $CallAst.Expression
    $writeMethods = $staticWriteMethods[$typeName]
    if ($CallAst.Member -isnot [StringConstantExpressionAst]) {
        if ($writeMethods) { return Format-Denial 5 "$(Format-Element $CallAst): nazwa metody w zmiennej" }
        return $null
    }
    $method = $CallAst.Member.Value
    $arguments = Get-MethodArguments -CallAst $CallAst
    if ($writeMethods) {
        # [IO.Directory]::Delete(katalog, $true) usuwa cale drzewo.
        if ($typeName -eq 'System.IO.Directory' -and $method -eq 'Delete' -and $arguments.Count -ge 2 -and
            (Get-StaticValue -Expression $arguments[1] -Context $Context) -ne 'False') {
            return Format-Denial 4 "[$typeName]::Delete(..., `$true): usuwa cale drzewo katalogow"
        }
        if ($method -eq 'CreateSymbolicLink') { return Format-LinkDenial -What "[$typeName]::$method()" }
        foreach ($pattern in $writeMethods.Keys) {
            if ($method -notlike $pattern) { continue }
            foreach ($position in $writeMethods[$pattern]) {
                if ($position -ge $arguments.Count) { continue }
                $path = Get-StaticPathValue -Expression $arguments[$position] -Context $Context
                $reason = Get-WritePathDenyReason -Path $path -Context $Context -What "[$typeName]::$method()"
                if ($reason) { return $reason }
            }
            return $null
        }
        return $null
    }
    switch ($typeName) {
        'System.Environment' {
            if ($method -ne 'SetEnvironmentVariable' -or $arguments.Count -eq 0) { return $null }
            $variable = Get-StaticValue -Expression $arguments[0] -Context $Context
            if ($null -eq $variable -or (Test-ProtectedEnvironmentName -Name $variable)) {
                return Format-Denial 6 "[Environment]::SetEnvironmentVariable($variable): zmienna zmienia uruchamiany program albo jego konfiguracje"
            }
        }
        'System.Diagnostics.Process' {
            if ($method -ne 'Start') { return $null }
            # Start(program, argumenty) jak Start-Process; ProcessStartInfo z innego miejsca - nieznane.
            $program = if ($arguments.Count -ge 1) { Get-StaticValue -Expression $arguments[0] -Context $Context } else { $null }
            if ($null -eq $program) { return Format-Denial 7 '[Diagnostics.Process]::Start(): program w zmiennej albo obiekcie - podaj go doslownie' }
            $words = if ($arguments.Count -ge 2) {
                $text = Get-StaticValue -Expression $arguments[1] -Context $Context
                if ($null -eq $text) { , @($null) } else { Split-CommandLine -Text $text }
            } else { , @() }
            $reason = Get-ProgramDenyReason -Name (Get-NormalizedCommandName -Name $program -AsProgram) -Arguments $words -Context $Context
            if ($reason) { return "$reason (w [Diagnostics.Process]::Start)" }
        }
        'System.Management.Automation.ScriptBlock' {
            if ($method -eq 'Create' -and $arguments.Count -ge 1) {
                return Get-CodeArgumentDenyReason -Argument $arguments[0] -Context $Context -Where '[scriptblock]::Create'
            }
        }
    }
    return $null
}

function Get-MethodCallDenyReason {
    param([InvokeMemberExpressionAst]$CallAst, [hashtable]$Context)
    if ($CallAst.Static) { return Get-StaticMethodDenyReason -CallAst $CallAst -Context $Context }
    if ($CallAst.Member -isnot [StringConstantExpressionAst]) { return $null }
    $method = $CallAst.Member.Value
    $arguments = Get-MethodArguments -CallAst $CallAst
    if ($method -eq 'CreateAsSymbolicLink') { return Format-LinkDenial -What ".$method()" }
    # DirectoryInfo.Delete($true) usuwa cale drzewo; Delete() bez argumentu - jeden element.
    if ($method -eq 'Delete' -and $arguments.Count -ge 1 -and (Get-StaticValue -Expression $arguments[0] -Context $Context) -ne 'False') {
        return Format-Denial 4 "$(Format-Element $CallAst): usuwa cale drzewo katalogow"
    }
    if ($method -in $codeFromTextMethods -and $arguments.Count -ge 1) {
        return Get-CodeArgumentDenyReason -Argument $arguments[0] -Context $Context -Where ".$method()"
    }
    return $null
}

function Get-RedirectionDenyReason {
    param([FileRedirectionAst]$RedirectionAst, [hashtable]$Context)
    $target = $RedirectionAst.Location
    if ($target -is [VariableExpressionAst] -and $target.VariablePath.UserPath -eq 'null') { return $null }
    $path = Get-StaticPathValue -Expression $target -Context $Context
    return Get-WritePathDenyReason -Path $path -Context $Context -What 'przekierowanie >'
}

# Zmienna, do ktorej polecenie przypisuje: chroniona zmienna srodowiska
# (kategoria 6) albo zmienna na dysku alias: lub function: - ${alias:g} = 'git'
# dziala jak Set-Alias, a ${function:x} = 'tekst' robi z napisu kod (kategoria 7).
function Get-AssignedVariableDenyReason {
    param([VariableExpressionAst]$VariableAst)
    $drive = $VariableAst.VariablePath.DriveName
    if ($drive -in @('alias', 'function')) {
        return Format-Denial 7 "$(Format-Element $VariableAst): podstawia pod nazwe polecenia inny program albo kod z napisu"
    }
    if ($drive -eq 'env' -and (Test-ProtectedEnvironmentName -Name $VariableAst.VariablePath.UserPath.Split(':')[-1])) {
        return Format-Denial 6 "$(Format-Element $VariableAst): zmienna zmienia uruchamiany program albo jego konfiguracje"
    }
    return $null
}

# Zmienne po lewej stronie przypisania: takze +=, przypisanie wielokrotne
# ($a, $env:PATH = ...) i z rzutowaniem ([string]$env:PATH = ...).
function Get-AssignmentDenyReason {
    param([AssignmentStatementAst]$AssignmentAst)
    foreach ($variable in $AssignmentAst.Left.FindAll({ $args[0] -is [VariableExpressionAst] }, $true)) {
        $reason = Get-AssignedVariableDenyReason -VariableAst $variable
        if ($reason) { return $reason }
    }
    return $null
}

# foreach ($env:PATH in ...) przypisuje zmienna petli tak samo jak "=".
function Get-ForEachStatementDenyReason {
    param([ForEachStatementAst]$ForEachAst)
    return Get-AssignedVariableDenyReason -VariableAst $ForEachAst.Variable
}

function Get-NodeDenyReason {
    param([Ast]$Node, [hashtable]$Context)
    switch ($Node.GetType().Name) {
        'CommandAst' { return Get-CommandDenyReason -CommandAst $Node -Context $Context }
        'InvokeMemberExpressionAst' { return Get-MethodCallDenyReason -CallAst $Node -Context $Context }
        'FileRedirectionAst' { return Get-RedirectionDenyReason -RedirectionAst $Node -Context $Context }
        'AssignmentStatementAst' { return Get-AssignmentDenyReason -AssignmentAst $Node }
        'ForEachStatementAst' { return Get-ForEachStatementDenyReason -ForEachAst $Node }
    }
    return $null
}

# Powod odmowy dla tekstu polecenia PowerShella albo $null. Przeglada wszystkie
# wezly drzewa, takze bloki skryptu, ktore "tylko leza" - moga zostac wywolane.
function Get-ScriptDenyReason {
    param([string]$Script, [string]$WorkingDirectory, [int]$Depth)
    $tokens = $null
    $parseErrors = $null
    $ast = [Parser]::ParseInput($Script, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors.Count -gt 0) {
        $firstError = $parseErrors[0]
        return Format-Denial 9 "$($firstError.ErrorId), linia $($firstError.Extent.StartLineNumber)"
    }
    $context = @{ Base = Get-RelativePathBase -Ast $ast -WorkingDirectory $WorkingDirectory; Depth = $Depth }
    Get-ConstantVariables -Ast $ast -Context $context
    foreach ($node in $ast.FindAll({ $true }, $true)) {
        $reason = Get-NodeDenyReason -Node $node -Context $context
        if ($reason) { return $reason }
    }
    return $null
}

function Get-WriteModeDenyReason {
    param([string]$CommandLine, [string]$WorkingDirectory)
    return Get-ScriptDenyReason -Script $CommandLine -WorkingDirectory $WorkingDirectory -Depth 0
}

# ============================================================================
# Tryb bez WORKER_RUN_ACCESS=write: lista zakazanych wzorcow tekstowych
# ============================================================================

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

# ============================================================================
# Narzedzia zapisu plikow: kontrola sciezki docelowej (oba tryby)
# ============================================================================

# agy 1.4.x przemianowal narzedzia: w hookach i transkryptach zapis to
# "write_file", edycja "edit_file" (oba z polem "Path"; zmierzone 2026-11-02),
# a nazwy z listy "tools" zdarzenia "init" (write_to_file, ...) sa tylko
# wyswietlane. Stare nazwy zostaja na wypadek powrotu.
$writeTools = @('write_file', 'edit_file', 'write_to_file', 'replace_file_content', 'multi_replace_file_content', 'sed_file', 'notebook_edit')

# 'TargetFile' zmierzone na zywo dla write_to_file, 'Path' dla write_file i
# edit_file. Reszta to prawdopodobne nazwy pola dla narzedzi tej samej rodziny;
# gdy zadna nie pasuje, decyzja jest deny zamiast zgadywania.
$pathArgKeys = @('TargetFile', 'AbsolutePath', 'FilePath', 'TargetPath', 'Path', 'path', 'file_path', 'target_file', 'absolute_path')

# ============================================================================
# Decyzja, wyjscie i dziennik
# ============================================================================

$defaultLogPath = 'C:\Users\Damian\.gemini\config\hooks\dtcode-guard.log'
$maxLogBytes = 5MB

function New-Decision {
    param([string]$Decision, [string]$Reason, [string]$LogLine)
    return @{ Decision = $Decision; Reason = $Reason; LogLine = $LogLine }
}

function Get-RunCommandDecision {
    param([string]$CommandLine, [string]$WorkingDirectory)
    if ($env:WORKER_RUN_ACCESS -eq 'write') {
        $denyReason = Get-WriteModeDenyReason -CommandLine $CommandLine -WorkingDirectory $WorkingDirectory
        $reasonPrefix = 'dtcode-guard (tryb write)'
    }
    else {
        $denyReason = $null
        foreach ($segment in (Get-CommandSegments -CommandLine $CommandLine)) {
            $denyReason = Test-DangerousSegment -Segment $segment
            if ($denyReason) { break }
        }
        $reasonPrefix = 'dtcode-guard'
    }

    if ($denyReason) {
        return New-Decision -Decision 'deny' -Reason "${reasonPrefix}: $denyReason" -LogLine "CommandLine='$CommandLine' -> deny ($denyReason)"
    }
    return New-Decision -Decision 'ask' -LogLine "CommandLine='$CommandLine' -> ask (oddane zwyklemu mechanizmowi uprawnien)"
}

# run_workflow uruchamia skrypt Pythona (podany w Script albo w pliku ScriptPath),
# ktory moze startowac agentow agy. W trybie write przechodzi jak python -c;
# wywolania narzedzi z tych agentow i z call_tool znow przechodza przez hooki.
# "ask" w kazdym trybie zostawia dotychczasowe zachowanie poza trybem write.
function Get-WorkflowDecision {
    param($ToolArgs)
    $scriptPath = $null
    $script = $null
    if ($ToolArgs -and $ToolArgs.PSObject.Properties['ScriptPath']) { $scriptPath = $ToolArgs.ScriptPath }
    if ($ToolArgs -and $ToolArgs.PSObject.Properties['Script']) { $script = $ToolArgs.Script }
    return New-Decision -Decision 'ask' -LogLine "tool=run_workflow ScriptPath='$scriptPath' Script='$script' -> ask (kod Pythona workflow, jak python -c)"
}

function Get-WriteToolDecision {
    param([string]$ToolName, $ToolArgs)
    $foundPath = $null
    if ($ToolArgs) {
        foreach ($key in $pathArgKeys) {
            $prop = $ToolArgs.PSObject.Properties[$key]
            if ($prop -and $prop.Value -is [string] -and $prop.Value) {
                $foundPath = $prop.Value
                break
            }
        }
    }

    if (-not $foundPath) {
        return New-Decision -Decision 'deny' -Reason "dtcode-guard: nie udalo sie ustalic sciezki docelowej dla $ToolName - fail closed" -LogLine "tool=$ToolName brak rozpoznanej sciezki w args -> deny (fail closed)"
    }
    if (-not (Test-PathAllowedForWrite -Path $foundPath)) {
        return New-Decision -Decision 'deny' -Reason "dtcode-guard: zapis poza D:\projects\DTCode i %TEMP% ($foundPath)" -LogLine "tool=$ToolName path='$foundPath' -> deny (poza D:\projects\DTCode i TEMP)"
    }
    return New-Decision -Decision 'ask' -LogLine "tool=$ToolName path='$foundPath' -> ask (oddane zwyklemu mechanizmowi uprawnien)"
}

function Get-GuardDecision {
    param([string]$RawInput)
    if ([string]::IsNullOrWhiteSpace($RawInput)) { throw 'puste stdin' }
    $payload = $RawInput | ConvertFrom-Json -ErrorAction Stop

    $toolCall = $null
    $toolName = $null
    $toolArgs = $null
    if ($payload.PSObject.Properties['toolCall']) { $toolCall = $payload.toolCall }
    if ($toolCall -and $toolCall.PSObject.Properties['name']) { $toolName = $toolCall.name }
    if ($toolCall -and $toolCall.PSObject.Properties['args']) { $toolArgs = $toolCall.args }

    # Katalog roboczy narzedzia (sciezki wzgledne i dziennik): Cwd w argumentach,
    # jesli agy go poda, a inaczej cwd agenta ze wspolnych pol JSON-u.
    $script:workingDirectory = $null
    if ($toolArgs -and $toolArgs.PSObject.Properties['Cwd']) { $script:workingDirectory = $toolArgs.Cwd }
    elseif ($payload.PSObject.Properties['cwd']) { $script:workingDirectory = $payload.cwd }

    if ($toolName -eq 'run_command') {
        $commandLine = $null
        if ($toolArgs -and $toolArgs.PSObject.Properties['CommandLine']) { $commandLine = $toolArgs.CommandLine }
        if ($null -eq $commandLine) {
            return New-Decision -Decision 'deny' -Reason 'dtcode-guard: brak CommandLine w wywolaniu run_command' -LogLine "brak CommandLine w payloadzie (tool=$toolName) -> deny"
        }
        return Get-RunCommandDecision -CommandLine $commandLine -WorkingDirectory $script:workingDirectory
    }
    if ($toolName -eq 'run_workflow') {
        return Get-WorkflowDecision -ToolArgs $toolArgs
    }
    if ($toolName -in $writeTools) {
        return Get-WriteToolDecision -ToolName $toolName -ToolArgs $toolArgs
    }
    # Matcher w hooks.json ogranicza narzedzia, ktore tu trafiaja; gdyby kiedys
    # dolaczyc szerszy matcher, nieznane narzedzie tez dostaje deny.
    return New-Decision -Decision 'deny' -Reason "dtcode-guard: nierozpoznane narzedzie '$toolName'" -LogLine "nierozpoznane narzedzie '$toolName' w dtcode-guard -> deny (fail closed)"
}

# Jedna linia JSON na stdout. EscapeNonAscii: powod cytuje fragment polecenia,
# a agy wywraca sie na znakach spoza ASCII w zlej stronie kodowej.
function Write-Decision {
    param([string]$Decision, [string]$Reason)
    $obj = [ordered]@{ decision = $Decision }
    if ($Reason) { $obj['reason'] = $Reason }
    [Console]::Out.Write(($obj | ConvertTo-Json -Compress -EscapeHandling EscapeNonAscii))
}

# Dziennik decyzji, "best effort": blad zapisu nigdy nie zmienia decyzji, bo ta
# jest juz wypisana. Kazdy wpis ma tryb (access=) i katalog roboczy (cwd=).
# Powyzej 5 MB plik przechodzi w dtcode-guard.log.1 (poprzedni .1 jest
# nadpisywany). DTCODE_GUARD_LOG zmienia sciezke (testy).
function Write-GuardLog {
    param([string]$Line, [string]$WorkingDirectory)
    try {
        $logPath = if ($env:DTCODE_GUARD_LOG) { $env:DTCODE_GUARD_LOG } else { $defaultLogPath }
        $logFile = [System.IO.FileInfo]::new($logPath)
        if ($logFile.Exists -and $logFile.Length -gt $maxLogBytes) {
            Move-Item -LiteralPath $logPath -Destination "$logPath.1" -Force
        }
        $stamp = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
        $access = if ($env:WORKER_RUN_ACCESS) { $env:WORKER_RUN_ACCESS } else { '(brak)' }
        $cwd = if ($WorkingDirectory) { "'$WorkingDirectory'" } else { '(brak)' }
        Add-Content -LiteralPath $logPath -Value "$stamp access=$access cwd=$cwd $Line" -Encoding utf8
    }
    catch {
        # Dziennik nie moze wplynac na decyzje, ktora juz poszla do agy.
    }
}

$workingDirectory = $null
try {
    # agy wysyla JSON w UTF-8; [Console]::In dekodowalby go strona kodowa konsoli.
    $stdinReader = [System.IO.StreamReader]::new([Console]::OpenStandardInput(), [System.Text.UTF8Encoding]::new($false))
    $result = Get-GuardDecision -RawInput $stdinReader.ReadToEnd()
}
catch {
    $result = New-Decision -Decision 'deny' -Reason 'dtcode-guard: blad hooka' -LogLine "WYJATEK: $($_.Exception.Message)"
}
Write-Decision -Decision $result.Decision -Reason $result.Reason
Write-GuardLog -Line $result.LogLine -WorkingDirectory $workingDirectory
