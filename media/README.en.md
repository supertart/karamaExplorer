# karamaExplorer screenshot gallery

**English** · [Русский](README.md) · [Project overview](../README.md)

These images are captured from the released app with its **English interface** and fictional demonstration data. They do not show the maintainer's process list, connections or hardware. History is shown after recording was explicitly enabled. Screenshots illustrate the interface; actual Windows test coverage is recorded separately in the [verification notes](../VERIFICATION.en.md).

## Processes

![Windows task manager process list, app groups and CPU, memory, disk, network and GPU graphs](screenshots/en/processes-dark.png)

## Performance

![CPU performance monitoring and supported hardware sensor readings](screenshots/en/performance-dark.png)

## Services

![Windows services, status and startup types](screenshots/en/services-dark.png)

## Startup

![Windows startup apps in the light theme](screenshots/en/startup-light.png)

## Network connections

![Per-process network connections with fictional addresses](screenshots/en/network-light.png)

## Local history

![Local performance history using fictional recorded samples](screenshots/en/history-dark.png)

## Settings

![Data and history settings with recording disabled](screenshots/en/settings-light.png)

## Hardware sensor consent

Before enabling sensors, the app names PawnIO 2.2.0, explains its purpose and asks for consent. Cancel keeps sensors off.

![English confirmation for optional PawnIO hardware sensors](screenshots/en/sensors-consent-dark.png)

## About

![karamaExplorer identity and application information](screenshots/en/about-light.png)

## Reproduce the gallery

Use the existing release EXE and window probe. The generator translates fictional Windows descriptions in the shared fixture; it does not read the computer's processes or change Windows settings.

```powershell
$env:CARGO_TARGET_DIR = 'D:\Builds\karamaExplorer\target'
node tools/window-probe/fixtures/karama-english.mjs 'D:\Builds\karamaExplorer\gallery-en.json'
node scripts/ui-shots.mjs karama-english-gallery tools/window-probe/steps/karama-showcase.json --fixture 'D:\Builds\karamaExplorer\gallery-en.json' --language en-US --executable <path-to-exe> --probe <path-to-window-probe>
```

The window probe is built with `cargo build --release -p argus-window-probe --features capture`. Captures use an isolated test profile, run without activating the window and retain the interface audit. The English sensor-consent image uses the separate `tools/window-probe/steps/karama-sensors.json` scenario with the same English fixture.
