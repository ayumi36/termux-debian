# Firefox 148 rollback for native Termux / X11

Source:
- `ayumi36/firefox.149.0-really148.0.2`
- head: `1767e6e94e50233788835dc8f87d7646761d4591`

The workflow pins the Termux packaging history at:
`3f062b301643941a3e1b30ee007bb3c0b67bac37`

It builds an AArch64 package whose package version is:
`149.0+really148.0.2`

The successful artifact is included under `_release-assets/firefox/`.

Stable runtime launcher in this pack:
`scripts/firefox-fd.sh`

The known stability combination is:
- native Termux Firefox
- `DISPLAY=:1`
- `GSETTINGS_BACKEND=memory`
- a dedicated `dbus-run-session`
