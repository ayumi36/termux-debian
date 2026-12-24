# Native Termux Firefox

Firefox is intentionally run outside Debian/PRoot and displayed in the same
Termux:X11 session as XFCE.

Direct stable launcher:
```bash
~/firefox-fd.sh
```

XFCE bridge:
```text
XFCE desktop entry
  -> /home/akirou/firefox-native.sh
  -> FIFO /data/data/com.termux/files/home/.ff-launch.pipe
  -> bridge inside Termux debian-xfce.sh
  -> native Termux Firefox
```

The dedicated D-Bus session plus memory GSettings backend was the stable
combination after crash investigation.
