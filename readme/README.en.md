<div align="center">
<img src="../resources/logo.svg" width="104" height="104" alt="karamaExplorer K and graph logo">

# karamaExplorer

**A local Windows task manager with processes, performance and system controls.**

[Setup](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer-setup.exe) · [Portable ZIP](https://github.com/supertart/karamaExplorer/releases/download/v0.9.2-karama.3/karamaExplorer-portable-x64.zip) · [Installation](../INSTALL.en.md) · [Русский](../README.md) · [Privacy](../PRIVACY.md)

Windows 10 / 11 · x64 · Rust + GPUI · AGPL-3.0-or-later
</div>

karamaExplorer is a Windows task manager and resource monitor. Explore system load, find processes, inspect connections, and manage services and startup items.

![karamaExplorer processes, using demonstration data](../media/screenshots/processes-dark.png)

Screenshots are captured from the running app with fictional fixture data. They do not show the maintainer's programs, connections or hardware.

## Features

- App groups, process tree and list, search, sorting and process details.
- CPU, memory, disk, network and GPU graphs, with readings available through Windows and installed drivers.
- Optional CPU temperatures, voltages, memory and motherboard sensors on supported hardware through embedded PawnIO 2.2.0.
- Process termination, suspension, priorities, task launching and diagnostic information.
- Connections, addresses, ports and per-process traffic where Windows permissions allow.
- Services, startup items and supported scheduled tasks.
- Optional local history, enabled explicitly by the user.
- Per-program rules, tray, desktop and taskbar monitors.
- Optional **Ctrl+Shift+Esc** Task Manager replacement, with a separate recovery component.
- Light/dark themes, scaling preferences and 14 interface languages.

[ screenshot gallery ](../media/README.md)

## Privacy and updates

Process, hardware, connection and resource information is processed locally. The app does not send the developer your application list, usage history or computer data. There is no usage telemetry or automatic crash-report upload.

History stays on your computer and records only after explicit opt-in. Close-to-tray and the extra global hotkey are off by default. **Updates are installed manually from this repository:** you choose and run each release. See the [privacy policy](../PRIVACY.md).

## Run and integrate

Choose a manual portable download, the PowerShell installation command, or the EXE setup wizard. See [installation instructions](../INSTALL.en.md) for all three options, updates and removal.

The official signed PawnIO 2.2.0 package by namazso is embedded in the EXE. Hardware sensors require no additional component downloads. Setup offers an optional unchecked driver component; both installed and portable apps ask before enabling sensors and request administrator permission when needed. The shared driver is kept when karamaExplorer is removed.

Download the portable x64 EXE, optionally verify it against the release's `SHA256SUMS.txt`, and run it from a permanent folder. The executable needs neither Rust nor Node.js. The build is experimental and unsigned.

Target platforms are Windows 10 22H2 and Windows 11 x64. Actual runtime validation was performed on Windows 10 Pro 22H2 x64; other OS versions, accounts and ARM64 were not validated.

To replace Task Manager, open **Settings → Permissions**, install/enable the privileged service, then enable Task Manager replacement. These explicit actions require administrator approval. Protected components live in `C:\Program Files\karamaExplorer Privileged`; the Windows taskmgr.exe file is not overwritten.

Restore the native manager in the app, or run `argus-taskmgr-recover.exe` in that protected folder. The recovery executable works without the app window or service. Installation, real shortcut activation, single-instance reopening, restore and re-enable were actually checked; reboot/login was not tested.

## Build

Use Rust 1.100+ MSVC and Visual Studio C++ Build Tools with Windows SDK. Node.js is needed only for optional checks/icon generation. Tools are not downloaded automatically.

```powershell
.\build-fork.ps1 -Mode release -OutputDirectory 'D:\Builds\karamaExplorer'
.\build-fork.ps1 -Mode check -OutputDirectory 'D:\Builds\karamaExplorer'
.\build-fork.ps1 -Mode test -OutputDirectory 'D:\Builds\karamaExplorer'
node scripts/i18n.mjs
node --test scripts/tests/local-only.test.mjs
```

The default output location is `F:\Development\Builds\karamaExplorer`; override it as shown. `-Offline` requires a populated Cargo cache.

## Project and license

[Review scope](../VERIFICATION.md) · [Contributing](../.github/CONTRIBUTING.md) · [Issues](https://github.com/supertart/karamaExplorer/issues/new/choose)

Includes code from Argus commit `44461ebd2980238940e4406cdfa9691e69db6ed2`. Original contributor attribution, [AGPL-3.0-or-later](../LICENSE) and [third-party notices](../THIRD-PARTY-NOTICES.txt) are preserved. Inherited docs and old translations are reference archives. Current instructions are this page, the main README and INSTALL.md. Upstream performance claims are not measurements of karamaExplorer.
