**English** · [Русский](README.ru.md)

<div align="center">
  <img src="resources/logo.svg" width="104" height="104" alt="karamaExplorer K and performance graph logo">

# karamaExplorer

**An open-source Windows task manager and resource monitor that keeps your data local.**

[Download](#download-and-install) · [Installation guide](INSTALL.en.md) · [Screenshots](media/README.en.md) · [Privacy](PRIVACY.md#english) · [Report a bug](https://github.com/supertart/karamaExplorer/issues/new/choose)

Windows 10 / 11 · x64 · Rust + GPUI · AGPL-3.0-or-later
</div>

Explore CPU and GPU load, inspect processes and network connections, and manage services and startup apps. Use karamaExplorer as a resource monitor or make it your **Ctrl+Shift+Esc Task Manager replacement**, with a separate recovery tool.

![karamaExplorer Windows task manager: processes and resource graphs in English, using fictional data](media/screenshots/en/processes-dark.png)

*Screenshots come from the running app with fictional demonstration data. English is included among 14 interface languages.*

## Download and install

The current release is **0.9.2+karamaExplorer.3 — Beta**, for Windows 10 22H2 / Windows 11 x64. The application is currently unsigned. Actual runtime checks were performed on Windows 10 Pro 22H2 x64; see [verification notes](VERIFICATION.en.md) for the tested scope.

| Option | Download or instructions |
|---|---|
| Setup wizard | [Download karamaExplorer-setup.exe](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer-setup.exe) |
| Portable app | [Download the ZIP](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer-portable-x64.zip), extract it and run `karamaExplorer.exe`; or download the [standalone EXE](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer.exe) |
| PowerShell | Run the command below; the script checks the setup file's SHA-256 before installation |

```powershell
& ([scriptblock]::Create((Invoke-RestMethod 'https://raw.githubusercontent.com/supertart/karamaExplorer/v0.9.2-karama.3/install.ps1')))
```

[Release notes and all files](https://github.com/supertart/karamaExplorer/releases/tag/v0.9.2-karama.3) · [SHA-256 checksums](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/SHA256SUMS.txt) · [Install, update and uninstall](INSTALL.en.md)

Rust and Node.js are not needed to run the downloaded app. Setup requires administrator approval. A portable app can run with standard rights; some system actions require additional permissions. Task Manager replacement and hardware sensor installation are explicit user choices.

## Features

| Feature | What you can do |
|---|---|
| Process management | Browse app groups, a process tree or list; search, sort, inspect, terminate, suspend and change process priorities |
| Performance monitoring | Follow CPU, memory, disk, network and GPU graphs, with readings exposed by Windows and installed drivers |
| Network connections | Inspect addresses, ports and per-process traffic where Windows permissions allow |
| Services and startup | Manage services, startup items and supported scheduled tasks |
| Local performance history | Record resource usage and inspect active processes over a selected period; recording is off by default |
| Hardware sensors | Read supported CPU temperatures, voltages, memory and motherboard sensors through optional PawnIO 2.2.0 |
| Rules and monitors | Configure per-program rules, tray indicators, desktop monitors and taskbar monitors |
| Task Manager replacement | Open karamaExplorer with **Ctrl+Shift+Esc**, backed by a separate privileged service and recovery executable |
| Appearance and languages | Light and dark themes, scaling preferences and 14 interface languages, including English |

<table>
<tr>
<td><img src="media/screenshots/en/performance-dark.png" alt="English CPU performance graphs and supported sensor readings"><br>Performance</td>
<td><img src="media/screenshots/en/history-dark.png" alt="English local history with fictional samples after recording was enabled"><br>Optional local history</td>
</tr>
</table>

[Browse the English screenshot gallery →](media/README.en.md)

## Privacy, sensors and updates

Process, hardware, connection and resource information is processed **on your computer**. There is no usage telemetry or automatic crash-report upload. Diagnostic logs and user-created dumps stay local; review them before sharing. History records only after you turn it on. Read the [privacy policy in English](PRIVACY.md#english).

**Updates are manual:** choose a release from this repository and install it yourself. The PowerShell installation command downloads the selected setup file and checksums from GitHub.

The official signed **PawnIO 2.2.0 by namazso is embedded in the EXE**. Hardware sensor setup needs no additional component download. Its setup checkbox is optional and unchecked; the installed and portable apps explain its purpose and ask before enabling sensors. Signature and certificate-revocation validation use the local Windows trust cache and stop installation if validation cannot complete. Disabling sensors stops their polling. Uninstalling karamaExplorer keeps the shared PawnIO driver for other monitoring apps.

Sensor availability depends on the hardware and driver. A GPU can expose its core temperature without exposing a video-memory temperature. See [optional sensor setup](INSTALL.en.md#optional-hardware-sensors-pawnio) for permissions and recovery.

## Ctrl+Shift+Esc and recovery

Open **Settings → Permissions**, install or enable the privileged service, then enable Task Manager replacement. These actions require administrator approval. The Windows `taskmgr.exe` file is preserved; Windows redirects its launch through the protected karamaExplorer component.

To restore the native manager, use the app's recovery action or run `argus-taskmgr-recover.exe` from `C:\Program Files\karamaExplorer Privileged`. Recovery works without the app window or service. [Installation and recovery guide](INSTALL.en.md#task-manager-shortcut-and-recovery).

## Build from source

Use Windows, Rust 1.100+ with the MSVC toolchain, and Visual Studio C++ Build Tools with Windows SDK. Node.js is needed only for optional checks and icon generation. Build tools are not installed automatically.

```powershell
.\build-fork.ps1 -Mode release -OutputDirectory 'D:\Builds\karamaExplorer'
```

The output folder contains the EXE and Cargo target. Without `-OutputDirectory`, the default is `F:\Development\Builds\karamaExplorer`. Add `-Offline` only when the required dependencies are already cached.

```powershell
.\build-fork.ps1 -Mode check -OutputDirectory 'D:\Builds\karamaExplorer'
.\build-fork.ps1 -Mode test -OutputDirectory 'D:\Builds\karamaExplorer'
node scripts/i18n.mjs
node --test scripts/tests/local-only.test.mjs
```

## Help and contributions

[Report a bug or request a feature](https://github.com/supertart/karamaExplorer/issues/new/choose), or help improve an interface translation. **English and Russian reports are welcome.** Include the app version, Windows version and steps to reproduce; use redacted screenshots or fictional examples.

[Contributing](.github/CONTRIBUTING.md) · [Private vulnerability reporting](.github/SECURITY.md) · [Verification and known limitations](VERIFICATION.en.md)

## Credits and license

Includes code from [Argus](https://github.com/Ray-lea/Argus), commit `44461ebd2980238940e4406cdfa9691e69db6ed2` (v0.9.2). Original contributor attribution, [AGPL-3.0-or-later](LICENSE) and [third-party notices](THIRD-PARTY-NOTICES.txt) are preserved. The unchanged official PawnIO installer has separate redistribution terms documented with the bundled component.

Current product documentation is maintained in this README, [the Russian README](README.ru.md), the installation guides and privacy policy. Inherited `docs/`, `docs-en/` and older translations are reference archives. Performance claims from the original project are not measurements of karamaExplorer.
