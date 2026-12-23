param(
    [string]$Version='v0.9.2-karama.3',
    [string]$InstallDirectory='',
    [switch]$DesktopShortcut,
    [switch]$InstallPawnIO
)
$ErrorActionPreference='Stop'
if($Version -notmatch '^v[0-9]+\.[0-9]+\.[0-9]+-karama\.[0-9]+$'){
    throw 'Invalid release tag. Expected v0.9.2-karama.3 format.'
}
if(-not [Environment]::Is64BitOperatingSystem){throw '64-bit Windows is required.'}
if($InstallDirectory){
    if(-not [IO.Path]::IsPathRooted($InstallDirectory) -or $InstallDirectory.IndexOfAny([char[]]@([char]34,[char]10,[char]13)) -ge 0){
        throw 'InstallDirectory must be an absolute Windows path without quotes or newlines.'
    }
    $InstallDirectory=[IO.Path]::GetFullPath($InstallDirectory)
}
$base="https://github.com/supertart/karamaExplorer/releases/download/$Version"
$stage=Join-Path ([IO.Path]::GetTempPath()) ('karamaExplorer-install-'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
$setup=Join-Path $stage 'karamaExplorer-setup.exe'
$sums=Join-Path $stage 'SHA256SUMS.txt'
$setupLock=$null
try {
    [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -UseBasicParsing -Uri ($base+'/SHA256SUMS.txt') -OutFile $sums
    $checksumLines=@(Get-Content -LiteralPath $sums | Where-Object {$_ -match '^[a-fA-F0-9]{64}\s+\*?karamaExplorer-setup\.exe\s*$'})
    if($checksumLines.Count -ne 1){throw 'The release must contain one SHA-256 entry for the installer.'}
    $expected=($checksumLines[0] -split '\s+')[0]
    Invoke-WebRequest -UseBasicParsing -Uri ($base+'/karamaExplorer-setup.exe') -OutFile $setup
    # Keep the verified file read-locked until setup exits, preventing replacement
    # between verification and the administrator launch.
    $setupLock=[IO.File]::Open($setup,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
    $actual=(Get-FileHash -InputStream $setupLock -Algorithm SHA256).Hash
    if(-not [string]::Equals($actual,$expected,[StringComparison]::OrdinalIgnoreCase)){
        throw 'Installer SHA-256 mismatch. The installer was not started.'
    }
    Write-Output "Verified karamaExplorer $Version installer."
    $arguments=@('/S')
    if($DesktopShortcut){$arguments+='/DESKTOP'}
    # This explicit switch consents to the optional shared hardware sensor driver.
    if($InstallPawnIO){$arguments+='/PAWNIO'}
    # NSIS requires /D to be the last argument; spaces are part of its path.
    if($InstallDirectory){$arguments+=('/D='+$InstallDirectory)}
    $start=@{FilePath=$setup;ArgumentList=$arguments;Wait=$true;PassThru=$true;WindowStyle='Hidden'}
    $identity=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if(-not $identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){$start.Verb='RunAs'}
    $process=Start-Process @start
    if($process.ExitCode -ne 0){throw "Installer failed with exit code $($process.ExitCode)."}
    Write-Output 'karamaExplorer is installed. Open it from the Start menu.'
} finally {
    if($setupLock){$setupLock.Dispose()}
    # Remove only this invocation's two known download files; keep unknown files.
    Remove-Item -LiteralPath $setup,$sums -Force -ErrorAction SilentlyContinue
    try {[IO.Directory]::Delete($stage,$false)} catch {}
}
