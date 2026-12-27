# Install karamaExplorer

**English** · [Русский](INSTALL.md) · [Project overview](README.md)

Choose a portable download, a PowerShell command or the setup wizard. Download files only from [this repository's releases](https://github.com/supertart/karamaExplorer/releases). [Русская инструкция](INSTALL.md).

## Requirements

Windows 10 22H2 or Windows 11, x64. The finished app needs neither Rust nor Node.js. The portable app can run with standard rights; setup and command installation require administrator approval. Release executables are currently unsigned. Verify downloads against `SHA256SUMS.txt` from the same release when desired.

## Manual portable download

Download [karamaExplorer.exe](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer.exe), or extract [karamaExplorer-portable-x64.zip](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer-portable-x64.zip) into a permanent folder. Run the EXE and optionally create a shortcut. Settings and opt-in history live outside the executable's folder.

```powershell
Get-FileHash -LiteralPath '.\karamaExplorer.exe' -Algorithm SHA256
```

Compare the result with the matching filename in the release's checksum file.

## PowerShell command

Run this in Windows PowerShell 5.1 or later:

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://raw.githubusercontent.com/supertart/karamaExplorer/v0.9.2-karama.3/install.ps1')))
```

The [open installation script](install.ps1) downloads setup and checksums from that exact release, verifies SHA-256, then runs silent setup. Windows asks for administrator approval if needed. No execution policy is changed. Startup and Task Manager replacement are not enabled automatically.

Custom folder and desktop shortcut:

```powershell
$script = Invoke-RestMethod 'https://raw.githubusercontent.com/supertart/karamaExplorer/v0.9.2-karama.3/install.ps1'
& ([scriptblock]::Create($script)) -InstallDirectory 'D:\Apps\karamaExplorer' -DesktopShortcut
```

## Setup executable

Download [karamaExplorer-setup.exe](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer-setup.exe), run it, approve the administrator prompt and choose the installation folder and optional desktop shortcut. The default folder is `C:\Program Files\karamaExplorer`. The app is added to the Start menu and Windows installed-app list.

Setup embeds the program and licenses and performs no downloads. Silent setup uses `/S`; a custom `/D` directory must be the final argument:

```powershell
.\karamaExplorer-setup.exe /S /D=D:\Apps\karamaExplorer
```

## Optional hardware sensors: PawnIO

The official signed **PawnIO 2.2.0 by namazso** is embedded directly in `karamaExplorer.exe`. It supplies supported CPU temperatures, voltages, memory and motherboard sensors. No component is downloaded when it is installed. The original package signature, pinned SHA-256 and certificate revocation checks remain enforced.

Setup has an optional, unchecked **PawnIO 2.2.0: CPU and board sensors** component. Without selecting it, setup installs only karamaExplorer. Explicit silent opt-in is `karamaExplorer-setup.exe /S /PAWNIO`; keep `/D` last when choosing a folder. The PowerShell script's corresponding opt-in is `-InstallPawnIO`.

In both portable and installed apps, open **Settings → Permissions**, install/enable the privileged service, then turn on **Hardware sensors**. The app explains the driver and asks for confirmation before preparing it. Cancel leaves sensors off. Readings are enabled separately even if you selected driver installation during setup.

Signature validation uses the local Windows trust cache without retrieving certificates or revocation lists. Insufficient cache data stops setup with an error; check the system date and trusted Windows certificates. Legacy or foreign registrations are kept unchanged; a newer compatible driver is never downgraded. If Windows requests a restart, save your work and restart manually before enabling sensors again.

Hardware support varies by model. Disabling sensors stops their polling. Uninstalling karamaExplorer keeps the shared PawnIO driver for other hardware monitors. Remove it separately through Windows Apps if no longer needed.

## Task Manager shortcut and recovery

Open **Settings → Permissions**, install/enable the privileged service, then enable Task Manager replacement. These explicit actions require administrator rights. The protected launcher and recovery component live in `C:\Program Files\karamaExplorer Privileged`. The Windows `taskmgr.exe` file is not overwritten.

Restore the native manager in the app, or run `argus-taskmgr-recover.exe` in that protected folder and approve administrator access. The recovery component does not depend on the app window or service.

## Empty history graph

History recording is off by default. Enable **Settings → Data and history → Record history** to begin saving new samples. Earlier time periods cannot be reconstructed. Current resource graphs are available under **Performance** without enabling history recording.

## Update and uninstall

Updates are installed manually from this repository. Close karamaExplorer first. Replace the portable EXE or run the new release's setup/installation command. Setup also refreshes already configured protected components. Use the script and version tag from the selected release's own instructions.

Uninstall the installed app through Windows Settings or `uninstall.exe`. Setup's uninstaller restores Task Manager and removes related system components before deleting program files; maintenance failure aborts file removal. Settings and local history are kept.

For a portable copy, use the app's system-component cleanup first if you enabled privileged integration, then close and delete the EXE. Data cleanup is a separate choice.
