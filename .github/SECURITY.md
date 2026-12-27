# Security policy

karamaExplorer processes system information locally and provides optional administrative actions. Use the latest published build; release executables are currently unsigned.

## Reporting a vulnerability

Use [GitHub private vulnerability reporting](https://github.com/supertart/karamaExplorer/security/advisories/new). Include the affected build, Windows version, required account permissions, minimal reproduction and impact. Use synthetic data and avoid credentials, personal process lists or raw memory dumps.

The privileged service, administrator maintenance, Task Manager launcher/recovery and installation/update paths cross important trust boundaries. Reports affecting authorization, protected files or installation integrity are especially useful.

## Scope of verification

Public [verification notes](../VERIFICATION.en.md) ([Русский](../VERIFICATION.md)) describe what was actually tested and what remains untested. A code review and bounded runtime observation do not establish that every dependency or environment is vulnerability-free. No external audit certification is claimed.
