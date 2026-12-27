# Verification scope

**English** · [Русский](VERIFICATION.md) · [Project overview](README.md)

These notes describe the existing **0.9.2+karamaExplorer.3 beta for Windows x64**. Runtime checks were performed on Windows 10 Pro 22H2, build 19045. This is a bounded source and behavior review, not a security certification or a guarantee that every environment is free of defects.

## Checks actually performed

| Scenario | Recorded result |
|---|---|
| MSVC release build | Built from source without dependency upgrades; build outputs in `F:\Development\Builds\karamaExplorer` |
| Application library | 158 tests passed; 12 system tests skipped |
| Service library | 339 tests passed; 27 system tests skipped |
| Settings save, import and reload | 3 checks passed; imports preserve the local sensor choice |
| Local application policy | 3 checks passed |
| Verification planner and module dependencies | 26 checks passed |
| Installation script | 7 supplemental checks covering checksums, invalid input and explicit PawnIO opt-in |
| Localization | Structure of 14 languages and 3,362 keys checked |
| Sensor consent | Installed and portable modes, cancel, repair confirmation, disabling, both themes, a narrow window and 125% scale checked across 14 languages |
| Embedded package | Unchanged official PawnIO 2.2.0; size and SHA-256 matched the author's publication; Authenticode signature valid |
| Offline trust validation | Real WinTrust validation succeeded with cache-only retrieval, whole-chain revocation checking and a read lock on the package |
| Setup without driver consent | Final `/S` setup updated the app and protected copies; an absent PawnIO driver remained absent |
| Explicit driver installation | After the owner's separate approval, `/S /PAWNIO` installed PawnIO 2.2.0; the driver ran without requiring a reboot on the tested computer |
| Invalid consent arguments | `/PAWNIO=false`, `/PAWNIO=0` and `/PAWNIOXYZ` rejected with code 87 before file writes; the helper also refuses without `--accept-pawnio` |
| Real CPU readings | The ordinary installed app displayed 47–49 °C and 6.5–8.8 W, without fixture data |
| Disabled state and restart | A saved disabled state showed the temperature as Off after restart; the shared driver remained running |
| Ordinary app runtime | 95-second observation, 144 polls: no own TCP/UDP endpoints or history files observed; exit code 0 |
| Driver setup runtime | No TCP connections observed in the monitored installer process family during 9 polls over approximately 7 seconds |
| Ctrl+Shift+Esc | The new protected app opened through the real shortcut; repeating it reused the same process |
| Setup lifecycle | Actual isolated install, reinstall and uninstall preserved an unrelated file, the running shared PawnIO and existing system integration |
| Read-locked installer | Setup ran while its verified file remained locked for reading |
| Microsoft Defender | Custom scans of the final EXE, setup and official PawnIO package completed with no detections in those scans |

The installation-script checks simulate HTTP responses and process launch while performing real file reads and checksum calculations. They supplement actual setup tests. Window-test mode intentionally suppresses real driver installation and sensor-setting operations: consent layout was tested separately from physical readings in the ordinary app.

History recording was tested on the preceding release with the real sampler: samples were written after opt-in, and writes stopped after disabling and restarting. That code did not change in `.3`; the earlier result is not counted as a new run.

## Published downloads

The release and its nine files were checked without authentication. GitHub's SHA-256 digests matched the local files. The release page, installation guide, sensor-consent image and all six download links returned HTTP 200.

The published PowerShell command was actually run in Windows PowerShell 5.1. The tagged script matched the reviewed source, downloaded setup, verified SHA-256 and updated the app. Main and protected EXE copies matched the release. No driver opt-in flag was passed; the existing shared PawnIO remained running and its driver file was unchanged. The sensor preference was preserved.

The portable ZIP was downloaded anonymously, checksum-verified and extracted. Its EXE matched the release and was actually started on an isolated profile, exiting with code 0. A Defender scan of the source archive completed without detections. Existing binary assets and version tags are preserved when documentation is translated.

## Images and interface

The [English gallery](media/README.en.md) uses fictional data. Checks cover processes, performance, services, startup, connections, history, settings and About. Logo layouts were checked in both themes, at 100/125/150% scale, in a narrow window and during onboarding. The Russian gallery completed without audit errors or focus violations, with 19 notes for intentional truncation of long user values. A separate English gallery run from the same released executable completed with no audit errors, no exceptions and 13 truncation notes; a fresh English sensor-consent run passed all 10 inspections with no audit findings. Neither run took foreground focus. Real computer screenshots are not published.

The installer component page was visually inspected: the full PawnIO name, purpose and shared-driver retention explanation were visible and its checkbox was clear. Actual installations used `/S`; the entire interactive wizard was not exercised.

Some error-card links to external help do not open. The general `error-help` scenario is therefore not counted as passed. Error display and the new sensor-repair consent and confirmation steps were checked separately.

## Modeled cases and limitations

Corrupt packages, legacy or foreign registrations, downgrade prevention and reboot-required outcomes were covered by unit tests and source review. Those states were not deliberately created on the working computer. Isolated uninstall skips global maintenance; shared-driver retention during an ordinary uninstall was also reviewed in source.

Hardware support varies. Some optional MSRs and the system energy-meter counter were unavailable on the tested machine; confirmed CPU temperature and power readings still worked. Installing a driver does not guarantee support for every memory or motherboard sensor. GPU memory temperature also depends on what the GPU and driver expose.

Endpoint polling can miss short connections and is not a full packet capture. Privacy statements also rely on source review; metrics are processed locally. See the [English privacy policy](PRIVACY.md#english).

Windows 11, ARM64, a clean Windows trust cache, another user account, an ordinary-user UAC prompt, reboot and Windows sign-in were not tested. Driver setup stops if trust validation cannot complete; signature checks are not bypassed. Not every process-management action or hardware combination was manually tested. Skipped tests are not counted as passed.

Application executables are unsigned. The unchanged official PawnIO package has its author's separate signature. Release checksums verify integrity but do not replace independent provenance verification. Updates are installed manually from [this repository's releases](https://github.com/supertart/karamaExplorer/releases).
