# termux-debian-xfce-android10 — full setup pack

Repo-ready source/configuration pack for an Android 10 ARM64 Termux + Debian 13
(Trixie) + XFCE + Termux:X11 setup.

## What is inside

```text
scripts/
  debian.sh
  stop-debian.sh
  firefox-fd.sh
  debian/
    codex.sh
    firefox-native.sh

desktop/
  Firefox-Native.desktop

dependencies/
  termux-core.txt
  debian-core.txt
  README.md

builds/
  firefox148/
  anland-api29/
  mesa-fd512/

docs/
  base-installation.md
  firefox.md
  codex-linux.md
  mesa-kgsl.md
  anland.md
  troubleshooting.md

tools/
  export-current-state.sh

_release-assets/
  anland/
  firefox/
  mesa/

SOURCES.lock
ARTIFACTS.lock
```

## Important split

- `scripts/`, `builds/`, `docs/`, `dependencies/`, `tools/` are repo material.
- `_release-assets/` contains binary build outputs downloaded from successful
  GitHub Actions runs. It is ignored by `.gitignore`; upload these to GitHub
  Releases rather than normal source history if you want the repo to stay light.

## Verified custom builds included

- Anland-Termux Android 10 / API 29 ARM64 APK
- Firefox 148 rollback native Termux AArch64 `.deb`
- Mesa FD512 legacy-ION Debian 13 ARM64 tarball

See `ARTIFACTS.lock` for hashes and `SOURCES.lock` for exact branches/commits.

## Dependency lock

The dependency files are intentionally only the known core requirements.
To create an exact package/version dump from the real phone instead of guessing:

```bash
./tools/export-current-state.sh
```

Then archive the generated `package-state/` folder.

## Note about debian.sh

The current GitHub copy had obvious line-joining/whitespace damage from manual
paste. The version in this pack only normalizes those line breaks and adds the
Termux Bash shebang; its startup logic is kept the same:
PulseAudio -> Termux:X11 -> Firefox FIFO bridge -> Debian/XFCE.
