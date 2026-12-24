# ChatGPT / Codex Linux desktop

The tested system uses the Linux ChatGPT/Codex desktop package inside Debian.

Launcher:
`scripts/debian/codex.sh`

The launcher:
- uses X11 (`DISPLAY=:1`)
- removes forced software Gallium variables
- requests the KGSL Mesa loader
- uses Electron/Chromium EGL flags

This remains a Debian/PRoot application. Moving only its surrounding shell or
D-Bus process to Termux did not turn the full GUI into a native Termux app.
