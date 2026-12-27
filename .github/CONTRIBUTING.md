# Contributing to karamaExplorer

Use an issue for a reproducible bug or a focused feature proposal. English and Russian reports and contributions are welcome. Keep changes small and preserve the local handling of user data.

## Build and verify

Follow the [English installation guide](../INSTALL.en.md) ([Русский](../INSTALL.md)) for user installation and the [main README](../README.md) for source builds. Build outputs belong outside the repository. The build script accepts `-OutputDirectory`.

Run checks relevant to the change. UI changes should include captures from an isolated test profile using fictional data; `tools/window-probe/steps/karama-showcase.json` is the public-gallery recipe. Do not commit real process lists, command lines, addresses, user paths, diagnostic logs, memory dumps or credentials.

The installer is built with NSIS 3.13 using `node scripts/package-karama.mjs --binary <release-exe> --output <setup-exe> --nsis <makensis.exe>`. The installer embeds the EXE; verify install, reinstall, uninstall and recovery before publishing.

On Windows, `powershell -NoProfile -File scripts/tests/install-script.test.ps1` checks checksum/input failure paths with simulated HTTP and process launch. These supplemental checks do not replace installation tests on the built setup executable.

## Scope and license

Explain the need and permission boundary for privileged behavior. Changes to startup, service installation or Task Manager replacement must remain explicit user actions. Do not introduce telemetry or automatic data uploads.

Preserve AGPL-3.0-or-later licensing, original contributor attribution and third-party notices. Use Conventional Commits and include concise validation notes in pull requests. Inherited documentation under `docs/` and old translated contribution pages is reference material; current product behavior is documented in the main README, INSTALL.md and PRIVACY.md.
