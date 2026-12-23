# Supplemental boundary checks: HTTP and process launch are simulated here.
# Real setup install/reinstall/uninstall is validated separately on Windows.
$ErrorActionPreference='Stop'
$root=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$installer=[scriptblock]::Create([IO.File]::ReadAllText((Join-Path $root 'install.ps1')))
$fixture=[Text.Encoding]::ASCII.GetBytes('non-executable installer test fixture')
$algorithm=[Security.Cryptography.SHA256]::Create()
try {$fixtureHash=([BitConverter]::ToString($algorithm.ComputeHash($fixture))).Replace('-','').ToLowerInvariant()} finally {$algorithm.Dispose()}
$script:Case=''
$script:Launches=0
$script:Requests=0
$script:DownloadedFile=''
$script:LaunchArguments=@()
function Invoke-WebRequest {
    param([switch]$UseBasicParsing,[string]$Uri,[string]$OutFile)
    $script:Requests++
    if($Uri -notlike 'https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/*'){throw 'Unexpected download URL'}
    if($Uri.EndsWith('/SHA256SUMS.txt')){
        $line=$fixtureHash+'  karamaExplorer-setup.exe'
        if($script:Case -eq 'mismatch'){$line=('0'*64)+'  karamaExplorer-setup.exe'}
        if($script:Case -eq 'missing'){$line=$fixtureHash+'  other.exe'}
        if($script:Case -eq 'duplicate'){$line+="`n"+$line}
        [IO.File]::WriteAllText($OutFile,$line,[Text.Encoding]::ASCII)
    } elseif($Uri.EndsWith('/karamaExplorer-setup.exe')) {
        [IO.File]::WriteAllBytes($OutFile,$fixture)
        $script:DownloadedFile=$OutFile
    } else {throw 'Unexpected asset'}
}
function Start-Process {
    param([string]$FilePath,[string[]]$ArgumentList,[switch]$Wait,[switch]$PassThru,[string]$WindowStyle,[string]$Verb)
    $script:Launches++
    $script:LaunchArguments=$ArgumentList
    [pscustomobject]@{ExitCode=0}
}
$results=@()
foreach($case in @('valid','driver-opt-in','mismatch','missing','duplicate','invalid-version','invalid-directory')){
    $script:Case=$case
    $script:Launches=0
    $script:Requests=0
    $script:DownloadedFile=''
    $parameters=@{Version='v0.9.2-karama.3'}
    if($case -eq 'valid'){$parameters.InstallDirectory='D:\Apps\Name With Space';$parameters.DesktopShortcut=$true}
    if($case -eq 'driver-opt-in'){$parameters.InstallPawnIO=$true}
    if($case -eq 'invalid-version'){$parameters.Version='../unexpected'}
    if($case -eq 'invalid-directory'){$parameters.InstallDirectory='relative-folder'}
    $failed=$false
    try { $null=& $installer @parameters } catch {$failed=$true}
    if($case -eq 'valid'){
        if($failed-or $script:Launches -ne 1-or $script:Requests -ne 2){throw 'Valid release did not reach one verified launch'}
        if($script:LaunchArguments[-1] -ne '/D=D:\Apps\Name With Space'-or '/S' -notin $script:LaunchArguments-or '/DESKTOP' -notin $script:LaunchArguments){throw 'Installer arguments were not preserved'}
        if('/PAWNIO' -in $script:LaunchArguments){throw 'Default installation opted in to a driver'}
    } elseif($case -eq 'driver-opt-in'){
        if($failed-or $script:Launches -ne 1-or '/PAWNIO' -notin $script:LaunchArguments){throw 'Explicit driver selection was lost'}
    } else {
        if(-not$failed-or $script:Launches){throw "Unsafe launch for $case"}
        if($case -like 'invalid-*'-and $script:Requests){throw 'Invalid input reached the network'}
    }
    if($script:DownloadedFile-and(Test-Path -LiteralPath $script:DownloadedFile)){throw 'Downloaded fixture was not cleaned'}
    $results+=[pscustomobject]@{Case=$case;Passed=$true}
}
$results|ConvertTo-Json
