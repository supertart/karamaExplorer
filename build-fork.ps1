param([ValidateSet('check','test','release')][string]$Mode='release',[switch]$Offline,[string]$OutputDirectory='F:\Development\Builds\karamaExplorer')
$ErrorActionPreference='Stop'
$projectRoot=$PSScriptRoot
$buildRoot=[IO.Path]::GetFullPath($OutputDirectory)
$privateTools='F:\Development\Tools\karamaExplorer-rust'
if (Test-Path -LiteralPath (Join-Path $privateTools 'cargo\bin\cargo.exe')) {
  $env:RUSTUP_HOME=Join-Path $privateTools 'rustup'
  $env:CARGO_HOME=Join-Path $privateTools 'cargo'
  $env:PATH=(Join-Path $env:CARGO_HOME 'bin')+';'+$env:PATH
}
$env:CARGO_TARGET_DIR=Join-Path $buildRoot 'target'
$env:ARGUS_BUILD_METADATA='karamaExplorer.2'
New-Item -ItemType Directory -Force -Path $buildRoot | Out-Null
$common=@('--locked')
if ($Offline) { $common+='--offline' }
Push-Location -LiteralPath $projectRoot
try {
  if ($Mode -eq 'check') { & cargo check @common -p argus --bin argus }
  elseif ($Mode -eq 'test') { & cargo test @common -p argus-app --lib --test local_policy }
  else {
    & cargo build @common --release -p argus-service --bins
    if ($LASTEXITCODE -ne 0) { throw 'Helper build failed' }
    & cargo build @common --release -p argus --bin argus
    if ($LASTEXITCODE -eq 0) { Copy-Item -LiteralPath (Join-Path $env:CARGO_TARGET_DIR 'release\argus.exe') -Destination (Join-Path $buildRoot 'karamaExplorer.exe') }
  }
  if ($LASTEXITCODE -ne 0) { throw "Cargo exited with $LASTEXITCODE" }
} finally { Pop-Location }
